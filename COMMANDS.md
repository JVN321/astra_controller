# ESP32 Robot - Command Reference

## Quick Command Guide

### Motor Commands

| Command | Description | Example |
|---------|-------------|---------|
| `motor:<left>,<right>\n` | Control both motors | `motor:150,150\n` |

**Speed Range:** -255 to +255
- Positive = Forward
- Negative = Reverse
- Zero = Stop

**Common Patterns:**
```
motor:255,255      → Full speed forward
motor:-255,-255    → Full speed backward
motor:0,0          → Stop
motor:150,150      → Medium forward
motor:100,-100     → Turn right in place
motor:-100,100     → Turn left in place
motor:200,100      → Forward + right turn
motor:100,200      → Forward + left turn
```

### Servo Commands

| Command | Description | Example |
|---------|-------------|---------|
| `servo:<num>,<angle>\n` | Position a servo | `servo:4,90\n` |

**Servo Numbers:** 0-5
**Angle Range:** 0-180 degrees

**Servo Map:**
```
Servo 0: General purpose
Servo 1: General purpose
Servo 2: General purpose
Servo 3: General purpose
Servo 4: Pan (left/right)
Servo 5: Tilt (up/down)
```

**Common Positions:**
```
servo:4,0        → Pan far left
servo:4,90       → Pan center
servo:4,180      → Pan far right

servo:5,0        → Tilt down
servo:5,90       → Tilt center
servo:5,180      → Tilt up
```

### System Commands

| Command | Description | Response |
|---------|-------------|----------|
| `ping\n` | Heartbeat / Keep-alive | `pong` |

**Note:** The app automatically sends `ping` every 500ms.

## Command Format

All commands must:
- Be lowercase
- End with newline (`\n`)
- Follow the exact format shown

## Examples in Use

### Tank Drive Control
```
// Forward
motor:200,200

// Backward
motor:-200,-200

// Turn right (both motors forward, right slower)
motor:200,100

// Turn left (both motors forward, left slower)
motor:100,200

// Spin right (left forward, right backward)
motor:150,-150

// Spin left (left backward, right forward)
motor:-150,150

// Stop
motor:0,0
```

### Camera Control
```
// Center camera
servo:4,90
servo:5,90

// Look left
servo:4,30
servo:5,90

// Look right
servo:4,150
servo:5,90

// Look up
servo:4,90
servo:5,120

// Look down
servo:4,90
servo:5,60
```

## How the App Uses Commands

### Motor Slider Logic
```
Left Slider Value:  -1.0 to +1.0
Right Slider Value: -1.0 to +1.0
Sensitivity:        0.2 to 1.0

Left Speed  = (Left Slider × Sensitivity × 255)
Right Speed = (Right Slider × Sensitivity × 255)

Send: motor:<left>,<right>\n
```

### Servo Slider Logic
```
Servo Slider: 0 to 180 degrees

Send: servo:<number>,<angle>\n
```

### Auto-Heartbeat
```
Every 500ms:
Send: ping\n
Expect: pong
```

If no response for 1000ms, ESP32 should stop motors.

## Testing Commands Manually

You can test commands via Serial Monitor:

```
1. Open Arduino IDE Serial Monitor
2. Set baud rate: 115200
3. Set line ending: Newline
4. Type commands:
   motor:100,100
   servo:4,90
   ping
```

## ESP32 Response Protocol

**Expected Responses:**
- `pong` - Response to ping
- `OK` - Command acknowledged (optional)
- Any error messages you've programmed

## Debugging

To see commands in real-time:

**On ESP32 (add to firmware):**
```cpp
Serial.print("Received: ");
Serial.println(receivedCommand);
```

**In Flutter App (add to bluetooth_service.dart):**
```dart
print('Sending: $command');
```

## Safety Features

1. **Heartbeat Timeout:** ESP32 stops motors if no command for 1000ms
2. **Auto-Center Sliders:** Motor sliders return to 0 when released
3. **Emergency Stop:** Sends `motor:0,0` instantly
4. **Disconnect Safety:** App sends stop command on disconnect

---

**Remember:** Always test in a safe environment with emergency stop ready!
