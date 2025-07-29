// lib/features/driver/screens/trip_history_screen.dart

import 'package:flutter/material.dart';
import 'package:ahmed_taxi_clean/widgets/custom_app_bar.dart';
import '../services/ride_state_service.dart';
import 'package:ahmed_taxi_clean/services/api_service.dart';
import '../../../utils/color_extensions.dart';

class TripHistoryScreen extends StatefulWidget {
  const TripHistoryScreen({super.key});

  @override
  State<TripHistoryScreen> createState() => _TripHistoryScreenState();
}

class _TripHistoryScreenState extends State<TripHistoryScreen> {
  final RideStateService _rideState = RideStateService();
  final ApiService _apiService = ApiService();

  List<Map<String, dynamic>> _tripHistory = [];
  String _selectedFilter = 'Today';
  final List<String> _filters = ['Today', 'Yesterday', 'This Week', 'This Month'];

  @override
  void initState() {
    super.initState();
    _fetchTripHistory();
  }

  Future<void> _fetchTripHistory() async {
    try {
      final trips = await _apiService.fetchTripHistory();
      setState(() {
        _tripHistory = trips;
      });
    } catch (e) {
      // Handle error (e.g., show a snackbar or log the error)
      print('Error fetching trip history: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: const CustomAppBar(title: 'Trip History'),
      body: Column(
        children: [
          // Stats Summary
          _buildStatsHeader(),
          
          // Filter Tabs
          _buildFilterTabs(),
          
          // Trip List
          Expanded(
            child: _buildTripList(),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsHeader() {
    // Use current date (July 22, 2025) for filtering today's trips
    final todayTrips = _tripHistory.where((trip) => trip['date'] == '2025-07-22').length;
    final todayEarnings = _tripHistory
        .where((trip) => trip['date'] == '2025-07-22')
        .fold<double>(0.0, (sum, trip) => sum + trip['fare']);

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.grey.shade900, Colors.black87],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlphaValue(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildStatItem(
              'Today\'s Trips',
              '$todayTrips',
              Icons.drive_eta,
              Colors.blue,
            ),
          ),
          Container(
            width: 1,
            height: 40,
            color: Colors.white12,
          ),
          Expanded(
            child: _buildStatItem(
              'Today\'s Earnings',
              '\$${todayEarnings.toStringAsFixed(2)}',
              Icons.attach_money,
              Colors.green,
            ),
          ),
          Container(
            width: 1,
            height: 40,
            color: Colors.white12,
          ),
          Expanded(
            child: _buildStatItem(
              'Avg Rating',
              '4.8',
              Icons.star,
              Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.white70,
            ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildFilterTabs() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: _filters.map((filter) {
          final isSelected = filter == _selectedFilter;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedFilter = filter;
                });
              },
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 2),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected 
                      ? Colors.white.withAlphaValue(0.15)
                      : Colors.white.withAlphaValue(0.05),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isSelected ? Colors.white.withAlphaValue(0.4) : Colors.white12,
                  ),
                ),
                child: Text(
                  filter,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: isSelected ? Colors.white : Colors.white60,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTripList() {
    final filteredTrips = _getFilteredTrips();
    
    if (filteredTrips.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.history,
              size: 64,
              color: Colors.white24,
            ),
            const SizedBox(height: 16),
            const Text(
              'No trips found',
              style: TextStyle(
                fontSize: 18,
                color: Colors.white60,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Complete some rides to see your history',
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withAlphaValue(0.7),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: filteredTrips.length,
      itemBuilder: (context, index) {
        final trip = filteredTrips[index];
        return _buildTripCard(trip);
      },
    );
  }

  Widget _buildTripCard(Map<String, dynamic> trip) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withAlphaValue(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlphaValue(0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with time and fare
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${trip['date']} • ${trip['time']}',
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.white60,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.green.withAlphaValue(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '\$${trip['fare'].toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          // Pickup and dropoff
          _buildLocationRow(
            Icons.my_location,
            trip['pickup'],
            Colors.green,
          ),
          const SizedBox(height: 8),
          _buildLocationRow(
            Icons.location_on,
            trip['dropoff'],
            Colors.red,
          ),
          const SizedBox(height: 12),
          
          // Trip details
          Row(
            children: [
              _buildDetailChip(
                Icons.route,
                trip['distance'],
                Colors.blue,
              ),
              const SizedBox(width: 8),
              _buildDetailChip(
                Icons.access_time,
                trip['duration'],
                Colors.purple,
              ),
              const SizedBox(width: 8),
              _buildDetailChip(
                Icons.person,
                trip['riderName'],
                Colors.orange,
              ),
              const Spacer(),
              _buildRatingChip(trip['rating']),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLocationRow(IconData icon, String location, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(width: 8),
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

  Widget _buildDetailChip(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlphaValue(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 12),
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

  Widget _buildRatingChip(double rating) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.yellow.withAlphaValue(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star, color: Colors.yellow, size: 12),
          const SizedBox(width: 4),
          Text(
            rating.toString(),
            style: const TextStyle(
              fontSize: 12,
              color: Colors.yellow,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _getFilteredTrips() {
    switch (_selectedFilter) {
      case 'Today':
        return _tripHistory.where((trip) => trip['date'] == '2025-07-22').toList(); // Current date
      case 'Yesterday':
        return _tripHistory.where((trip) => trip['date'] == '2025-07-21').toList(); // Yesterday
      case 'This Week':
        return _tripHistory; // For now, return all trips for "This Week"
      case 'This Month':
        return _tripHistory; // For now, return all trips for "This Month"
      default:
        return _tripHistory;
    }
  }
}
