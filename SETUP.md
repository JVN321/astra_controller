# Quick Setup Guide

## Step 1: Initialize Flutter Project

Since we've created the lib files manually, you need to initialize the Flutter project structure:

```bash
cd robot_controller_app
flutter create --org com.esp32robot --platforms android .
```

This will create the necessary Android project structure while preserving your existing lib files.

## Step 2: Update AndroidManifest.xml

After running `flutter create`, edit `android/app/src/main/AndroidManifest.xml`:

Add these permissions before the `<application>` tag:

```xml
<!-- Bluetooth permissions -->
<uses-permission android:name="android.permission.BLUETOOTH"/>
<uses-permission android:name="android.permission.BLUETOOTH_ADMIN"/>

<!-- Android 12+ (API 31+) permissions -->
<uses-permission android:name="android.permission.BLUETOOTH_CONNECT"/>
<uses-permission android:name="android.permission.BLUETOOTH_SCAN" android:maxSdkVersion="30"/>

<!-- Location permission (required for Bluetooth scanning on Android 10-11) -->
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
```

## Step 3: Install Dependencies

```bash
flutter pub get
```

## Step 4: Pair Your ESP32

Before running the app:

1. Turn on ESP32-Robot
2. Open Android Settings → Bluetooth
3. Tap "ESP32-Robot" to pair
4. Enter PIN: 1234 (if asked)

## Step 5: Run the App

Connect your Android device via USB and run:

```bash
flutter run
```

Or build an APK:

```bash
flutter build apk --release
```

The APK will be at: `build/app/outputs/flutter-apk/app-release.apk`

## File Structure Created

```
robot_controller_app/
├── lib/
│   ├── main.dart                      ✅ Created
│   ├── screens/
│   │   ├── home_screen.dart           ✅ Created
│   │   ├── device_list_screen.dart    ✅ Created
│   │   └── controller_screen.dart     ✅ Created
│   ├── services/
│   │   └── bluetooth_service.dart     ✅ Created
│   └── widgets/
│       ├── motor_joystick.dart        ✅ Created
│       └── servo_control.dart         ✅ Created
├── pubspec.yaml                       ✅ Created
├── README.md                          ✅ Created
└── android/                           ⚠️ Run flutter create first
```

## Troubleshooting

**Error: "No pubspec.yaml file found"**

- Solution: Make sure you're in the `robot_controller_app` directory

**Error: "Cannot find AndroidManifest.xml"**

- Solution: Run `flutter create --org com.esp32robot --platforms android .` first

**Error: "Permission denied"**

- Solution: Grant permissions in Android Settings → Apps → ESP32 Robot → Permissions

**Can't find ESP32-Robot**

- Solution: Pair it first in Android Bluetooth settings

## Next Steps

After successful setup:

1. Launch app → Tap "Connect to Robot"
2. Select "ESP32-Robot" from list
3. Control your robot with sliders
4. Adjust sensitivity as needed
5. Use emergency stop if needed

Enjoy your ESP32 Robot Controller! 🤖
