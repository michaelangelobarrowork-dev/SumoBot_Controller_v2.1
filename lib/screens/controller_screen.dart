import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/bluetooth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/bluetooth_dialog.dart';
import '../widgets/joystick_widget.dart';
import '../widgets/speed_control_widget.dart';
import '../widgets/speed_indicator_card.dart';

class ControllerScreen extends StatefulWidget {
  const ControllerScreen({super.key});

  @override
  State<ControllerScreen> createState() => _ControllerScreenState();
}

class _ControllerScreenState extends State<ControllerScreen> {
  final BluetoothService _btService = BluetoothService();
  int _speed = 1;
  double _joystickX = 0.0;
  double _joystickY = 0.0;

  @override
  void initState() {
    super.initState();
    _btService.addListener(_onBtChange);
    // Keep status bar hidden in landscape
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  void _onBtChange() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _btService.removeListener(_onBtChange);
    _btService.dispose();
    super.dispose();
  }

  // ── Controls ──────────────────────────────────────────────────────────────

  void _onDirectionChanged(SwipeDirection dir) {
    String cmd;
    double nx = 0, ny = 0;

    switch (dir) {
      case SwipeDirection.forward:
        cmd = 'F$_speed\n';
        ny = -1.0;
        break;
      case SwipeDirection.backward:
        cmd = 'B$_speed\n';
        ny = 1.0;
        break;
      case SwipeDirection.left:
        cmd = 'L$_speed\n';
        nx = -1.0;
        break;
      case SwipeDirection.right:
        cmd = 'R$_speed\n';
        nx = 1.0;
        break;
      case SwipeDirection.none:
        cmd = 'S\n';
        break;
    }

    setState(() {
      _joystickX = nx;
      _joystickY = ny;
    });
    _btService.sendCommand(cmd);
  }

  void _onSpeedChanged(int speed) {
    setState(() => _speed = speed);
    _btService.sendCommand('V$speed\n');
  }

  void _showBluetoothDialog() {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.6),
      builder: (_) => BluetoothDialog(
        bluetoothService: _btService,
        onDeviceSelected: (_) => setState(() {}),
      ),
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final bool connected = _btService.isConnected;
    final String deviceName = _btService.connectedDeviceName ?? '';

    return Scaffold(
      backgroundColor: AppTheme.darkBg,
      body: Column(
        children: [
          _TopBar(
            isConnected: connected,
            deviceName: deviceName,
            joystickX: _joystickX,
            joystickY: _joystickY,
            onConnectTap: connected
                ? () => _btService.disconnect()
                : _showBluetoothDialog,
          ),
          Expanded(
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 28.0, vertical: 10.0),
              child: Row(
                children: [
                  // ── Left: Joystick ──────────────────────────
                  Expanded(
                    flex: 3,
                    child: Center(
                      child: JoystickWidget(
                        enabled: connected,
                        onDirectionChanged: _onDirectionChanged,
                      ),
                    ),
                  ),

                  // ── Centre: Speed card ──────────────────────
                  Expanded(
                    flex: 2,
                    child: Center(
                      child: SpeedIndicatorCard(speed: _speed),
                    ),
                  ),

                  // ── Right: Speed buttons ────────────────────
                  Expanded(
                    flex: 2,
                    child: Center(
                      child: SpeedControlWidget(
                        currentSpeed: _speed,
                        onSpeedChanged: _onSpeedChanged,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          _BottomBar(),
        ],
      ),
    );
  }
}

// ── Top Bar ───────────────────────────────────────────────────────────────────

class _TopBar extends StatelessWidget {
  final bool isConnected;
  final String deviceName;
  final double joystickX;
  final double joystickY;
  final VoidCallback onConnectTap;

  const _TopBar({
    required this.isConnected,
    required this.deviceName,
    required this.joystickX,
    required this.joystickY,
    required this.onConnectTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(
        color: AppTheme.darkCard,
        border: Border(
          bottom: BorderSide(color: AppTheme.borderColor, width: 1),
        ),
      ),
      child: Row(
        children: [
          // Logo badge
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: AppTheme.accentBlue,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.accentBlue.withValues(alpha: 0.4),
                  blurRadius: 8,
                )
              ],
            ),
            child: const Icon(Icons.bolt, color: Colors.white, size: 16),
          ),
          const SizedBox(width: 10),

          // Title
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'SUMOBOT CONTROLLER',
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  letterSpacing: 1.2,
                ),
              ),
              const Text(
                'Microcontroller Interface v1.0',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 9,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),

          const Spacer(),

          // Connect / disconnect button
          GestureDetector(
            onTap: onConnectTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.accentBlue,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.accentBlue.withValues(alpha: 0.35),
                    blurRadius: 10,
                  )
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.bluetooth, color: Colors.white, size: 14),
                  const SizedBox(width: 6),
                  Text(
                    isConnected ? deviceName : 'Connect',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 14),

          // Status dot + label
          Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isConnected
                      ? AppTheme.connected
                      : AppTheme.disconnected,
                  boxShadow: [
                    BoxShadow(
                      color: (isConnected
                              ? AppTheme.connected
                              : AppTheme.disconnected)
                          .withValues(alpha: 0.6),
                      blurRadius: 6,
                      spreadRadius: 1,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 5),
              Text(
                isConnected ? 'Connected' : 'Disconnected',
                style: TextStyle(
                  color: isConnected
                      ? AppTheme.connected
                      : AppTheme.disconnected,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(width: 14),

          // XY readout
          Text(
            'X: ${joystickX.toStringAsFixed(2)} | Y: ${joystickY.toStringAsFixed(2)}',
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Bottom Bar ────────────────────────────────────────────────────────────────

class _BottomBar extends StatelessWidget {
  const _BottomBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(
        color: AppTheme.darkCard,
        border: Border(
          top: BorderSide(color: AppTheme.borderColor, width: 1),
        ),
      ),
      child: const Row(
        children: [
          Text(
            '© 2026 Sumobot Control System',
            style: TextStyle(color: AppTheme.textMuted, fontSize: 9),
          ),
          Spacer(),
          Text(
            'Ready for Combat',
            style: TextStyle(color: AppTheme.textMuted, fontSize: 9),
          ),
        ],
      ),
    );
  }
}
