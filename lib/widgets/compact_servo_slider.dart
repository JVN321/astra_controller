import 'package:flutter/material.dart';

class CompactServoSlider extends StatelessWidget {
  final String label;
  final int value;
  final Function(int) onChanged;
  final bool isContinuous;

  const CompactServoSlider({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.isContinuous = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 6),
        RotatedBox(
          quarterTurns: 3,
          child: SizedBox(
            width: 140, // Much larger
            child: SliderTheme(
              data: SliderThemeData(
                trackHeight: 10,
                thumbShape: const RoundSliderThumbShape(
                  enabledThumbRadius: 14,
                ),
                overlayShape: const RoundSliderOverlayShape(
                  overlayRadius: 20,
                ),
                activeTrackColor: Colors.blue,
                inactiveTrackColor: Colors.white30,
                thumbColor: Colors.white,
              ),
              child: Slider(
                value: value.toDouble(),
                min: 0,
                max: 180,
                divisions: 180,
                onChanged: (newValue) {
                  onChanged(newValue.round());
                },
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          isContinuous 
              ? (value > 95 ? 'FWD' : value < 85 ? 'REV' : 'STOP')
              : '$value°',
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
