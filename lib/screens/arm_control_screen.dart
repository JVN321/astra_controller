import 'package:flutter/material.dart';
import '../services/bluetooth_service.dart';
import '../widgets/servo_control.dart';

class ArmControlScreen extends StatefulWidget {
  final BluetoothService bluetoothService;

  const ArmControlScreen({
    super.key,
    required this.bluetoothService,
  });

  @override
  State<ArmControlScreen> createState() => _ArmControlScreenState();
}

class _ArmControlScreenState extends State<ArmControlScreen> {
  final List<int> _servoPositions = [90, 90, 90, 90];
  final List<String> _servoLabels = [
    'Gripper (Continuous)',
    'Wrist Up/Down',
    'Wrist Side-to-Side',
    'Base Rotation',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Arm Control'),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF667eea),
              Color(0xFF764ba2),
            ],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Robotic Arm Servos',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      ...List.generate(4, (index) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 20),
                          child: ServoControl(
                            servoNumber: index,
                            label: _servoLabels[index],
                            initialValue: _servoPositions[index],
                            onChanged: (value) {
                              setState(() {
                                _servoPositions[index] = value;
                              });
                              widget.bluetoothService.sendServo(index, value);
                            },
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Text(
                        'Quick Positions',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => _setPresetPosition([90, 90, 90, 90]),
                              child: const Text('Home'),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.all(16),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => _setPresetPosition([90, 45, 45, 60]),
                              child: const Text('Reach'),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.all(16),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => _setPresetPosition([90, 135, 135, 30]),
                              child: const Text('Rest'),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.all(16),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => _setPresetPosition([0, 90, 90, 90]),
                              child: const Text('Left'),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.all(16),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _setPresetPosition(List<int> positions) {
    setState(() {
      for (int i = 0; i < positions.length; i++) {
        _servoPositions[i] = positions[i];
        widget.bluetoothService.sendServo(i, positions[i]);
      }
    });
  }
}
