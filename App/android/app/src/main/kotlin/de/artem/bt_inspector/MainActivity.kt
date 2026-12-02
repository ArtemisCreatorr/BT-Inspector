package de.artem.bt_inspector

import de.artem.bt_inspector.bluetooth.BleScanner
import de.artem.bt_inspector.bluetooth.BluetoothModule
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var bluetoothModule: BluetoothModule? = null
    private var bleScanner: BleScanner? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        bluetoothModule = BluetoothModule(applicationContext, messenger)
        bleScanner = BleScanner(applicationContext, messenger)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        bluetoothModule?.dispose()
        bluetoothModule = null
        bleScanner?.dispose()
        bleScanner = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
