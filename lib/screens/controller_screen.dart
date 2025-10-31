import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import '../services/bluetooth_service.dart';
import '../widgets/dual_axis_joystick.dart';
import '../widgets/compact_servo_slider.dart';
import '../models/controller_settings.dart';
import 'settings_screen.dart';
import 'arm_control_screen.dart';
import 'device_list_screen.dart';

class ControllerScreen extends StatefulWidget {
  final BluetoothService? bluetoothService;
  final String? deviceName;

  const ControllerScreen({
    super.key,
    this.bluetoothService,
    this.deviceName,
  });

  @override
  State<ControllerScreen> createState() => _ControllerScreenState();
}

class _ControllerScreenState extends State<ControllerScreen> {
  bool _isConnected = false;
  StreamSubscription<String>? _messageSubscription;
  late ControllerSettings _settings;
  bool _settingsLoaded = false;

  // Drive joystick values
  double _driveX = 0.0;
  double _driveY = 0.0;

  // Current servo positions for pan/tilt
  int _panPosition = 90;
  int _tiltPosition = 90;

  // Arm servo positions (remapped)
  int _gripperPosition = 90; // Servo 0 - Continuous rotation servo
  int _wristUpDownPosition = 90; // Servo 1 - Wrist up/down
  int _wristSidePosition = 90; // Servo 2 - Wrist side to side
  int _baseRotationPosition = 90; // Servo 3 - Base up/down

  // Max speed slider
  double _maxSpeed = 0.8;

