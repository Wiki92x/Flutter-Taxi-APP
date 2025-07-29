import 'package:flutter/material.dart';
import '../../../utils/app_logger_fixed.dart';

class RideRequestDialogFixed extends StatelessWidget {
  final Map<String, dynamic> rideData;
  final VoidCallback onAccept;
  final VoidCallback onDecline;
  
  const RideRequestDialogFixed({
    super.key, 
    required this.rideData, 
    required this.onAccept, 
    required this.onDecline,
  });

  @override
  Widget build(BuildContext context) {
    AppLogger.enter('RideRequestDialogFixed.build', tag: 'Driver');
    
    final pickupLocation = rideData['pickupLocation'] ?? 'Unknown pickup location';
    final dropoffLocation = rideData['dropoffLocation'] ?? 'Unknown dropoff location';
    final estimatedFare = rideData['estimatedFare'] ?? '10.00';
    final riderName = rideData['riderName'] ?? 'A rider';
    
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      backgroundColor: const Color(0xFF1E1E1E),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            const Row(
              children: [
                Icon(Icons.notifications_active, color: Colors.amber, size: 24),
                SizedBox(width: 12),
                Text(
                  'New Ride Request',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            
            // Ride details
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.black26,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Pickup location
                  const Row(
                    children: [
                      Icon(Icons.my_location, color: Colors.green, size: 18),
                      SizedBox(width: 8),
                      Text(
                        'Pickup',
                        style: TextStyle(
                          color: Colors.white70,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsets.only(left: 26),
                    child: Text(
                      '$pickupLocation',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Dropoff location
                  const Row(
                    children: [
                      Icon(Icons.location_on, color: Colors.red, size: 18),
                      SizedBox(width: 8),
                      Text(
                        'Dropoff',
                        style: TextStyle(
                          color: Colors.white70,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsets.only(left: 26),
                    child: Text(
                      '$dropoffLocation',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Fare estimate
                  Row(
                    children: [
                      const Icon(Icons.attach_money, color: Colors.amber, size: 18),
                      const SizedBox(width: 8),
                      const Text(
                        'Est. Fare:',
                        style: TextStyle(
                          color: Colors.white70,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '\$$estimatedFare',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Rider name
                  Row(
                    children: [
                      const Icon(Icons.person, color: Colors.blue, size: 18),
                      const SizedBox(width: 8),
                      const Text(
                        'Rider:',
                        style: TextStyle(
                          color: Colors.white70,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        riderName,
                        style: const TextStyle(
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Timer indicator
            const LinearProgressIndicator(
              backgroundColor: Colors.grey,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.amber),
              value: 0.8, // Fixed value
            ),
            const SizedBox(height: 4),
            Text(
              'Request will expire soon',
              style: TextStyle(
                fontSize: 12,
                color: Colors.amber.shade400,
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade700,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: () {
                      AppLogger.info('Driver declined ride request', tag: 'Driver');
                      onDecline();
                    },
                    child: const Text('DECLINE', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade600,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: () {
                      AppLogger.info('Driver accepted ride request', tag: 'Driver');
                      onAccept();
                    },
                    child: const Text('ACCEPT', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
