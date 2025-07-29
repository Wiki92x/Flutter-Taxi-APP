// lib/features/rider/screens/ride_rating_screen.dart
import 'dart:ui';
import "../../../utils/color_extensions.dart";
import 'package:flutter/material.dart';
import 'package:ahmed_taxi_clean/widgets/custom_app_bar.dart';

class RideRatingScreen extends StatefulWidget {
  final Map<String, dynamic> rideData;
  
  const RideRatingScreen({super.key, required this.rideData});

  @override
  State<RideRatingScreen> createState() => _RideRatingScreenState();
}

class _RideRatingScreenState extends State<RideRatingScreen> {
  int _rating = 0;
  final TextEditingController _commentController = TextEditingController();
  final List<String> _selectedIssues = [];
  bool _isSubmitting = false;

  final List<String> _ratingLabels = [
    '',
    'Terrible',
    'Bad',
    'Okay',
    'Good',
    'Excellent'
  ];

  final List<Map<String, dynamic>> _issueOptions = [
    {'label': 'Driver was late', 'icon': Icons.access_time},
    {'label': 'Unprofessional behavior', 'icon': Icons.person_off},
    {'label': 'Vehicle condition', 'icon': Icons.car_repair},
    {'label': 'Route issues', 'icon': Icons.route},
    {'label': 'Pricing concerns', 'icon': Icons.attach_money},
    {'label': 'Safety concerns', 'icon': Icons.security},
    {'label': 'Communication issues', 'icon': Icons.chat_bubble_outline},
    {'label': 'Other', 'icon': Icons.more_horiz},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: const CustomAppBar(title: 'Rate Your Ride'),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0E0E0E), Color(0xFF1C1C1C)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Ride Summary Card
              _buildRideSummaryCard(),
              
              const SizedBox(height: 24),
              
              // Driver Info Card
              _buildDriverInfoCard(),
              
              const SizedBox(height: 24),
              
              // Rating Section
              _buildRatingSection(),
              
              const SizedBox(height: 24),
              
              // Issues Section (shown only for ratings 1-3)
              if (_rating <= 3 && _rating > 0) ...[
                _buildIssuesSection(),
                const SizedBox(height: 24),
              ],
              
              // Comment Section
              _buildCommentSection(),
              
              const SizedBox(height: 24),
              
              // Tips Section (shown only for ratings 4-5)
              if (_rating >= 4) ...[
                _buildTipSection(),
                const SizedBox(height: 24),
              ],
              
