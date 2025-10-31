import 'package:flutter/material.dart';
import 'dart:math';
import 'dart:async';

class DualAxisJoystick extends StatefulWidget {
  final String label;
  final Function(double x, double y) onChanged;
  final bool invertX;
  final bool invertY;
  final Color color;
  final double deadzone;
  final bool smoothing;
  final double smoothingFactor;

  const DualAxisJoystick({
    super.key,
    required this.label,
    required this.onChanged,
    this.invertX = false,
    this.invertY = false,
    this.color = Colors.blue,
    this.deadzone = 0.1,
    this.smoothing = true,
    this.smoothingFactor = 0.3,
  });

  @override
  State<DualAxisJoystick> createState() => _DualAxisJoystickState();
}

class _DualAxisJoystickState extends State<DualAxisJoystick> {
  Offset _position = Offset.zero;
  Offset _targetPosition = Offset.zero;
  final double _joystickRadius = 20; // Thumb size
  final double _baseRadius = 120; // Even larger movement area
  Timer? _smoothingTimer;

  @override
  void initState() {
    super.initState();
    if (widget.smoothing) {
      _startSmoothingTimer();
    }
  }

  @override
  void dispose() {
    _smoothingTimer?.cancel();
    super.dispose();
  }

  void _startSmoothingTimer() {
    _smoothingTimer = Timer.periodic(const Duration(milliseconds: 16), (timer) {
      if (widget.smoothing) {
        // Smooth towards target
        final dx = (_targetPosition.dx - _position.dx) * widget.smoothingFactor;
        final dy = (_targetPosition.dy - _position.dy) * widget.smoothingFactor;

        if (dx.abs() > 0.1 || dy.abs() > 0.1) {
          setState(() {
            _position = Offset(
              _position.dx + dx,
              _position.dy + dy,
            );
          });
          _sendValues();
        }
      }
    });
  }

  void _updatePosition(Offset localPosition) {
    final center = Offset(_baseRadius, _baseRadius);
    final delta = localPosition - center;
    final distance = min(delta.distance, _baseRadius - _joystickRadius);
    final angle = atan2(delta.dy, delta.dx);

    final newTarget = Offset(
      cos(angle) * distance,
      sin(angle) * distance,
    );

    setState(() {
      _targetPosition = newTarget;
      if (!widget.smoothing) {
        _position = newTarget;
        _sendValues();
      }
    });
  }

  void _sendValues() {
    // Convert to -1 to 1 range
    double x = _position.dx / (_baseRadius - _joystickRadius);
    double y = -_position.dy / (_baseRadius - _joystickRadius); // Invert Y for intuitive up/down

    // Apply deadzone
    if (x.abs() < widget.deadzone) x = 0.0;
    if (y.abs() < widget.deadzone) y = 0.0;

    // Apply inversions
    if (widget.invertX) x = -x;
    if (widget.invertY) y = -y;

    widget.onChanged(x, y);
  }

  void _resetPosition() {
    setState(() {
      _position = Offset.zero;
      _targetPosition = Offset.zero;
    });
    widget.onChanged(0, 0);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          widget.label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        GestureDetector(
          onPanUpdate: (details) {
            _updatePosition(details.localPosition);
          },
          onPanEnd: (_) {
            _resetPosition();
          },
          child: Container(
            width: _baseRadius * 2,
            height: _baseRadius * 2,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.black.withOpacity(0.3),
              border: Border.all(
                color: widget.color.withOpacity(0.5),
                width: 3,
              ),
            ),
            child: Stack(
              children: [
                // Center crosshair
                Center(
                  child: Container(
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.5),
                    ),
                  ),
                ),
                // Joystick knob
                Positioned(
                  left: _baseRadius + _position.dx - _joystickRadius,
                  top: _baseRadius + _position.dy - _joystickRadius,
                  child: Container(
                    width: _joystickRadius * 2,
                    height: _joystickRadius * 2,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          widget.color.withOpacity(0.8),
                          widget.color,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: widget.color.withOpacity(0.5),
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Icon(
                        Icons.control_camera,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'X: ${(_position.dx / (_baseRadius - _joystickRadius) * 100).round()}%  Y: ${(-_position.dy / (_baseRadius - _joystickRadius) * 100).round()}%',
          style: TextStyle(
            color: Colors.white.withOpacity(0.8),
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
