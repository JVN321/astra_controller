import 'package:flutter/material.dart';
import '../models/controller_settings.dart';

class SettingsScreen extends StatefulWidget {
  final ControllerSettings settings;

  const SettingsScreen({
    super.key,
    required this.settings,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late ControllerSettings _settings;

  @override
  void initState() {
    super.initState();
    _settings = widget.settings;
  }

  Future<void> _saveSettings() async {
    await _settings.save();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Settings saved successfully'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context, _settings);
    }
  }

  Future<void> _resetSettings() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Settings'),
        content: const Text('Are you sure you want to reset all settings to default?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _settings.reset();
      setState(() {
        _settings = ControllerSettings();
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Settings reset to defaults')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Controller Settings'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveSettings,
          ),
        ],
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
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Joystick Layout
            _buildCard(
              title: 'Joystick Layout',
              children: [
                SwitchListTile(
                  title: const Text('Swap Joystick Sides'),
                  subtitle: const Text('Switch left and right joystick positions'),
                  value: _settings.joysticksSwapped,
                  onChanged: (value) {
                    setState(() => _settings.joysticksSwapped = value);
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Drive Joystick Settings
            _buildCard(
              title: 'Drive Joystick',
              children: [
                SwitchListTile(
                  title: const Text('Invert X-Axis'),
                  subtitle: const Text('Reverse left/right control'),
                  value: _settings.driveJoystickInvertX,
                  onChanged: (value) {
                    setState(() => _settings.driveJoystickInvertX = value);
                  },
                ),
                SwitchListTile(
                  title: const Text('Invert Y-Axis'),
                  subtitle: const Text('Reverse forward/backward control'),
                  value: _settings.driveJoystickInvertY,
                  onChanged: (value) {
                    setState(() => _settings.driveJoystickInvertY = value);
                  },
                ),
                const Divider(),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Drive Max Speed',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            '${(_settings.driveMaxSpeed * 100).round()}%',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF667eea),
                            ),
                          ),
                        ],
                      ),
                      Slider(
                        value: _settings.driveMaxSpeed,
                        min: 0.2,
                        max: 1.0,
                        divisions: 16,
                        onChanged: (value) {
                          setState(() => _settings.driveMaxSpeed = value);
                        },
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Drive Deadzone',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            '${(_settings.driveDeadzone * 100).round()}%',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF667eea),
                            ),
                          ),
                        ],
                      ),
                      Slider(
                        value: _settings.driveDeadzone,
                        min: 0.0,
                        max: 0.3,
                        divisions: 30,
                        onChanged: (value) {
                          setState(() => _settings.driveDeadzone = value);
                        },
                      ),
                      const Text(
                        'Prevents drift by ignoring small movements',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Head Joystick Settings
            _buildCard(
              title: 'Head Joystick (Pan/Tilt)',
              children: [
                SwitchListTile(
                  title: const Text('Invert X-Axis (Pan)'),
                  subtitle: const Text('Reverse left/right pan'),
                  value: _settings.headJoystickInvertX,
                  onChanged: (value) {
                    setState(() => _settings.headJoystickInvertX = value);
                  },
                ),
                SwitchListTile(
                  title: const Text('Invert Y-Axis (Tilt)'),
                  subtitle: const Text('Reverse up/down tilt'),
                  value: _settings.headJoystickInvertY,
                  onChanged: (value) {
                    setState(() => _settings.headJoystickInvertY = value);
                  },
                ),
                const Divider(),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Head Sensitivity',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            '${(_settings.headSensitivity * 100).round()}%',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF667eea),
                            ),
                          ),
                        ],
                      ),
                      Slider(
                        value: _settings.headSensitivity,
                        min: 0.2,
                        max: 1.0,
                        divisions: 16,
                        onChanged: (value) {
                          setState(() => _settings.headSensitivity = value);
                        },
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Head Deadzone',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            '${(_settings.headDeadzone * 100).round()}%',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF667eea),
                            ),
                          ),
                        ],
                      ),
                      Slider(
                        value: _settings.headDeadzone,
                        min: 0.0,
                        max: 0.3,
                        divisions: 30,
                        onChanged: (value) {
                          setState(() => _settings.headDeadzone = value);
                        },
                      ),
                      const Text(
                        'Prevents jitter by ignoring small movements',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Servo Limits
            _buildCard(
              title: 'Servo Limits',
              children: [
                _buildServoDualSlider(
                  'Pan Servo (Left/Right)',
                  _settings.panServoMin,
                  _settings.panServoMax,
                  (min, max) {
                    setState(() {
                      _settings.panServoMin = min;
                      _settings.panServoMax = max;
                    });
                  },
                ),
                const Divider(),
                _buildServoDualSlider(
                  'Tilt Servo (Up/Down)',
                  _settings.tiltServoMin,
                  _settings.tiltServoMax,
                  (min, max) {
                    setState(() {
                      _settings.tiltServoMin = min;
                      _settings.tiltServoMax = max;
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Action Buttons
            ElevatedButton.icon(
              onPressed: _saveSettings,
              icon: const Icon(Icons.save),
              label: const Text('Save Settings'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(16),
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _resetSettings,
              icon: const Icon(Icons.refresh),
              label: const Text('Reset to Defaults'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white),
                padding: const EdgeInsets.all(16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard({required String title, required List<Widget> children}) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ...children,
        ],
      ),
    );
  }

  Widget _buildServoDualSlider(
    String label,
    int minValue,
    int maxValue,
    Function(int min, int max) onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Text('Min: '),
              Expanded(
                child: Slider(
                  value: minValue.toDouble(),
                  min: 0,
                  max: 180,
                  divisions: 36,
                  label: '$minValue°',
                  onChanged: (value) {
                    if (value < maxValue - 10) {
                      onChanged(value.round(), maxValue);
                    }
                  },
                ),
              ),
              Text('$minValue°'),
            ],
          ),
          Row(
            children: [
              const Text('Max: '),
              Expanded(
                child: Slider(
                  value: maxValue.toDouble(),
                  min: 0,
                  max: 180,
                  divisions: 36,
                  label: '$maxValue°',
                  onChanged: (value) {
                    if (value > minValue + 10) {
                      onChanged(minValue, value.round());
                    }
                  },
                ),
              ),
              Text('$maxValue°'),
            ],
          ),
        ],
      ),
    );
  }
}
