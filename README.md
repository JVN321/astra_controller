# ESP32 Robot Controller App

A Flutter mobile application for controlling an ESP32-based robot via Bluetooth Classic (SPP - Serial Port Profile).

## Features

- 🤖 Bluetooth Classic connection to ESP32-Robot
- 🎮 Dual motor control with vertical sliders
- 🔧 6 servo controls (0-180°)
- ⚙️ Adjustable sensitivity control
- 🛑 Emergency stop button
- 📊 Connection status indicator
- 🎨 Material Design 3 UI with gradient theme

## Prerequisites

- Flutter SDK (>=3.0.0)
- Android device with Bluetooth (Android 4.4+)
- ESP32-Robot already paired in Bluetooth settings
- ESP32 running `esp_main_bluetooth_only.ino` firmware

## Installation

### 1. Setup Flutter Project

```bash
cd robot_controller_app
flutter pub get
```

### 2. Configure Android Permissions

The app requires Bluetooth permissions. You'll need to add these to your `android/app/src/main/AndroidManifest.xml`:

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    
    <!-- Bluetooth permissions -->
    <uses-permission android:name="android.permission.BLUETOOTH"/>
    <uses-permission android:name="android.permission.BLUETOOTH_ADMIN"/>
    
    <!-- Android 12+ (API 31+) permissions -->
    <uses-permission android:name="android.permission.BLUETOOTH_CONNECT"/>
    <uses-permission android:name="android.permission.BLUETOOTH_SCAN"
                     android:maxSdkVersion="30"/>
    
    <!-- Location permission (required for Bluetooth scanning on Android 10-11) -->
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
    
    <application
        android:label="ESP32 Robot"
        android:name="${applicationName}"
        android:icon="@mipmap/ic_launcher">
        <!-- ... rest of the manifest ... -->
    </application>
</manifest>
```

### 3. Build and Install

**Debug Build:**
```bash
flutter run
```

**Release Build:**
```bash
flutter build apk --release
# APK will be at: build/app/outputs/flutter-apk/app-release.apk
```

## First-Time Setup

1. **Pair ESP32 in Android Bluetooth Settings:**
   - Open Android Settings → Bluetooth
   - Make sure ESP32-Robot is powered on
   - Tap "ESP32-Robot" to pair
   - PIN code: 1234 (if required)

2. **Launch App:**
   - Open "ESP32 Robot" app
   - Tap "Connect to Robot"
   - Select "ESP32-Robot" from the list
   - Wait for connection (blue indicator)

3. **Control Your Robot:**
   - Use vertical sliders to control left/right motors
   - Adjust sensitivity as needed (default: 60%)
   - Use servo sliders for arm/camera control
   - Tap EMERGENCY STOP to halt all motors

## Usage

### Motor Controls

- **Left Motor Slider:** Controls left-side motors
  - Top = Forward (255)
  - Center = Stop (0)
  - Bottom = Reverse (-255)
  - Auto-returns to center when released

- **Right Motor Slider:** Controls right-side motors
  - Same behavior as left motor
  - Independent control allows turning

- **Sensitivity:** Adjusts maximum motor speed (20%-100%)
  - Lower = smoother, slower control
  - Higher = faster, more responsive

### Servo Controls

- **Servo 0-3:** General purpose servos
- **Servo 4 (Pan):** Camera pan (left/right)
- **Servo 5 (Tilt):** Camera tilt (up/down)
- Range: 0° to 180°
- Real-time control (no button press needed)

### Emergency Stop

- Large red button at center
- Instantly stops all motors (sends `motor:0,0`)
- Does NOT disconnect Bluetooth
- Use before disconnecting or in emergencies

## Communication Protocol

The app communicates with ESP32 using text commands over Bluetooth SPP:

### Commands Sent (Phone → ESP32)

```
motor:<left>,<right>\n      # Motor control (-255 to 255)
servo:<num>,<angle>\n        # Servo control (0-5, 0-180°)
ping\n                       # Heartbeat (every 500ms)
```

**Examples:**
```
motor:150,150\n    → Forward
motor:-150,-150\n  → Backward
motor:-100,100\n   → Turn left
motor:100,-100\n   → Turn right
motor:0,0\n        → Stop
servo:4,90\n       → Pan center
servo:5,120\n      → Tilt up
```

### Responses Received (ESP32 → Phone)

```
pong      # Heartbeat response
OK        # Command acknowledged
```

## Troubleshooting

### Can't Find ESP32-Robot

**Problem:** Device list is empty

**Solutions:**
- Ensure ESP32 is powered on
- Pair device in Android Bluetooth settings first
- Check ESP32 device name matches "ESP32-Robot"
- Tap refresh button in device list

### Connection Fails

**Problem:** "Failed to connect" message

**Solutions:**
- Unpair and re-pair in Android settings
- Restart ESP32
- Make sure no other app is connected
- Check ESP32 serial monitor for errors
- Ensure correct firmware (`esp_main_bluetooth_only.ino`)

### Robot Doesn't Move

**Problem:** Connection shows but robot doesn't respond

**Solutions:**
- Check ESP32 serial monitor for received commands
- Verify motor driver connections (BTS7960)
- Test motors with serial commands first
- Check power supply to motors
- Increase sensitivity slider
- Ensure heartbeat timeout not triggering (check ESP32)

### App Crashes on Launch

**Problem:** App closes immediately after opening

**Solutions:**
- Grant Bluetooth permissions in Android settings
- Grant Location permissions (required for BT scanning)
- Check `flutter run` console for error messages
- Ensure Flutter SDK is up to date
- Try uninstalling and reinstalling app

### Sliders Don't Work

**Problem:** Motor/servo sliders have no effect

**Solutions:**
- Check connection indicator (should be green)
- Reconnect to ESP32
- Check ESP32 is receiving commands (serial monitor)
- Verify ESP32 firmware matches communication protocol

## Project Structure

```
robot_controller_app/
├── lib/
│   ├── main.dart                          # App entry point
│   ├── screens/
│   │   ├── home_screen.dart               # Welcome screen
│   │   ├── device_list_screen.dart        # Bluetooth device selector
│   │   └── controller_screen.dart         # Main control interface
│   ├── services/
│   │   └── bluetooth_service.dart         # Bluetooth communication
│   └── widgets/
│       ├── motor_joystick.dart            # Motor control slider
│       └── servo_control.dart             # Servo angle slider
├── pubspec.yaml                           # Dependencies
└── android/
    └── app/src/main/AndroidManifest.xml  # Permissions (configure this!)
