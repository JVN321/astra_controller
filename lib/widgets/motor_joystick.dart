import 'package:flutter/material.dart';

class MotorJoystick extends StatefulWidget {
  final String label;
  final double value;
  final Function(double) onChanged;

  const MotorJoystick({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  State<MotorJoystick> createState() => _MotorJoystickState();
}

class _MotorJoystickState extends State<MotorJoystick> {
  late double _value;

  @override
  void initState() {
    super.initState();
    _value = widget.value;
  }

  @override
  void didUpdateWidget(MotorJoystick oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      _value = widget.value;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          widget.label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: RotatedBox(
            quarterTurns: 3,
            child: SliderTheme(
              data: SliderThemeData(
                trackHeight: 40,
                thumbShape: const RoundSliderThumbShape(
                  enabledThumbRadius: 20,
                ),
                overlayShape: const RoundSliderOverlayShape(
                  overlayRadius: 30,
                ),
                activeTrackColor: _value > 0 ? Colors.green : Colors.orange,
                inactiveTrackColor: Colors.grey[300],
                thumbColor: _value == 0 ? Colors.grey : (_value > 0 ? Colors.green : Colors.orange),
              ),
              child: Slider(
                value: _value,
                min: -1.0,
                max: 1.0,
                divisions: 20,
                onChanged: (value) {
                  setState(() => _value = value);
                  widget.onChanged(value);
                },
                onChangeEnd: (value) {
                  // Return to center when released
                  setState(() => _value = 0.0);
                  widget.onChanged(0.0);
                },
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _value == 0
              ? 'STOP'
              : _value > 0
                  ? 'FWD ${(_value * 100).round()}%'
                  : 'REV ${(_value.abs() * 100).round()}%',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: _value == 0
                ? Colors.grey[600]
                : _value > 0
                    ? Colors.green
                    : Colors.orange,
          ),
        ),
      ],
    );
  }
}
