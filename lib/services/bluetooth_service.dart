import 'dart:async';
import 'dart:typed_data';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';

class BluetoothService {
  BluetoothConnection? _connection;
  StreamSubscription<Uint8List>? _subscription;
  final StreamController<String> _messageController = StreamController<String>.broadcast();
  bool _isConnected = false;
  Timer? _heartbeatTimer;

  bool get isConnected => _isConnected;
  Stream<String> get messageStream => _messageController.stream;

  // Get available devices
  Future<List<BluetoothDevice>> getDevices() async {
    return await FlutterBluetoothSerial.instance.getBondedDevices();
  }

  // Connect to device
  Future<bool> connect(String address) async {
    try {
      _connection = await BluetoothConnection.toAddress(address);
      _isConnected = true;

      // Listen for incoming messages
      _subscription = _connection!.input!.listen(
        (Uint8List data) {
          String message = String.fromCharCodes(data);
          _messageController.add(message);
        },
        onDone: () {
          disconnect();
        },
        onError: (error) {
          disconnect();
        },
      );

      // Start heartbeat
      _startHeartbeat();

      return true;
    } catch (e) {
      _isConnected = false;
      return false;
    }
  }

  // Disconnect
  void disconnect() {
    _heartbeatTimer?.cancel();
    _subscription?.cancel();
    _connection?.dispose();
    _connection = null;
    _isConnected = false;
  }

  // Send command
  void sendCommand(String command) {
    if (_isConnected && _connection != null) {
      _connection!.output.add(Uint8List.fromList('$command\n'.codeUnits));
    }
  }

  // Send motor command
  void sendMotor(int left, int right) {
    sendCommand('motor:$left,$right');
  }

  // Send servo command
  void sendServo(int servoNum, int angle) {
    sendCommand('servo:$servoNum,$angle');
  }

  // Heartbeat to keep connection alive
  void _startHeartbeat() {
    _heartbeatTimer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      if (_isConnected) {
        sendCommand('ping');
      } else {
        timer.cancel();
      }
    });
  }

  // Dispose
  void dispose() {
    disconnect();
    _messageController.close();
  }
}
