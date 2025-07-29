import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../main_driver.dart';
import '../screens/live_ride_tracking_screen.dart';
import '../../../utils/color_extensions.dart';

class RideRequestDialog extends StatefulWidget {
  final Map<String, dynamic> rideData;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  const RideRequestDialog({
    super.key,
    required this.rideData,
    required this.onAccept,
    required this.onReject,
  });

  @override
  State<RideRequestDialog> createState() => _RideRequestDialogState();
}

class _RideRequestDialogState extends State<RideRequestDialog>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _countdownController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _countdownAnimation;
  
  Timer? _timeoutTimer;
  int _countdown = 30; // 30 seconds timeout
  bool _isTimedOut = false;

  @override
  void initState() {
    super.initState();
    
    // Setup animations
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _countdownController = AnimationController(
      duration: const Duration(seconds: 30),
      vsync: this,
    );
    
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _countdownAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _countdownController, curve: Curves.linear),
    );
    
    // Start animations
    _pulseController.repeat(reverse: true);
    _countdownController.forward();
    
    // Vibration alert
    HapticFeedback.heavyImpact();
    
    // Setup countdown timer
    _timeoutTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _countdown--;
        });
        
        if (_countdown <= 0) {
          _handleTimeout();
        } else if (_countdown <= 5) {
          // More frequent vibration in last 5 seconds
          HapticFeedback.lightImpact();
        }
      }
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _countdownController.dispose();
    _timeoutTimer?.cancel();
    super.dispose();
  }

  void _handleTimeout() {
    if (!_isTimedOut && mounted) {
      setState(() {
        _isTimedOut = true;
      });
      _timeoutTimer?.cancel();
      
      // Auto-reject after timeout
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          widget.onReject();
        }
      });
    }
  }

  void _handleAccept() {
    _timeoutTimer?.cancel();
    HapticFeedback.selectionClick();
    widget.onAccept();
  }

  void _handleReject() {
    _timeoutTimer?.cancel();
    HapticFeedback.selectionClick();
    widget.onReject();
  }

  double _calculateDistance() {
    // Simulated distance calculation - in real app, use lat/lng
    return 2.3; // km
  }

  String _estimateFare() {
    // Simulated fare calculation
    return '15.50'; // USD
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _isTimedOut ? 0.95 : _pulseAnimation.value,
          child: Dialog(
            backgroundColor: Colors.transparent,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: _isTimedOut 
                    ? [Colors.red.shade900, Colors.red.shade700]
                    : [Colors.black87, Colors.grey.shade900],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: _isTimedOut ? Colors.red : Colors.white24,
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: (_isTimedOut ? Colors.red : Colors.black).withAlphaValue(0.5),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header with countdown
                    _buildHeader(),
                    const SizedBox(height: 20),
                    
                    // Enhanced rider info
                    _buildRiderInfo(),
                    const SizedBox(height: 20),
                    
                    // Ride details
                    _buildRideDetails(),
                    const SizedBox(height: 20),
                    
                    // Trip info
                    _buildTripInfo(),
                    const SizedBox(height: 24),
                    
                    // Action buttons
                    if (!_isTimedOut) _buildActionButtons(),
                    if (_isTimedOut) _buildTimeoutMessage(),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withAlphaValue(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.local_taxi,
                color: Colors.white70,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              'New Ride Request',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
        AnimatedBuilder(
          animation: _countdownAnimation,
          builder: (context, child) {
            return Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 40,
                  height: 40,
                  child: CircularProgressIndicator(
                    value: _countdownAnimation.value,
                    strokeWidth: 3,
                    backgroundColor: Colors.white24,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      _countdown <= 5 ? Colors.red : Colors.white70,
                    ),
                  ),
                ),
                Text(
                  '$_countdown',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: _countdown <= 5 ? Colors.red : Colors.white,
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildRiderInfo() {
    // Mock rider data - in real app, this would come from the ride request
    final riderData = {
      'name': widget.rideData['riderName'] ?? 'John D.',
      'rating': 4.8,
      'tripCount': 127,
      'isVerified': true,
      'preferences': ['Non-smoking', 'AC preferred'],
      'paymentMethod': 'Credit Card',
    };

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withAlphaValue(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        children: [
          // Rider Avatar
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue.shade600, Colors.blue.shade400],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(25),
              border: Border.all(color: Colors.white24),
            ),
            child: const Icon(
              Icons.person,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          // Rider Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      riderData['name'] as String,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    if (riderData['isVerified'] as bool) ...[
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.verified,
                        color: Colors.blue,
                        size: 16,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.star, color: Colors.amber, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      '${riderData['rating']} • ${riderData['tripCount']} trips',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.white60,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  riderData['paymentMethod'] as String,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.green,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          // Quick Actions
          Column(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.green.withAlphaValue(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.phone,
                  color: Colors.green,
                  size: 16,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.blue.withAlphaValue(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.message,
                  color: Colors.blue,
                  size: 16,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRideDetails() {
    return Column(
      children: [
        _buildLocationItem(
          Icons.my_location,
          'Pickup',
          widget.rideData['pickupLocation'] ?? 'Unknown',
          Colors.green,
        ),
        const SizedBox(height: 12),
        _buildLocationItem(
          Icons.location_on,
          'Drop-off',
          widget.rideData['dropoffLocation'] ?? 'Unknown',
          Colors.red,
        ),
      ],
    );
  }

  Widget _buildLocationItem(IconData icon, String label, String location, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withAlphaValue(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white60,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  location,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTripInfo() {
    return Row(
      children: [
        Expanded(
          child: _buildInfoCard(
            Icons.route,
            'Distance',
            '${_calculateDistance()} km',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildInfoCard(
            Icons.attach_money,
            'Est. Fare',
            '\$${_estimateFare()}',
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withAlphaValue(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white70, size: 20),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.white60,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: _handleReject,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'DECLINE',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: ElevatedButton(
            onPressed: _handleAccept,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green.shade600,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'ACCEPT RIDE',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTimeoutMessage() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.withAlphaValue(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.timer_off, color: Colors.red, size: 20),
          SizedBox(width: 8),
          Text(
            'Request Timed Out',
            style: TextStyle(
              color: Colors.red,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}