import 'package:flutter/material.dart';
import '../models/bluetooth_device_model.dart';
import '../services/bluetooth_service.dart';
import '../theme/app_theme.dart';

class BluetoothDialog extends StatefulWidget {
  final BluetoothService bluetoothService;
  final Function(BluetoothDeviceModel) onDeviceSelected;

  const BluetoothDialog({
    super.key,
    required this.bluetoothService,
    required this.onDeviceSelected,
  });

  @override
  State<BluetoothDialog> createState() => _BluetoothDialogState();
}

class _BluetoothDialogState extends State<BluetoothDialog> {
  int? _connectingIndex;

  @override
  void initState() {
    super.initState();
    widget.bluetoothService.addListener(_refresh);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.bluetoothService.startScan();
    });
  }

  void _refresh() { if (mounted) setState(() {}); }

  @override
  void dispose() {
    widget.bluetoothService.removeListener(_refresh);
    super.dispose();
  }

  // ── Signal bars ───────────────────────────────────────────────────────────
  Widget _signalBars(int bars, SignalStrength signal) {
    Color color;
    switch (signal) {
      case SignalStrength.excellent: color = AppTheme.connected; break;
      case SignalStrength.good:      color = AppTheme.accentBlueBright; break;
      case SignalStrength.fair:      color = AppTheme.speedMedium; break;
      case SignalStrength.weak:      color = AppTheme.textSecondary; break;
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(4, (i) => Container(
        width: 4,
        height: 6.0 + i * 3.5,
        margin: const EdgeInsets.only(right: 2),
        decoration: BoxDecoration(
          color: i < bars ? color : AppTheme.borderColor,
          borderRadius: BorderRadius.circular(1),
        ),
      )),
    );
  }

  // ── Empty state ───────────────────────────────────────────────────────────
  Widget _emptyState(bool isScanning) {
    if (isScanning) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: AppTheme.accentBlueBright, strokeWidth: 2),
            SizedBox(height: 14),
            Text(
              'Scanning for Classic Bluetooth devices…',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
            ),
          ],
        ),
      );
    }

    // Not scanning, nothing found — show pairing instructions
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.bluetooth_searching,
              color: AppTheme.textSecondary, size: 32),
          const SizedBox(height: 10),
          const Text(
            'No devices found.',
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          // Step-by-step pairing guide
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.darkBg,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.borderColor),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '⚠️  Your ESP32 uses Classic Bluetooth (SPP).\n'
                  'You must pair it in Android first:',
                  style: TextStyle(
                    color: AppTheme.speedMedium,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 8),
                _PairStep(n: '1', text: 'Power on your SumoBot'),
                _PairStep(n: '2', text: 'Open Android Settings → Bluetooth'),
                _PairStep(n: '3', text: 'Tap "SumoBot" to pair (PIN: 1234)'),
                _PairStep(n: '4', text: 'Return here and tap Scan'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final devices   = widget.bluetoothService.discoveredDevices;
    final scanning  = widget.bluetoothService.isScanning;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      child: Container(
        width: 400,
        constraints: const BoxConstraints(maxHeight: 480),
        decoration: BoxDecoration(
          color: const Color(0xFF0D1A2E),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.borderColor),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.5),
              blurRadius: 30, spreadRadius: 2,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Header ──────────────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: const BoxDecoration(
                color: AppTheme.accentBlue,
                borderRadius: BorderRadius.only(
                  topLeft:  Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.bluetooth, color: Colors.white, size: 18),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Bluetooth Devices',
                          style: TextStyle(color: Colors.white,
                              fontWeight: FontWeight.bold, fontSize: 15)),
                        Text('Classic BT (SPP) — required for ESP32',
                          style: TextStyle(color: Colors.white70, fontSize: 10)),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: const Icon(Icons.close, color: Colors.white70, size: 18),
                  ),
                ],
              ),
            ),

            // ── Scan button ──────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: SizedBox(
                width: double.infinity,
                height: 38,
                child: ElevatedButton.icon(
                  onPressed: scanning
                      ? null
                      : () => widget.bluetoothService.startScan(),
                  icon: scanning
                      ? const SizedBox(width: 14, height: 14,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.search, size: 16),
                  label: Text(scanning ? 'Scanning…' : 'Scan for Devices',
                      style: const TextStyle(fontSize: 13)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accentBlue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
            ),

            // ── Device list OR empty state ────────────────────────────────────
            Flexible(
              child: devices.isEmpty
                  ? SingleChildScrollView(child: _emptyState(scanning))
                  : ListView.builder(
                      shrinkWrap: true,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: devices.length,
                      itemBuilder: (context, index) {
                        final device     = devices[index];
                        final connecting = _connectingIndex == index;
                        return GestureDetector(
                          onTap: () async {
                            setState(() => _connectingIndex = index);
                            final ok = await widget.bluetoothService
                                .connectToDevice(device);
                            setState(() => _connectingIndex = null);
                            if (ok && mounted) {
                              widget.onDeviceSelected(device);
                              Navigator.of(context).pop();
                            } else if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Connection failed. Make sure the device is paired '
                                    'and powered on.'),
                                  backgroundColor: AppTheme.speedFast,
                                ),
                              );
                            }
                          },
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0A1628),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                  color: AppTheme.borderColor, width: 1),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 32, height: 32,
                                  decoration: BoxDecoration(
                                    color: AppTheme.accentBlue.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(Icons.bluetooth,
                                      color: AppTheme.accentBlueBright, size: 16),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(device.name,
                                        style: const TextStyle(
                                          color: AppTheme.textPrimary,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13,
                                        )),
                                      Text('Signal: ${device.signalLabel}',
                                        style: const TextStyle(
                                          color: AppTheme.textSecondary,
                                          fontSize: 10,
                                        )),
                                    ],
                                  ),
                                ),
                                connecting
                                    ? const SizedBox(width: 18, height: 18,
                                        child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: AppTheme.accentBlueBright))
                                    : _signalBars(device.signalBars, device.signal),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),

            // ── Footer tip ───────────────────────────────────────────────────
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: Text(
                'Only paired Classic BT devices appear. Pair "SumoBot" in '
                'Android Settings first.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.textMuted, fontSize: 9),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Helper widget ─────────────────────────────────────────────────────────────
class _PairStep extends StatelessWidget {
  final String n;
  final String text;
  const _PairStep({required this.n, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 18, height: 18,
            decoration: BoxDecoration(
              color: AppTheme.accentBlue,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Center(
              child: Text(n,
                style: const TextStyle(color: Colors.white,
                    fontSize: 10, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text,
              style: const TextStyle(color: AppTheme.textPrimary, fontSize: 11)),
          ),
        ],
      ),
    );
  }
}
