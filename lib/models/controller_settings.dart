import 'package:shared_preferences/shared_preferences.dart';

class ControllerSettings {
  bool joysticksSwapped;
  bool driveJoystickInvertX;
  bool driveJoystickInvertY;
  bool headJoystickInvertX;
  bool headJoystickInvertY;
  double driveMaxSpeed;
  double headSensitivity;
  double driveDeadzone;
  double headDeadzone;
  bool driveSmoothing;
  bool headSmoothing;
  double driveSmoothingFactor;
  double headSmoothingFactor;
  int panServoMin;
  int panServoMax;
  int tiltServoMin;
  int tiltServoMax;

  ControllerSettings({
    this.joysticksSwapped = false,
    this.driveJoystickInvertX = false,
    this.driveJoystickInvertY = false,
    this.headJoystickInvertX = false,
    this.headJoystickInvertY = false,
    this.driveMaxSpeed = 0.8,
    this.headSensitivity = 0.5,
    this.driveDeadzone = 0.1,
    this.headDeadzone = 0.15,
    this.driveSmoothing = true,
    this.headSmoothing = true,
    this.driveSmoothingFactor = 0.3,
    this.headSmoothingFactor = 0.4,
    this.panServoMin = 0,
    this.panServoMax = 180,
    this.tiltServoMin = 0,
    this.tiltServoMax = 180,
  });

  // Save settings to SharedPreferences
  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('joysticksSwapped', joysticksSwapped);
    await prefs.setBool('driveJoystickInvertX', driveJoystickInvertX);
    await prefs.setBool('driveJoystickInvertY', driveJoystickInvertY);
    await prefs.setBool('headJoystickInvertX', headJoystickInvertX);
    await prefs.setBool('headJoystickInvertY', headJoystickInvertY);
    await prefs.setDouble('driveMaxSpeed', driveMaxSpeed);
    await prefs.setDouble('headSensitivity', headSensitivity);
    await prefs.setDouble('driveDeadzone', driveDeadzone);
    await prefs.setDouble('headDeadzone', headDeadzone);
    await prefs.setBool('driveSmoothing', driveSmoothing);
    await prefs.setBool('headSmoothing', headSmoothing);
    await prefs.setDouble('driveSmoothingFactor', driveSmoothingFactor);
    await prefs.setDouble('headSmoothingFactor', headSmoothingFactor);
    await prefs.setInt('panServoMin', panServoMin);
    await prefs.setInt('panServoMax', panServoMax);
    await prefs.setInt('tiltServoMin', tiltServoMin);
    await prefs.setInt('tiltServoMax', tiltServoMax);
  }

  // Load settings from SharedPreferences
  static Future<ControllerSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    return ControllerSettings(
      joysticksSwapped: prefs.getBool('joysticksSwapped') ?? false,
      driveJoystickInvertX: prefs.getBool('driveJoystickInvertX') ?? false,
      driveJoystickInvertY: prefs.getBool('driveJoystickInvertY') ?? false,
      headJoystickInvertX: prefs.getBool('headJoystickInvertX') ?? false,
      headJoystickInvertY: prefs.getBool('headJoystickInvertY') ?? false,
      driveMaxSpeed: prefs.getDouble('driveMaxSpeed') ?? 0.8,
      headSensitivity: prefs.getDouble('headSensitivity') ?? 0.5,
      driveDeadzone: prefs.getDouble('driveDeadzone') ?? 0.1,
      headDeadzone: prefs.getDouble('headDeadzone') ?? 0.15,
      driveSmoothing: prefs.getBool('driveSmoothing') ?? true,
      headSmoothing: prefs.getBool('headSmoothing') ?? true,
      driveSmoothingFactor: prefs.getDouble('driveSmoothingFactor') ?? 0.3,
      headSmoothingFactor: prefs.getDouble('headSmoothingFactor') ?? 0.4,
      panServoMin: prefs.getInt('panServoMin') ?? 0,
      panServoMax: prefs.getInt('panServoMax') ?? 180,
      tiltServoMin: prefs.getInt('tiltServoMin') ?? 0,
      tiltServoMax: prefs.getInt('tiltServoMax') ?? 180,
    );
  }

  // Reset to defaults
  Future<void> reset() async {
    joysticksSwapped = false;
    driveJoystickInvertX = false;
    driveJoystickInvertY = false;
    headJoystickInvertX = false;
    headJoystickInvertY = false;
    driveMaxSpeed = 0.8;
    headSensitivity = 0.5;
    driveDeadzone = 0.1;
    headDeadzone = 0.15;
    driveSmoothing = true;
    headSmoothing = true;
    driveSmoothingFactor = 0.3;
    headSmoothingFactor = 0.4;
    panServoMin = 0;
    panServoMax = 180;
    tiltServoMin = 0;
    tiltServoMax = 180;
    await save();
  }
}
