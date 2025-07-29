import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';

class RideService {
  final String _wsUrl = 'wss://ahmed-taxi-app-backend-nest-js.onrender.com/ws'; // ✅ Live Render backend
  late WebSocketChannel _channel;

  Function(Map<String, dynamic>)? onMessage;

  void connect(String riderId) {
    _channel = WebSocketChannel.connect(Uri.parse(_wsUrl));

    _channel.stream.listen((event) {
      final data = jsonDecode(event);
      if (onMessage != null) onMessage!(data);
    });

    _channel.sink.add(jsonEncode({
      'type': 'riderOnline',
      'payload': {'riderId': riderId}
    }));
  }

  void sendRideRequest(Map<String, dynamic> payload) {
    _channel.sink.add(jsonEncode({
      'type': 'requestRide',
      'payload': payload,
    }));
  }

  void dispose() {
    _channel.sink.close();
  }
}