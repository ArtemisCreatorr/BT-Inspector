package de.artem.bt_inspector.bluetooth

import android.annotation.SuppressLint
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothGatt
import android.bluetooth.BluetoothGattCallback
import android.bluetooth.BluetoothGattCharacteristic
import android.bluetooth.BluetoothProfile
import android.content.Context
import android.os.Handler
import java.util.UUID
import java.util.concurrent.atomic.AtomicBoolean

/**
 * Connects to a device over BLE, discovers its services and reads the standard
 * Battery Service (0x180F) and Device Information Service (0x180A) characteristics.
 *
 * GATT allows only one outstanding operation, so reads are queued and executed one after another.
 * The reader always finishes exactly once: after the last read, on error, or on timeout.
 */
@SuppressLint("MissingPermission")
class GattDetailsReader(
    private val context: Context,
    private val device: BluetoothDevice,
    private val mainHandler: Handler,
    private val onDone: (Map<String, Any?>) -> Unit,
) : BluetoothGattCallback() {

    companion object {
        private fun uuid16(short: String): UUID = UUID.fromString("0000$short-0000-1000-8000-00805f9b34fb")

        val BATTERY_SERVICE: UUID = uuid16("180f")
        val BATTERY_LEVEL: UUID = uuid16("2a19")
        val DEVICE_INFO_SERVICE: UUID = uuid16("180a")

        /** Device Information Service characteristic -> key in the result map. */
        val DEVICE_INFO_FIELDS: Map<UUID, String> = linkedMapOf(
            uuid16("2a29") to "manufacturer",
            uuid16("2a24") to "model",
            uuid16("2a25") to "serialNumber",
            uuid16("2a27") to "hardwareRevision",
            uuid16("2a26") to "firmwareRevision",
            uuid16("2a28") to "softwareRevision",
        )
    }

    private val result = HashMap<String, Any?>()
    private val readQueue = ArrayDeque<BluetoothGattCharacteristic>()
    private val finished = AtomicBoolean(false)
    private var gatt: BluetoothGatt? = null
    private val timeoutRunnable = Runnable { finish("timeout") }

    fun start(timeoutMs: Long) {
        mainHandler.postDelayed(timeoutRunnable, timeoutMs)
        val connection = device.connectGatt(context, false, this, BluetoothDevice.TRANSPORT_LE)
        if (connection == null) {
            finish("connect_failed")
            return
        }
        gatt = connection
        // A callback may already have finished the reader before connectGatt() returned.
        if (finished.get()) runCatching { connection.close() }
    }

    override fun onConnectionStateChange(gatt: BluetoothGatt, status: Int, newState: Int) {
        // Callbacks may arrive before connectGatt() returned; keep the handle so it is closed.
        if (!finished.get()) this.gatt = gatt
        when {
            status != BluetoothGatt.GATT_SUCCESS -> finish("gatt_status_$status")
            newState == BluetoothProfile.STATE_CONNECTED -> {
                if (!gatt.discoverServices()) finish("discovery_failed")
            }
            newState == BluetoothProfile.STATE_DISCONNECTED -> finish("disconnected")
        }
    }

    override fun onServicesDiscovered(gatt: BluetoothGatt, status: Int) {
        if (status != BluetoothGatt.GATT_SUCCESS) {
            finish("discovery_status_$status")
            return
        }
        result["services"] = gatt.services.map { it.uuid.toString() }

        gatt.getService(BATTERY_SERVICE)?.getCharacteristic(BATTERY_LEVEL)?.let { readQueue.add(it) }
        gatt.getService(DEVICE_INFO_SERVICE)?.let { service ->
            DEVICE_INFO_FIELDS.keys.forEach { uuid -> service.getCharacteristic(uuid)?.let { readQueue.add(it) } }
        }
        readNext(gatt)
    }

    private fun readNext(gatt: BluetoothGatt) {
        while (true) {
            val next = readQueue.removeFirstOrNull()
            if (next == null) {
                finish(null)
                return
            }
            if (gatt.readCharacteristic(next)) return
            // Characteristic not readable: skip it and continue with the next one.
        }
    }

    /** Android 13+ */
    override fun onCharacteristicRead(
        gatt: BluetoothGatt,
        characteristic: BluetoothGattCharacteristic,
        value: ByteArray,
        status: Int,
    ) {
        handleRead(gatt, characteristic.uuid, value, status)
    }

    /** Android 12 */
    @Deprecated("Used on Android 12 only")
    @Suppress("DEPRECATION")
    override fun onCharacteristicRead(
        gatt: BluetoothGatt,
        characteristic: BluetoothGattCharacteristic,
        status: Int,
    ) {
        handleRead(gatt, characteristic.uuid, characteristic.value ?: ByteArray(0), status)
    }

    private fun handleRead(gatt: BluetoothGatt, uuid: UUID, value: ByteArray, status: Int) {
        if (status == BluetoothGatt.GATT_SUCCESS && value.isNotEmpty()) {
            if (uuid == BATTERY_LEVEL) {
                result["batteryLevel"] = value[0].toInt() and 0xFF
            } else {
                DEVICE_INFO_FIELDS[uuid]?.let { key ->
                    val text = String(value, Charsets.UTF_8).trim { it <= ' ' || it == '\u0000' }
                    if (text.isNotEmpty()) result[key] = text
                }
            }
        }
        readNext(gatt)
    }

    private fun finish(error: String?) {
        if (!finished.compareAndSet(false, true)) return
        mainHandler.removeCallbacks(timeoutRunnable)
        gatt?.let {
            runCatching { it.disconnect() }
            runCatching { it.close() }
        }
        gatt = null
        if (error != null) result["gattError"] = error
        val snapshot = HashMap(result)
        mainHandler.post { onDone(snapshot) }
    }
}
