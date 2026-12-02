package de.artem.bt_inspector

import de.artem.bt_inspector.bluetooth.BluetoothModule
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var bluetoothModule: BluetoothModule? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        bluetoothModule = BluetoothModule(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        bluetoothModule?.dispose()
        bluetoothModule = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
