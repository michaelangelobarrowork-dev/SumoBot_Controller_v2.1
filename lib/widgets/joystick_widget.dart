import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum SwipeDirection { none, forward, backward, left, right }

class JoystickWidget extends StatefulWidget {
  final Function(SwipeDirection) onDirectionChanged;
  final bool enabled;

  const JoystickWidget({
    super.key,
    required this.onDirectionChanged,
    this.enabled = true,
  });

  @override
  State<JoystickWidget> createState() => _JoystickWidgetState();
}

class _JoystickWidgetState extends State<JoystickWidget>
    with SingleTickerProviderStateMixin {
  static const double _outerRadius = 70.0;
  static const double _knobRadius  = 26.0;
  static const double _maxTravel   = _outerRadius - _knobRadius - 2;
  static const double _deadzone    = 14.0;

  Offset _knobPos = Offset.zero;
  SwipeDirection _direction = SwipeDirection.none;
  Offset? _startLocal;

  late AnimationController _snapCtrl;
  Animation<Offset>? _snapAnim;

  @override
  void initState() {
    super.initState();
    _snapCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    );
  }

  @override
  void dispose() {
    _snapCtrl.dispose();
    super.dispose();
  }

  // Clamp knob within the ring
  Offset _clamp(Offset raw) {
    final d = raw.distance;
    return d > _maxTravel ? raw / d * _maxTravel : raw;
  }

  SwipeDirection _calcDir(Offset delta) {
    if (delta.dx.abs() < _deadzone && delta.dy.abs() < _deadzone) {
      return SwipeDirection.none;
    }
    return delta.dx.abs() >= delta.dy.abs()
        ? (delta.dx > 0 ? SwipeDirection.right : SwipeDirection.left)
        : (delta.dy > 0 ? SwipeDirection.backward : SwipeDirection.forward);
  }

  void _snapBack() {
    final begin = _knobPos;
    _snapAnim = Tween<Offset>(begin: begin, end: Offset.zero)
        .animate(CurvedAnimation(parent: _snapCtrl, curve: Curves.easeOut));
    _snapAnim!.addListener(() {
      if (mounted) setState(() => _knobPos = _snapAnim!.value);
    });
    _snapCtrl.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'MOVEMENT',
          style: TextStyle(
            color: AppTheme.accentGlow,
            fontSize: 10,
            letterSpacing: 3,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        GestureDetector(
          onPanStart: widget.enabled
              ? (d) {
                  _snapCtrl.stop();
                  _startLocal = d.localPosition;
                }
              : null,
          onPanUpdate: widget.enabled
              ? (d) {
                  if (_startLocal == null) return;
                  final raw = d.localPosition - _startLocal!;
                  final clamped = _clamp(raw);
                  final dir = _calcDir(raw);
                  setState(() => _knobPos = clamped);
                  if (dir != _direction) {
                    _direction = dir;
                    widget.onDirectionChanged(dir);
                  }
                }
              : null,
          onPanEnd: widget.enabled
              ? (_) {
                  _startLocal = null;
                  if (_direction != SwipeDirection.none) {
                    _direction = SwipeDirection.none;
                    widget.onDirectionChanged(SwipeDirection.none);
                  }
                  _snapBack();
                }
              : null,
          child: SizedBox(
            width: _outerRadius * 2,
            height: _outerRadius * 2,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Outer ring
                Container(
                  width: _outerRadius * 2,
                  height: _outerRadius * 2,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.darkCard,
                    border: Border.all(
                      color: widget.enabled
                          ? AppTheme.borderColor
                          : AppTheme.textMuted.withValues(alpha: 0.3),
                      width: 1.5,
                    ),
                  ),
                ),
                // Cardinal tick marks
                _tick(top: 6),
                _tick(bottom: 6),
                _tick(left: 6),
                _tick(right: 6),
                // Knob
                Transform.translate(
                  offset: _knobPos,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 80),
                    width: _knobRadius * 2,
                    height: _knobRadius * 2,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: widget.enabled
                            ? [
                                AppTheme.accentBlueBright,
                                AppTheme.accentBlue,
                              ]
                            : [
                                AppTheme.textSecondary,
                                AppTheme.textMuted,
                              ],
                      ),
                      boxShadow: widget.enabled
                          ? [
                              BoxShadow(
                                color:
                                    AppTheme.accentBlueBright.withValues(alpha: 0.5),
                                blurRadius: 16,
                                spreadRadius: 2,
                              ),
                            ]
                          : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 120),
          child: Text(
            _dirLabel,
            key: ValueKey(_direction),
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 9,
              letterSpacing: 2,
            ),
          ),
        ),
      ],
    );
  }

  String get _dirLabel {
    switch (_direction) {
      case SwipeDirection.forward:  return 'FORWARD';
      case SwipeDirection.backward: return 'BACKWARD';
      case SwipeDirection.left:     return 'LEFT';
      case SwipeDirection.right:    return 'RIGHT';
      case SwipeDirection.none:     return '';
    }
  }

  Widget _tick({double? top, double? bottom, double? left, double? right}) {
    final bool isH = left != null || right != null;
    return Positioned(
      top: isH ? _outerRadius - 1 : top,
      bottom: isH ? null : bottom,
      left: left,
      right: right,
      child: Container(
        width: isH ? 8 : 2,
        height: isH ? 2 : 8,
        color: AppTheme.textMuted,
      ),
    );
  }
}