  @override
  void initState() {
    super.initState();
    _loadSettings();
    
    if (widget.bluetoothService != null) {
      _isConnected = true;
      _messageSubscription = widget.bluetoothService!.messageStream.listen(
        (message) {
          // Handle incoming messages
        },
        onError: (_) {
          setState(() => _isConnected = false);
        },
        onDone: () {
          setState(() => _isConnected = false);
        },
      );
    }

    // Lock orientation to landscape
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  Future<void> _loadSettings() async {
    _settings = await ControllerSettings.load();
    setState(() {
      _settingsLoaded = true;
      _maxSpeed = _settings.driveMaxSpeed;
    });
  }

  @override
  void dispose() {
    _messageSubscription?.cancel();
    widget.bluetoothService?.disconnect();
    // Reset orientation
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    super.dispose();
  }

  void _emergencyStop() {
    setState(() {
      _driveX = 0.0;
      _driveY = 0.0;
    });
    if (widget.bluetoothService != null && _isConnected) {
      widget.bluetoothService!.sendMotor(0, 0);
    }
  }

  void _updateDrive(double x, double y) {
    setState(() {
      _driveX = x;
      _driveY = y;
    });

    if (widget.bluetoothService == null || !_isConnected) return;

    // Convert joystick to tank drive
    double left = y + x;
    double right = y - x;

    // Clamp values
    left = left.clamp(-1.0, 1.0);
    right = right.clamp(-1.0, 1.0);

    // Apply max speed
    left *= _maxSpeed;
    right *= _maxSpeed;

    // Convert to motor values (-255 to 255)
    final leftSpeed = (left * 255).round();
    final rightSpeed = (right * 255).round();

    // Send to Bluetooth (swapped: right motor first, left motor second)
    widget.bluetoothService!.sendMotor(rightSpeed, leftSpeed);
  }

  void _updateHead(double x, double y) {
    if (widget.bluetoothService == null || !_isConnected) return;

    // Map joystick to servo positions with limits
    final panRange = _settings.panServoMax - _settings.panServoMin;
    final tiltRange = _settings.tiltServoMax - _settings.tiltServoMin;

    setState(() {
      _panPosition = (_settings.panServoMin + (panRange / 2) + (x * panRange / 2 * _settings.headSensitivity)).round();
      _tiltPosition = (_settings.tiltServoMin + (tiltRange / 2) + (y * tiltRange / 2 * _settings.headSensitivity)).round();

      _panPosition = _panPosition.clamp(_settings.panServoMin, _settings.panServoMax);
      _tiltPosition = _tiltPosition.clamp(_settings.tiltServoMin, _settings.tiltServoMax);
    });

    // Servo 4 = Pan, Servo 5 = Tilt
    widget.bluetoothService!.sendServo(4, _panPosition);
    widget.bluetoothService!.sendServo(5, _tiltPosition);
  }

  void _updateServo(int servoNum, int angle) {
    if (widget.bluetoothService == null || !_isConnected) return;
    widget.bluetoothService!.sendServo(servoNum, angle);
  }

  void _disconnect() {
    widget.bluetoothService?.disconnect();
    Navigator.pop(context);
  }

  Future<void> _connectBluetooth() async {
    final BluetoothService btService = widget.bluetoothService ?? BluetoothService();
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DeviceListScreen(
          bluetoothService: btService,
        ),
      ),
    );
    if (result != null && mounted) {
      setState(() {
        _isConnected = true;
      });
    }
  }

  Future<void> _openSettings() async {
    final result = await Navigator.push<ControllerSettings>(
      context,
      MaterialPageRoute(
        builder: (context) => SettingsScreen(settings: _settings),
      ),
    );
    if (result != null) {
      setState(() {
        _settings = result;
      });
    }
  }

  void _openArmControl() {
    if (widget.bluetoothService == null || !_isConnected) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please connect to a robot first'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ArmControlScreen(
          bluetoothService: widget.bluetoothService!,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_settingsLoaded) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final driveJoystick = DualAxisJoystick(
      label: 'DRIVE',
      onChanged: _updateDrive,
      invertX: _settings.driveJoystickInvertX,
      invertY: _settings.driveJoystickInvertY,
      color: Colors.green,
      deadzone: _settings.driveDeadzone,
    );

    final headJoystick = DualAxisJoystick(
      label: 'HEAD (Pan/Tilt)',
      onChanged: _updateHead,
      invertX: _settings.headJoystickInvertX,
      invertY: _settings.headJoystickInvertY,
      color: Colors.orange,
      deadzone: _settings.headDeadzone,
    );

    return WillPopScope(
      onWillPop: () async {
        _emergencyStop();
        widget.bluetoothService?.disconnect();
        return true;
      },
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF667eea),
                Color(0xFF764ba2),
              ],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                // Compact top bar with all status info
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  color: Colors.black.withOpacity(0.3),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Left: Connection status
                      Row(
                        children: [
                          Icon(
                            _isConnected ? Icons.bluetooth_connected : Icons.bluetooth_disabled,
                            size: 12,
                            color: _isConnected ? Colors.green : Colors.red,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            widget.deviceName ?? (_isConnected ? 'Connected' : 'Practice'),
                            style: const TextStyle(
                              fontSize: 10,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      // Center: Status data
                      Row(
                        children: [
                          Text(
                            'Drive: X${(_driveX * 100).round()}% Y${(_driveY * 100).round()}%',
                            style: const TextStyle(fontSize: 9, color: Colors.greenAccent),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Head: P${_panPosition}° T${_tiltPosition}°',
                            style: const TextStyle(fontSize: 9, color: Colors.orangeAccent),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Speed: ${(_maxSpeed * 100).round()}%',
                            style: const TextStyle(fontSize: 9, color: Colors.blueAccent),
                          ),
                        ],
                      ),
                      // Right: Action buttons
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.settings, color: Colors.white, size: 16),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                            onPressed: _openSettings,
                          ),
                          IconButton(
                            icon: const Icon(Icons.power_settings_new, color: Colors.white, size: 16),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                            onPressed: _disconnect,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Main control area
                Expanded(
                  child: Row(
                    children: [
                      // Left joystick area
                      Expanded(
                        child: Center(
                          child: _settings.joysticksSwapped ? headJoystick : driveJoystick,
                        ),
                      ),
                      // Center controls - Arm servos
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Swap joysticks button
                            IconButton(
                              icon: const Icon(
                                Icons.swap_horiz,
                                color: Colors.white,
                                size: 24,
                              ),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              onPressed: () {
                                setState(() {
                                  _settings.joysticksSwapped = !_settings.joysticksSwapped;
                                });
                                _settings.save();
                              },
                            ),
                            const SizedBox(height: 12),
                            // Arm servo sliders
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CompactServoSlider(
                                  label: 'Grip',
                                  value: _gripperPosition,
                                  isContinuous: true,
                                  onChanged: (value) {
                                    setState(() => _gripperPosition = value);
                                    widget.bluetoothService?.sendServo(0, value);
                                  },
                                ),
                                const SizedBox(width: 10),
                                CompactServoSlider(
                                  label: 'Wrist\nU/D',
                                  value: _wristUpDownPosition,
                                  onChanged: (value) {
                                    setState(() => _wristUpDownPosition = value);
                                    widget.bluetoothService?.sendServo(1, value);
                                  },
                                ),
                                const SizedBox(width: 10),
                                CompactServoSlider(
                                  label: 'Wrist\nL/R',
                                  value: _wristSidePosition,
                                  onChanged: (value) {
                                    setState(() => _wristSidePosition = value);
                                    widget.bluetoothService?.sendServo(2, value);
                                  },
                                ),
                                const SizedBox(width: 10),
                                CompactServoSlider(
                                  label: 'Base',
                                  value: _baseRotationPosition,
                                  onChanged: (value) {
                                    setState(() => _baseRotationPosition = value);
                                    widget.bluetoothService?.sendServo(3, value);
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            // Emergency stop (smaller)
                            ElevatedButton(
                              onPressed: _emergencyStop,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.all(12),
                                shape: const CircleBorder(),
                                elevation: 8,
                                minimumSize: Size.zero,
                              ),
                              child: const Icon(Icons.stop, size: 24),
                            ),
                          ],
                        ),
                      ),
                      // Right joystick area with max speed slider
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Max speed slider (vertical)
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const RotatedBox(
                                  quarterTurns: 3,
                                  child: Text(
                                    'MAX SPEED',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                RotatedBox(
                                  quarterTurns: 3,
                                  child: SizedBox(
                                    width: 150,
                                    child: SliderTheme(
                                      data: SliderThemeData(
                                        trackHeight: 6,
                                        thumbShape: const RoundSliderThumbShape(
                                          enabledThumbRadius: 10,
                                        ),
                                        overlayShape: const RoundSliderOverlayShape(
                                          overlayRadius: 16,
                                        ),
                                        activeTrackColor: Colors.green,
                                        inactiveTrackColor: Colors.white30,
                                        thumbColor: Colors.white,
                                      ),
                                      child: Slider(
                                        value: _maxSpeed,
                                        min: 0.2,
                                        max: 1.0,
                                        divisions: 16,
                                        onChanged: (value) {
                                          setState(() => _maxSpeed = value);
                                        },
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '${(_maxSpeed * 100).round()}%',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 16),
                            // Head joystick
                            _settings.joysticksSwapped ? driveJoystick : headJoystick,
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
