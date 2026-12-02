package de.artem.bt_inspector.bluetooth

import android.annotation.SuppressLint
import android.bluetooth.BluetoothManager
import android.bluetooth.le.ScanCallback
import android.bluetooth.le.ScanResult
import android.bluetooth.le.ScanSettings
import android.content.Context
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel

/**
 * Streams BLE advertisements to Dart through an EventChannel. Listening starts a scan,
 * cancelling stops it. Each event describes one advertisement including its RSSI.
 */
@SuppressLint("MissingPermission") // Permissions are requested at runtime by the Dart side.
class BleScanner(context: Context, messenger: BinaryMessenger) : EventChannel.StreamHandler {

    companion object {
        const val EVENT_CHANNEL = "de.artem.bt_inspector/scan"
    }

    private val eventChannel = EventChannel(messenger, EVENT_CHANNEL)
    private val manager: BluetoothManager? = context.getSystemService(BluetoothManager::class.java)
    private val mainHandler = Handler(Looper.getMainLooper())
    private var events: EventChannel.EventSink? = null
    private var callback: ScanCallback? = null

    init {
        eventChannel.setStreamHandler(this)
    }

    fun dispose() {
        stopScan()
        eventChannel.setStreamHandler(null)
    }

    override fun onListen(arguments: Any?, sink: EventChannel.EventSink) {
        events = sink
        val adapter = manager?.adapter
        if (adapter == null) {
            sink.error("unavailable", "Bluetooth is not available", null)
            return
        }
        if (!adapter.isEnabled) {
            sink.error("disabled", "Bluetooth is turned off", null)
            return
        }
        val scanner = adapter.bluetoothLeScanner
        if (scanner == null) {
            sink.error("unavailable", "BLE scanning is not available", null)
            return
        }

        val scanCallback = object : ScanCallback() {
            override fun onScanResult(callbackType: Int, result: ScanResult) {
                emit(result)
            }

            override fun onBatchScanResults(results: MutableList<ScanResult>) {
                results.forEach { emit(it) }
            }

            override fun onScanFailed(errorCode: Int) {
                mainHandler.post { events?.error("scan_failed", "Scan failed ($errorCode)", errorCode) }
            }
        }
        val settings = ScanSettings.Builder()
            .setScanMode(ScanSettings.SCAN_MODE_LOW_LATENCY)
            .build()
        try {
            scanner.startScan(null, settings, scanCallback)
            callback = scanCallback
        } catch (e: SecurityException) {
            sink.error("permission_denied", e.message, null)
        }
    }

    override fun onCancel(arguments: Any?) {
        stopScan()
        events = null
    }

    private fun stopScan() {
        val scanCallback = callback ?: return
        callback = null
        runCatching { manager?.adapter?.bluetoothLeScanner?.stopScan(scanCallback) }
    }

    private fun emit(result: ScanResult) {
        val record = result.scanRecord
        val manufacturerIds = ArrayList<Int>()
        record?.manufacturerSpecificData?.let { data ->
            for (i in 0 until data.size()) manufacturerIds.add(data.keyAt(i))
        }
        val event = mapOf(
            "address" to result.device.address,
            "name" to (record?.deviceName ?: runCatching { result.device.name }.getOrNull()),
            "rssi" to result.rssi,
            "txPower" to record?.txPowerLevel?.takeIf { it != Int.MIN_VALUE },
            "connectable" to result.isConnectable,
            "serviceUuids" to record?.serviceUuids?.map { it.uuid.toString() }.orEmpty(),
            "manufacturerIds" to manufacturerIds,
        )
        mainHandler.post { events?.success(event) }
    }
}
