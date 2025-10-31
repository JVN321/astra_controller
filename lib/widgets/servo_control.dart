import 'package:flutter/material.dart';

class ServoControl extends StatefulWidget {
  final int servoNumber;
  final String label;
  final int initialValue;
  final Function(int) onChanged;

  const ServoControl({
    super.key,
    required this.servoNumber,
    required this.label,
    this.initialValue = 90,
    required this.onChanged,
  });

  @override
  State<ServoControl> createState() => _ServoControlState();
}

class _ServoControlState extends State<ServoControl> {
  late int _currentValue;

  @override
  void initState() {
    super.initState();
    _currentValue = widget.initialValue;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              widget.label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF667eea),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$_currentValue°',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            const Text(
              '0°',
              style: TextStyle(fontSize: 11, color: Colors.grey),
            ),
            Expanded(
              child: Slider(
                value: _currentValue.toDouble(),
                min: 0,
                max: 180,
                divisions: 180,
                onChanged: (value) {
                  setState(() => _currentValue = value.round());
                  widget.onChanged(_currentValue);
                },
              ),
            ),
            const Text(
              '180°',
              style: TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ],
        ),
      ],
    );
  }
}