```

## Dependencies

- **flutter_bluetooth_serial** (^0.4.0): Bluetooth Classic communication
- **permission_handler** (^11.0.1): Runtime permission requests

## Technical Details

### Heartbeat System

The app automatically sends `ping\n` every 500ms to keep the connection alive. ESP32 firmware should:
- Respond with "pong"
- Reset timeout timer on each command
- Stop motors if no command received for 1000ms

### Motor Control Logic

```dart
leftSpeed = leftSlider * sensitivity * 255
rightSpeed = rightSlider * sensitivity * 255
```

- Slider values: -1.0 to +1.0
- Sensitivity: 0.2 to 1.0 (20% to 100%)
- Final output: -255 to +255 (PWM values)

### Connection Flow

1. Home Screen → Request permissions
2. Device List Screen → Select ESP32-Robot
3. Bluetooth Service → Connect via SPP
4. Controller Screen → Start heartbeat timer
5. User interaction → Send motor/servo commands
6. Disconnect → Stop heartbeat, close connection

## ESP32 Firmware Requirements

Your ESP32 must be running firmware that:
- Uses Bluetooth Classic (not BLE)
- Listens on SPP (Serial Port Profile)
- Device name: "ESP32-Robot"
- Accepts commands: `motor:`, `servo:`, `ping`
- Sends responses: "pong", "OK"
- Has 1000ms heartbeat timeout

See `esp_main_bluetooth_only.ino` for compatible firmware.

## Development

### Adding New Features

To add more controls:

1. **New Command Type:**
   - Add method to `bluetooth_service.dart`
   - Update ESP32 firmware to handle command
   - Add UI control in `controller_screen.dart`

2. **New Widget:**
   - Create widget file in `lib/widgets/`
   - Import in `controller_screen.dart`
   - Add to UI layout

### Debugging

Enable verbose logging:
```dart
// In bluetooth_service.dart
print('DEBUG: Sending command: $command');
```

View logs:
```bash
flutter logs
```

## License

This project is part of the ESP32-Robot system.

## Support

For issues related to:
- **App:** Check this README and Flutter logs
- **Connection:** Check Android Bluetooth settings
- **Robot hardware:** Check ESP32 serial monitor and wiring
- **Firmware:** See `esp_main_bluetooth_only.ino` documentation

---

**Version:** 1.0.0  
**Flutter SDK:** >=3.0.0 <4.0.0  
**Target Platform:** Android 4.4+ (API 19+)  
**Bluetooth:** Classic SPP (Serial Port Profile)
