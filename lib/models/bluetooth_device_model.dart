enum SignalStrength { excellent, good, fair, weak }

class BluetoothDeviceModel {
  final String name;
  final String address;
  final SignalStrength signal;
  final int rssi;

  const BluetoothDeviceModel({
    required this.name,
    required this.address,
    required this.signal,
    required this.rssi,
  });

  String get signalLabel {
    switch (signal) {
      case SignalStrength.excellent:
        return 'Excellent';
      case SignalStrength.good:
        return 'Good';
      case SignalStrength.fair:
        return 'Fair';
      case SignalStrength.weak:
        return 'Weak';
    }
  }

  int get signalBars {
    switch (signal) {
      case SignalStrength.excellent:
        return 4;
      case SignalStrength.good:
        return 3;
      case SignalStrength.fair:
        return 2;
      case SignalStrength.weak:
        return 1;
    }
  }

  static SignalStrength fromRssi(int rssi) {
    if (rssi >= -60) return SignalStrength.excellent;
    if (rssi >= -70) return SignalStrength.good;
    if (rssi >= -80) return SignalStrength.fair;
    return SignalStrength.weak;
  }
}

