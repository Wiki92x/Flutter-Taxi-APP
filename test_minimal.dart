import 'lib/services/ride_socket_service_minimal.dart';

void main() {
  final service = RideSocketService();
  print('Minimal test successful: ${service.test()}');
}
