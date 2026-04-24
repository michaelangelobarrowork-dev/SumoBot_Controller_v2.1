import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/bluetooth_device_model.dart';

class BluetoothService extends ChangeNotifier {
  // ── State ─────────────────────────────────────────────────────────────────
  BluetoothConnection? _connection;
  String? _connectedDeviceName;
  String? _connectedDeviceAddress;
  bool _isConnected = false;
  bool _isScanning = false;
  final List<BluetoothDeviceModel> _discoveredDevices = [];
  StreamSubscription<BluetoothDiscoveryResult>? _scanSub;

  bool   get isConnected        => _isConnected;
  bool   get isScanning         => _isScanning;
  String? get connectedDeviceName => _connectedDeviceName;
  List<BluetoothDeviceModel> get discoveredDevices =>
      List.unmodifiable(_discoveredDevices);

  // ── Permissions ───────────────────────────────────────────────────────────
  Future<bool> requestPermissions() async {
    // On Android 12+ we need BLUETOOTH_SCAN + BLUETOOTH_CONNECT.
    // On older versions we need ACCESS_FINE_LOCATION for discovery.
    final statuses = await [
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.locationWhenInUse,
    ].request();

    final allGranted = statuses.values.every(
      (s) => s == PermissionStatus.granted || s == PermissionStatus.limited,
    );
    if (!allGranted) debugPrint('[BT] Some permissions denied: $statuses');
    return allGranted;
  }

  // ── Scan ──────────────────────────────────────────────────────────────────
  Future<void> startScan() async {
    final ok = await requestPermissions();
    if (!ok) return;

    // Make sure BT is enabled
    final btEnabled = await FlutterBluetoothSerial.instance.isEnabled ?? false;
    if (!btEnabled) {
      await FlutterBluetoothSerial.instance.requestEnable();
    }

    _discoveredDevices.clear();
    _isScanning = true;
    notifyListeners();

    // ── Step 1: show already-PAIRED devices immediately ──────────────────
    // The ESP32 must be paired via Android Settings first.
    // Paired devices appear instantly without needing location permission.
    try {
      final List<BluetoothDevice> paired =
          await FlutterBluetoothSerial.instance.getBondedDevices();
      debugPrint('[BT] Paired devices found: ${paired.length}');
      for (final d in paired) {
        debugPrint('[BT]   Paired: ${d.name} (${d.address}) type=${d.type}');
        // Only show Classic BT devices (type 1) and dual-mode (type 3)
        // BLE-only devices (type 2) can't use SPP and would fail to connect
        if (d.type != BluetoothDeviceType.le) {
          _addOrUpdate(BluetoothDeviceModel(
            name: d.name ?? d.address,
            address: d.address,
            signal: SignalStrength.excellent,
            rssi: -55,
          ));
        }
      }
      notifyListeners();
    } catch (e) {
      debugPrint('[BT] getBondedDevices error: $e');
    }

    // ── Step 2: discover nearby unpaired Classic BT devices ───────────────
    await _scanSub?.cancel();
    try {
      _scanSub = FlutterBluetoothSerial.instance.startDiscovery().listen(
        (BluetoothDiscoveryResult r) {
          final rssi = r.rssi ?? -80;
          debugPrint('[BT] Found: ${r.device.name} (${r.device.address}) '
              'type=${r.device.type} rssi=$rssi');
          // Skip BLE-only devices — ESP32 BluetoothSerial uses Classic SPP
          if (r.device.type != BluetoothDeviceType.le) {
            _addOrUpdate(BluetoothDeviceModel(
              name: r.device.name ?? r.device.address,
              address: r.device.address,
              signal: BluetoothDeviceModel.fromRssi(rssi),
              rssi: rssi,
            ));
            notifyListeners();
          }
        },
        onDone: () {
          debugPrint('[BT] Discovery complete. Devices: ${_discoveredDevices.length}');
          _isScanning = false;
          notifyListeners();
        },
        onError: (Object e) {
          debugPrint('[BT] Discovery error: $e');
          _isScanning = false;
          notifyListeners();
        },
        cancelOnError: false,
      );
    } catch (e) {
      debugPrint('[BT] startDiscovery failed: $e');
      _isScanning = false;
      notifyListeners();
    }
  }

  void _addOrUpdate(BluetoothDeviceModel device) {
    final idx = _discoveredDevices
        .indexWhere((d) => d.address == device.address);
    if (idx >= 0) {
      _discoveredDevices[idx] = device;
    } else {
      _discoveredDevices.add(device);
    }
  }

  Future<void> stopScan() async {
    await _scanSub?.cancel();
    _scanSub = null;
    if (_isScanning) {
      _isScanning = false;
      try {
        await FlutterBluetoothSerial.instance.cancelDiscovery();
      } catch (_) {}
      notifyListeners();
    }
  }

  // ── Connect ───────────────────────────────────────────────────────────────
  Future<bool> connectToDevice(BluetoothDeviceModel device) async {
    try {
      await stopScan(); // can't discover and connect simultaneously

      debugPrint('[BT] Connecting to ${device.name} (${device.address})…');
      _connection = await BluetoothConnection.toAddress(device.address);
      _isConnected = true;
      _connectedDeviceName = device.name;
      _connectedDeviceAddress = device.address;
      notifyListeners();
      debugPrint('[BT] Connected to ${device.name}');

      // Listen for disconnection
      _connection!.input!.listen(
        null,
        onDone: () {
          debugPrint('[BT] Remote device disconnected');
          _isConnected = false;
          _connectedDeviceName = null;
          _connectedDeviceAddress = null;
          _connection = null;
          notifyListeners();
        },
        onError: (e) {
          debugPrint('[BT] Connection error: $e');
          _isConnected = false;
          _connectedDeviceName = null;
          _connectedDeviceAddress = null;
          _connection = null;
          notifyListeners();
        },
        cancelOnError: false,
      );

      return true;
    } catch (e) {
      debugPrint('[BT] Connect failed: $e');
      _isConnected = false;
      _connectedDeviceName = null;
      _connectedDeviceAddress = null;
      _connection = null;
      notifyListeners();
      return false;
    }
  }

  Future<void> disconnect() async {
    try {
      await _connection?.close();
    } catch (_) {}
    _connection = null;
    _isConnected = false;
    _connectedDeviceName = null;
    _connectedDeviceAddress = null;
    notifyListeners();
  }

  // ── Send Command ─────────────────────────────────────────────────────────
  // Matches the ESP32 protocol exactly:
  //   F1 / F2 / F3  = Forward slow/medium/fast
  //   B1 / B2 / B3  = Backward
  //   L1 / L2 / L3  = Left
  //   R1 / R2 / R3  = Right
  //   S             = Stop
  //   V1 / V2 / V3  = Set speed only
  void sendCommand(String command) {
    if (_connection == null || !_isConnected) return;
    try {
      _connection!.output.add(Uint8List.fromList(command.codeUnits));
      debugPrint('[BT] Sent: ${command.trim()}');
    } catch (e) {
      debugPrint('[BT] Send error: $e');
    }
  }

  // ── Dispose ───────────────────────────────────────────────────────────────
  @override
  void dispose() {
    _scanSub?.cancel();
    _connection?.close();
    super.dispose();
  }
}
