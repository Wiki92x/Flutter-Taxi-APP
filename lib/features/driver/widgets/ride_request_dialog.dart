import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../utils/color_extensions.dart';
import '../../../utils/app_logger_fixed.dart';
import '../../../theme/app_theme_fixed.dart';

class RideRequestDialogFixed extends StatefulWidget {
  final Map<String, dynamic> rideData;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  const RideRequestDialogFixed({
    super.key,
    required this.rideData,
    required this.onAccept,
    required this.onReject,
  });

  @override
  State<RideRequestDialogFixed> createState() => _RideRequestDialogFixedState();
}

class _RideRequestDialogFixedState extends State<RideRequestDialogFixed>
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
    
    // Log dialog display
    AppLogger.info(
      'Showing ride request dialog: ${widget.rideData['id']}',
      tag: 'RideRequestDialog'
    );
    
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
    
    // Audio alert
    // You can add audio alert here
    
    // Countdown timer
    _timeoutTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _countdown--;
          
          if (_countdown <= 0) {
            _isTimedOut = true;
            timer.cancel();
            _autoReject();
          }
        });
      }
    });
    
    // Add listeners to animation controllers
    _countdownController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _autoReject();
      }
    });
  }

  void _autoReject() {
    if (mounted && !_isTimedOut) {
      setState(() {
        _isTimedOut = true;
      });
      
      AppLogger.info(
        'Auto-rejecting ride request due to timeout: ${widget.rideData['id']}',
        tag: 'RideRequestDialog'
      );
      
      widget.onReject();
    }
  }

  @override
  void dispose() {
    _timeoutTimer?.cancel();
    _pulseController.dispose();
    _countdownController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Extract ride data with fallbacks
    final pickupLocation = widget.rideData['pickupLocation'] ?? 'Unknown location';
    final dropoffLocation = widget.rideData['dropoffLocation'] ?? 'Unknown destination';
    final rideDistance = widget.rideData['distance']?.toString() ?? 'Unknown';
    final estimatedTime = widget.rideData['duration']?.toString() ?? 'Unknown';
    final fareEstimate = widget.rideData['fare']?.toString() ?? '---';
    
    // Log rich data
    AppLogger.debug(
      'Ride request data: pickup=$pickupLocation, dropoff=$dropoffLocation, '
      'distance=$rideDistance, time=$estimatedTime, fare=$fareEstimate',
      tag: 'RideRequestDialog'
    );

    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _isTimedOut ? 1.0 : _pulseAnimation.value,
          child: Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 8,
            backgroundColor: Colors.white,
            child: child,
          ),
        );
      },
      child: Container(
        width: MediaQuery.of(context).size.width * 0.85,
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Request header
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.notifications_active,
                  color: _isTimedOut ? Colors.grey : AppThemeFixed.colors.primary,
                  size: 24,
                ),
                const SizedBox(width: 10),
                Text(
                  _isTimedOut ? 'Request Expired' : 'New Ride Request',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: _isTimedOut ? Colors.grey : AppThemeFixed.colors.primary,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Countdown timer
            if (!_isTimedOut) ...[
              Stack(
                alignment: Alignment.center,
                children: [
                  AnimatedBuilder(
                    animation: _countdownAnimation,
                    builder: (context, child) {
                      return SizedBox(
                        width: 50,
                        height: 50,
                        child: CircularProgressIndicator(
                          value: _countdownAnimation.value,
                          strokeWidth: 4,
                          backgroundColor: Colors.grey[300],
                          valueColor: AlwaysStoppedAnimation<Color>(
                            _countdown > 10
                                ? AppThemeFixed.colors.primary
                                : _countdown > 5
                                    ? Colors.orange
                                    : Colors.red,
                          ),
                        ),
                      );
                    },
                  ),
                  Text(
                    '$_countdown',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
            
            // Ride details
            _buildDetailRow('Pickup', pickupLocation, Icons.my_location),
            const SizedBox(height: 10),
            _buildDetailRow('Dropoff', dropoffLocation, Icons.location_on),
            const SizedBox(height: 10),
            
            // Ride metrics
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildMetricItem('Distance', '$rideDistance km', Icons.straighten),
                _buildMetricItem('Duration', '$estimatedTime min', Icons.access_time),
                _buildMetricItem('Fare', '\$$fareEstimate', Icons.attach_money),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // Action buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isTimedOut ? null : widget.onReject,
                    icon: const Icon(Icons.close),
                    label: const Text('Decline'),
                    style: ElevatedButton.styleFrom(
                      foregroundColor: Colors.white,
                      backgroundColor: Colors.grey,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isTimedOut ? null : widget.onAccept,
                    icon: const Icon(Icons.check),
                    label: const Text('Accept'),
                    style: ElevatedButton.styleFrom(
                      foregroundColor: Colors.white,
                      backgroundColor: AppThemeFixed.colors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String title, String value, IconData icon) {
    return Row(
      children: [
        Icon(
          icon,
          color: AppThemeFixed.colors.secondary,
          size: 20,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMetricItem(String title, String value, IconData icon) {
    return Column(
      children: [
        Icon(
          icon,
          color: AppThemeFixed.colors.secondary,
          size: 20,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }
}
