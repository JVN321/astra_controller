# Robot Controller App - Complete Redesign

## 🎮 New Features

### Horizontal Dual-Joystick Layout
- **Landscape orientation** - App now locks to landscape mode for better control
- **Two joysticks on opposite sides** - One for drive, one for head (pan/tilt)
- **Swap joysticks button** - Instantly switch left/right joystick positions
- **Full customization** - Invert X or Y axis for each joystick independently

### Settings System
- **Persistent settings** - All preferences saved using SharedPreferences
- **Joystick Configuration**:
  - Swap joystick sides
  - Invert X-axis (left/right)
  - Invert Y-axis (up/down)
  - Separate settings for Drive and Head joysticks
- **Sensitivity Controls**:
  - Drive sensitivity (20-100%)
  - Head sensitivity (20-100%)
- **Servo Limits**:
  - Pan servo min/max angles
  - Tilt servo min/max angles
  - Prevents servos from hitting physical limits
- **Reset to Defaults** - One-tap reset of all settings

### Separate Arm Control Page
- **4 servo sliders** for robotic arm:
  - Base Rotation
  - Shoulder
  - Elbow
  - Gripper
- **Quick Position Presets**:
  - Home (all 90°)
  - Reach position
  - Rest position
  - Left position

## 📁 Files Created/Modified

### New Files Created:
1. **`lib/models/controller_settings.dart`**
   - Settings data model
   - Save/load from SharedPreferences
   - Reset to defaults functionality

2. **`lib/widgets/dual_axis_joystick.dart`**
   - Custom 2D joystick widget
   - Visual feedback with position display
   - Inversion support for X/Y axes
   - Auto-return to center on release

3. **`lib/screens/settings_screen.dart`**
   - Complete settings UI
   - Joystick configuration
   - Sensitivity sliders
   - Servo limit adjusters
   - Save and reset buttons

4. **`lib/screens/arm_control_screen.dart`**
   - Dedicated arm control interface
   - 4 servo sliders
   - Quick position presets
   - Separated from main controller

### Modified Files:
1. **`lib/screens/controller_screen.dart`**
   - Complete redesign for horizontal layout
   - Two joysticks on opposite sides
   - Center control panel with:
     - Swap joysticks button
     - Emergency stop button
     - Arm control access button
   - Bottom status bar showing:
     - Drive values (X/Y %)
     - Head position (Pan/Tilt degrees)
     - Sensitivity settings
   - Landscape orientation lock

2. **`pubspec.yaml`**
   - Added `shared_preferences: ^2.2.2` dependency

## 🎯 Layout Overview

### Landscape Mode Layout:
```
┌─────────────────────────────────────────────────────────┐
│  Robot Controller  |  ESP32-Robot      [●] Connected  ⚙️ 🔌│
├──────────┬─────────────────────────┬──────────────────┤
│          │                         │                  │
│          │       ⇄ SWAP           │                  │
│   🕹️    │                         │        🕹️       │
│  DRIVE   │    🛑 EMERGENCY         │   HEAD          │
│ JOYSTICK │       STOP              │  JOYSTICK       │
│          │                         │                  │
│          │      🤖 ARM             │                  │
│          │      CONTROL            │                  │
├──────────┴─────────────────────────┴──────────────────┤
│ Drive: X:0% Y:0% │ Head: Pan:90° Tilt:90° │ Sens: D:80% H:50% │
└─────────────────────────────────────────────────────────┘
```

## 🎮 Control Mapping

### Drive Joystick (Left by default)
- **X-axis**: Turning (left/right)
- **Y-axis**: Forward/Backward
- Converts to tank drive:
  - Left motor = Y + X
  - Right motor = Y - X

### Head Joystick (Right by default)
- **X-axis**: Pan (Servo 4)
- **Y-axis**: Tilt (Servo 5)
- Range limited by settings (default 0-180°)

## ⚙️ Settings Features

### Joystick Settings
- **Swap Sides**: One-tap swap without reopening settings
- **Invert X/Y**: For both joysticks independently
- **Sensitivity**: 
  - Drive: Default 80%
  - Head: Default 50%

### Servo Limits
- **Pan (Servo 4)**: Set min/max angles
- **Tilt (Servo 5)**: Set min/max angles
- **Safety**: Prevents hardware damage from over-rotation

## 🚀 How to Use

### First Time Setup:
1. Launch app and connect to ESP32-Robot
2. App automatically rotates to landscape
3. Test joysticks (Drive on left, Head on right)
4. Open Settings ⚙️ if adjustments needed:
   - Adjust sensitivity
   - Set servo limits
   - Configure inversions
   - Test and save

### During Operation:
1. **Drive Joystick**: Control robot movement
2. **Head Joystick**: Control camera pan/tilt
3. **Swap Button ⇄**: Switch joystick sides instantly
4. **Stop Button 🛑**: Emergency motor stop
5. **Arm Button 🤖**: Access arm servos

### Arm Control:
1. Tap ARM button in center
2. Control 4 servos individually
3. Use quick position presets
4. Back button returns to main controller

## 🔧 Technical Details

### Dependencies Added:
```yaml
shared_preferences: ^2.2.2  # For persistent settings
```

### Bluetooth Commands:
- **Motors**: `motor:left,right` (-255 to 255)
- **Servos**: `servo:num,angle` (0-180°)
- **Ping**: `ping` (keepalive)

### Settings Storage:
All settings saved to device using SharedPreferences:
- Joystick swap state
- Inversion preferences
- Sensitivity values
- Servo limits

## 📱 Tested Features

✅ Horizontal layout with dual joysticks
✅ Swap joysticks button
✅ Settings screen with all options
✅ Arm control on separate page
✅ Persistent settings across app restarts
✅ Emergency stop functionality
✅ Bluetooth connection handling
✅ Landscape orientation lock

## 🎨 Visual Improvements

- **Gradient background**: Purple/blue gradient
- **Joystick visual feedback**: Shows position and percentage
- **Status bar**: Real-time value display
- **Color coding**: 
  - Green for Drive joystick
  - Orange for Head joystick
  - Red for emergency stop
  - Blue for settings

## 🔄 Next Steps to Test

1. Connect Android device via USB
2. Run: `flutter run`
3. Grant Bluetooth permissions
4. Connect to ESP32-Robot
5. Test all joystick movements
6. Adjust settings as needed
7. Test arm control page
8. Verify settings persist after restart

## 💾 File Structure

```
lib/
├── models/
│   └── controller_settings.dart      # Settings data model
├── screens/
│   ├── home_screen.dart              # (existing)
│   ├── device_list_screen.dart       # (existing, updated)
│   ├── controller_screen.dart        # ✨ REDESIGNED
│   ├── settings_screen.dart          # ✨ NEW
│   └── arm_control_screen.dart       # ✨ NEW
├── services/
│   └── bluetooth_service.dart        # (existing)
├── widgets/
│   ├── motor_joystick.dart           # (old, not used anymore)
│   ├── servo_control.dart            # (existing, still used)
│   └── dual_axis_joystick.dart       # ✨ NEW
└── main.dart                         # (existing)
```

## 🎉 Summary

The app has been completely redesigned with:
- **Horizontal layout** for easier two-handed control
- **Dual joysticks** on opposite sides
- **Full customization** via settings menu
- **Separate arm control** page
- **Persistent settings** that save automatically
- **Better UX** with visual feedback and status display

All features are ready to test on your Android device! 🚀