              // Submit Button
              _buildSubmitButton(),
              
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRideSummaryCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withAlphaValue(0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withAlphaValue(0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Ride Summary',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              
              _buildLocationRow(
                Icons.my_location,
                'From',
                widget.rideData['pickup'] ?? 'Al-Mansour District, Baghdad',
                Colors.green,
              ),
              const SizedBox(height: 8),
              _buildLocationRow(
                Icons.location_on,
                'To',
                widget.rideData['dropoff'] ?? 'Zayouna District, Baghdad',
                Colors.red,
              ),
              
              const SizedBox(height: 16),
              
              Row(
                children: [
                  _buildInfoChip(
                    Icons.access_time,
                    widget.rideData['duration'] ?? '18 min',
                    Colors.blue,
                  ),
                  const SizedBox(width: 12),
                  _buildInfoChip(
                    Icons.route,
                    widget.rideData['distance'] ?? '12.5 km',
                    Colors.purple,
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.green.withAlphaValue(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      widget.rideData['fare'] ?? '8,500 IQD',
                      style: const TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDriverInfoCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withAlphaValue(0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withAlphaValue(0.2)),
          ),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.white.withAlphaValue(0.1),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.white.withAlphaValue(0.3)),
                ),
                child: const Icon(
                  Icons.person,
                  color: Colors.white,
                  size: 30,
                ),
              ),
              
              const SizedBox(width: 16),
              
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.rideData['driverName'] ?? 'Ahmed Al-Rashid',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.star,
                          color: Colors.yellow.shade600,
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${widget.rideData['driverRating'] ?? '4.8'}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text('•', style: TextStyle(color: Colors.white70)),
                        const SizedBox(width: 8),
                        Text(
                          widget.rideData['vehicleModel'] ?? 'Toyota Prius',
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.blue.withAlphaValue(0.2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  widget.rideData['plateNumber'] ?? 'AB1234',
                  style: const TextStyle(
                    color: Colors.blue,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRatingSection() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withAlphaValue(0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withAlphaValue(0.2)),
          ),
          child: Column(
            children: [
              const Text(
                'How was your ride?',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              
              const SizedBox(height: 8),
              
              if (_rating > 0)
                Text(
                  _ratingLabels[_rating],
                  style: TextStyle(
                    fontSize: 16,
                    color: _getRatingColor(_rating),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              
              const SizedBox(height: 20),
              
              // Star Rating
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _rating = index + 1;
                        _selectedIssues.clear(); // Clear issues when rating changes
                      });
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Icon(
                        index < _rating ? Icons.star : Icons.star_border,
                        size: 40,
                        color: index < _rating 
                            ? _getRatingColor(_rating)
                            : Colors.white.withAlphaValue(0.3),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIssuesSection() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withAlphaValue(0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withAlphaValue(0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'What went wrong?',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Select all that apply (optional)',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white.withAlphaValue(0.7),
                ),
              ),
              const SizedBox(height: 16),
              
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _issueOptions.map((issue) {
                  final isSelected = _selectedIssues.contains(issue['label']);
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        if (isSelected) {
                          _selectedIssues.remove(issue['label']);
                        } else {
                          _selectedIssues.add(issue['label']);
                        }
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected 
                            ? Colors.red.withAlphaValue(0.2)
                            : Colors.white.withAlphaValue(0.05),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected 
                              ? Colors.red.withAlphaValue(0.5)
                              : Colors.white.withAlphaValue(0.2),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            issue['icon'],
                            size: 16,
                            color: isSelected ? Colors.red : Colors.white70,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            issue['label'],
                            style: TextStyle(
                              fontSize: 14,
                              color: isSelected ? Colors.red : Colors.white70,
                              fontWeight: isSelected ? FontWeight.w500 : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCommentSection() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withAlphaValue(0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withAlphaValue(0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Additional Comments',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Share more details about your experience (optional)',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white.withAlphaValue(0.7),
                ),
              ),
              const SizedBox(height: 12),
              
              TextField(
                controller: _commentController,
                maxLines: 3,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Tell us about your ride...',
                  hintStyle: TextStyle(color: Colors.white.withAlphaValue(0.5)),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.white.withAlphaValue(0.3)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.white.withAlphaValue(0.3)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.blue),
                  ),
                  filled: true,
                  fillColor: Colors.white.withAlphaValue(0.05),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTipSection() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.green.withAlphaValue(0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.green.withAlphaValue(0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.monetization_on,
                    color: Colors.green.shade400,
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Add a Tip',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Show your appreciation for excellent service',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white.withAlphaValue(0.7),
                ),
              ),
              const SizedBox(height: 16),
              
              Row(
                children: [
                  _buildTipButton('1,000 IQD'),
                  const SizedBox(width: 8),
                  _buildTipButton('2,000 IQD'),
                  const SizedBox(width: 8),
                  _buildTipButton('5,000 IQD'),
                  const SizedBox(width: 8),
                  _buildTipButton('Custom'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTipButton(String amount) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withAlphaValue(0.05),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white.withAlphaValue(0.3)),
        ),
        child: Text(
          amount,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _rating > 0 && !_isSubmitting ? _submitRating : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: _rating > 0 ? Colors.blue.shade600 : Colors.grey.shade600,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
        ),
        child: _isSubmitting
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Text(
                'Submit Rating',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }

  Widget _buildLocationRow(IconData icon, String label, String location, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: TextStyle(
            fontSize: 14,
            color: Colors.white.withAlphaValue(0.7),
            fontWeight: FontWeight.w500,
          ),
        ),
        Expanded(
          child: Text(
            location,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.white,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoChip(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlphaValue(0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Color _getRatingColor(int rating) {
    switch (rating) {
      case 1:
        return Colors.red;
      case 2:
        return Colors.orange;
      case 3:
        return Colors.yellow.shade700;
      case 4:
        return Colors.lightGreen;
      case 5:
        return Colors.green;
      default:
        return Colors.white;
    }
  }

  void _submitRating() async {
    setState(() {
      _isSubmitting = true;
    });

    // Simulate API call
    await Future.delayed(const Duration(seconds: 2));

    final ratingData = {
      'rideId': widget.rideData['id'] ?? 'ride_${DateTime.now().millisecondsSinceEpoch}',
      'rating': _rating,
      'comment': _commentController.text.trim(),
      'issues': _selectedIssues,
      'timestamp': DateTime.now().toIso8601String(),
    };

    // TODO: Send to backend
    print('Rating submitted: $ratingData');

    if (mounted) {
      setState(() {
        _isSubmitting = false;
      });

      // Show success dialog
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: Colors.grey.shade900,
          title: const Text('Thank You!', style: TextStyle(color: Colors.white)),
          content: const Text(
            'Your rating has been submitted successfully.',
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog
                Navigator.of(context).pop(); // Close rating screen
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
              child: const Text('Done'),
            ),
          ],
        ),
      );
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }
}
