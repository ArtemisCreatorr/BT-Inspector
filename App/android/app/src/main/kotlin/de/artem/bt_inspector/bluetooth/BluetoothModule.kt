package de.artem.bt_inspector.bluetooth

import android.annotation.SuppressLint
import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothClass
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothManager
import android.bluetooth.BluetoothProfile
import android.content.Context
import android.content.Intent
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

/**
 * Self-written access to the Android Bluetooth stack, exposed to Dart through a MethodChannel.
 *
 * Every call that may take time runs on a background executor or is asynchronous (GATT),
 * so the Flutter UI thread is never blocked. Results are always delivered on the main thread.
 */
@SuppressLint("MissingPermission") // Permissions are requested at runtime by the Dart side.
class BluetoothModule(private val context: Context, messenger: BinaryMessenger) :
    MethodChannel.MethodCallHandler {

    companion object {
        const val METHOD_CHANNEL = "de.artem.bt_inspector/bluetooth"

        /** Undocumented profile id of HID host, stable since Android 4. */
        private const val PROFILE_HID_HOST = 4

        private const val DEFAULT_GATT_TIMEOUT_MS = 12_000L
    }

    private val methodChannel = MethodChannel(messenger, METHOD_CHANNEL)
    private val manager: BluetoothManager? = context.getSystemService(BluetoothManager::class.java)
    private val adapter: BluetoothAdapter? get() = manager?.adapter
    private val mainHandler = Handler(Looper.getMainLooper())
    private val executor: ExecutorService = Executors.newSingleThreadExecutor()

    /** Profile proxies used to find out which classic devices are connected. */
    private val profileProxies = ConcurrentHashMap<Int, BluetoothProfile>()
    private var proxiesRequested = false

    init {
        methodChannel.setMethodCallHandler(this)
    }

    fun dispose() {
        methodChannel.setMethodCallHandler(null)
        profileProxies.forEach { (profile, proxy) ->
            runCatching { adapter?.closeProfileProxy(profile, proxy) }
        }
        profileProxies.clear()
        executor.shutdown()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "getAdapterState" -> result.success(adapterState())
            "getPairedDevices" -> runInBackground(result) { pairedDevices() }
            "getDeviceDetails" -> {
                val address = call.argument<String>("address")
                val timeout = call.argument<Number>("timeoutMs")?.toLong() ?: DEFAULT_GATT_TIMEOUT_MS
                readDeviceDetails(address, timeout, result)
            }
            "openBluetoothSettings" -> {
                val intent = Intent(Settings.ACTION_BLUETOOTH_SETTINGS)
                    .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                context.startActivity(intent)
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    // ---------------------------------------------------------------------------------------------
    // Adapter
    // ---------------------------------------------------------------------------------------------

    private fun adapterState(): Map<String, Any?> {
        val adapter = adapter
        return mapOf(
            "available" to (adapter != null),
            "enabled" to (adapter?.isEnabled == true),
        )
    }

    // ---------------------------------------------------------------------------------------------
    // Paired devices
    // ---------------------------------------------------------------------------------------------

    private fun pairedDevices(): List<Map<String, Any?>> {
        val adapter = adapter ?: throw BluetoothException("unavailable", "Bluetooth is not available")
        if (!adapter.isEnabled) throw BluetoothException("disabled", "Bluetooth is turned off")
        ensureProfileProxies(adapter)

        val connectedAddresses = connectedAddresses()
        return adapter.bondedDevices.orEmpty().map { device ->
            val connected = isConnected(device) || connectedAddresses.contains(device.address)
            deviceToMap(device, connected)
        }
    }

    private fun ensureProfileProxies(adapter: BluetoothAdapter) {
        if (proxiesRequested) return
        proxiesRequested = true
        val listener = object : BluetoothProfile.ServiceListener {
            override fun onServiceConnected(profile: Int, proxy: BluetoothProfile) {
                profileProxies[profile] = proxy
            }

            override fun onServiceDisconnected(profile: Int) {
                profileProxies.remove(profile)
            }
        }
        listOf(BluetoothProfile.A2DP, BluetoothProfile.HEADSET, PROFILE_HID_HOST).forEach { profile ->
            runCatching { adapter.getProfileProxy(context, listener, profile) }
        }
    }

    private fun connectedAddresses(): Set<String> {
        val addresses = HashSet<String>()
        runCatching {
            manager?.getConnectedDevices(BluetoothProfile.GATT)?.forEach { addresses.add(it.address) }
        }
        profileProxies.values.forEach { proxy ->
            runCatching { proxy.connectedDevices.forEach { addresses.add(it.address) } }
        }
        return addresses
    }

    /** BluetoothDevice.isConnected() is hidden API; profile proxies are the fallback. */
    private fun isConnected(device: BluetoothDevice): Boolean = runCatching {
        device.javaClass.getMethod("isConnected").invoke(device) as Boolean
    }.getOrDefault(false)

    /** BluetoothDevice.getBatteryLevel() is hidden API, reported by many headsets via HFP. */
    private fun classicBatteryLevel(device: BluetoothDevice): Int? = runCatching {
        val level = device.javaClass.getMethod("getBatteryLevel").invoke(device) as Int
        if (level in 0..100) level else null
    }.getOrNull()

    private fun deviceToMap(device: BluetoothDevice, connected: Boolean): Map<String, Any?> {
        val btClass = runCatching { device.bluetoothClass }.getOrNull()
        return mapOf(
            "address" to device.address,
            "name" to runCatching { device.name }.getOrNull(),
            "alias" to runCatching { device.alias }.getOrNull(),
            "type" to typeName(device.type),
            "category" to categoryName(btClass),
            "majorClass" to btClass?.majorDeviceClass,
            "deviceClass" to btClass?.deviceClass,
            "bonded" to (device.bondState == BluetoothDevice.BOND_BONDED),
            "connected" to connected,
            "batteryLevel" to if (connected) classicBatteryLevel(device) else null,
            "uuids" to device.uuids?.map { it.uuid.toString() }.orEmpty(),
        )
    }

    private fun typeName(type: Int): String = when (type) {
        BluetoothDevice.DEVICE_TYPE_CLASSIC -> "classic"
        BluetoothDevice.DEVICE_TYPE_LE -> "le"
        BluetoothDevice.DEVICE_TYPE_DUAL -> "dual"
        else -> "unknown"
    }

    private fun categoryName(btClass: BluetoothClass?): String {
        if (btClass == null) return "unknown"
        return when (btClass.majorDeviceClass) {
            BluetoothClass.Device.Major.AUDIO_VIDEO -> "audio"
            BluetoothClass.Device.Major.COMPUTER -> "computer"
            BluetoothClass.Device.Major.PHONE -> "phone"
            BluetoothClass.Device.Major.WEARABLE -> "wearable"
            BluetoothClass.Device.Major.HEALTH -> "health"
            BluetoothClass.Device.Major.IMAGING -> "imaging"
            BluetoothClass.Device.Major.TOY -> "toy"
            BluetoothClass.Device.Major.NETWORKING -> "networking"
            BluetoothClass.Device.Major.PERIPHERAL -> when (btClass.deviceClass and 0x7FC) {
                0x508, 0x504 -> "gamepad" // gamepad / joystick minor classes
                BluetoothClass.Device.PERIPHERAL_KEYBOARD,
                BluetoothClass.Device.PERIPHERAL_KEYBOARD_POINTING -> "keyboard"
                BluetoothClass.Device.PERIPHERAL_POINTING -> "mouse"
                else -> "peripheral"
            }
            else -> "unknown"
        }
    }

    // ---------------------------------------------------------------------------------------------
    // Device details over GATT (Battery Service, Device Information Service)
    // ---------------------------------------------------------------------------------------------

    private fun readDeviceDetails(address: String?, timeoutMs: Long, result: MethodChannel.Result) {
        val adapter = adapter
        if (adapter == null || !adapter.isEnabled) {
            result.error("disabled", "Bluetooth is turned off", null)
            return
        }
        if (address == null || !BluetoothAdapter.checkBluetoothAddress(address)) {
            result.error("invalid_address", "Invalid Bluetooth address: $address", null)
            return
        }
        val device = adapter.getRemoteDevice(address)
        val base = HashMap<String, Any?>()
        classicBatteryLevel(device)?.let { base["batteryLevel"] = it }
        base["uuids"] = device.uuids?.map { it.uuid.toString() }.orEmpty()

        if (device.type == BluetoothDevice.DEVICE_TYPE_CLASSIC) {
            base["gattError"] = "not_supported"
            result.success(base)
            return
        }

        GattDetailsReader(context, device, mainHandler) { gattResult ->
            // Values already known from the classic stack win if GATT has none.
            val merged = HashMap(base)
            gattResult.forEach { (key, value) -> if (value != null) merged[key] = value }
            result.success(merged)
        }.start(timeoutMs)
    }

    // ---------------------------------------------------------------------------------------------
    // Helpers
    // ---------------------------------------------------------------------------------------------

    private fun runInBackground(result: MethodChannel.Result, block: () -> Any?) {
        executor.execute {
            try {
                val value = block()
                mainHandler.post { result.success(value) }
            } catch (e: BluetoothException) {
                mainHandler.post { result.error(e.code, e.message, null) }
            } catch (e: SecurityException) {
                mainHandler.post { result.error("permission_denied", e.message, null) }
            } catch (e: Exception) {
                mainHandler.post { result.error("error", e.message, null) }
            }
        }
    }
}

class BluetoothException(val code: String, message: String) : Exception(message)
