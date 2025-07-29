import 'package:flutter/material.dart';
import "../../../utils/color_extensions.dart";
import 'package:ahmed_taxi_clean/widgets/custom_app_bar.dart';
import '../widgets/driver_drawer.dart';
import 'package:ahmed_taxi_clean/services/api_service.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EarningsDashboardScreen extends StatefulWidget {
  const EarningsDashboardScreen({super.key});

  @override
  State<EarningsDashboardScreen> createState() => _EarningsDashboardScreenState();
}

class _EarningsDashboardScreenState extends State<EarningsDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedPeriod = 'today';
  Map<String, dynamic>? _earningsData;
  bool _isLoading = true;

  final List<String> _periodOptions = ['today', 'this_week', 'this_month'];
  final Map<String, String> _periodLabels = {
    'today': 'Today',
    'this_week': 'This Week',
    'this_month': 'This Month',
  };

  final NumberFormat _iqdFormat = NumberFormat.currency(locale: 'ar_IQ', symbol: 'IQD ', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _periodOptions.length, vsync: this);
    _fetchEarnings();
  }

  Future<void> _fetchEarnings() async {
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final driverId = prefs.getString('userId') ?? 'driver-123';
      final apiService = ApiService();
      final response = await apiService.fetchDriverStats();

      setState(() {
        _earningsData = {
          'totalEarnings': response['totalEarnings'] ?? 0,
          'netEarnings': response['netEarnings'] ?? 0,
          'totalRides': response['totalRides'] ?? 0,
          'totalHours': response['totalHours'] ?? 1,
          'rating': response['rating'] ?? 5,
          'baseFare': response['baseFare'] ?? 0,
          'tips': response['tips'] ?? 0,
          'bonus': response['bonus'] ?? 0,
          'commission': response['commission'] ?? 0,
          'acceptanceRate': response['acceptanceRate'] ?? 0,
          'cancellationRate': response['cancellationRate'] ?? 0,
          'avgTripDistance': response['avgTripDistance'] ?? 0,
          'avgTripDuration': response['avgTripDuration'] ?? 0,
        };
      });
    } catch (e) {
      print('❌ Error fetching earnings: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _handleLogout(BuildContext context) {
    Navigator.of(context).pushReplacementNamed('/login');
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101010),
      appBar: const CustomAppBar(title: 'Earnings Dashboard'),
      drawer: DriverDrawer(onLogout: () => _handleLogout(context)),
      body: Column(
        children: [
          _buildPeriodSelector(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _earningsData == null
                    ? const Center(child: Text('Failed to load data', style: TextStyle(color: Colors.white70)))
                    : SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            _buildEarningsSummary(),
                            const SizedBox(height: 20),
                            _buildQuickStatsGrid(),
                            const SizedBox(height: 20),
                            _buildEarningsBreakdown(),
                            const SizedBox(height: 20),
                            _buildPerformanceMetrics(),
                          ],
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodSelector() {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withAlphaValue(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        children: _periodOptions.map((period) {
          final isSelected = _selectedPeriod == period;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() => _selectedPeriod = period);
                _fetchEarnings();
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white.withAlphaValue(0.15) : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _periodLabels[period]!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.white70,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEarningsSummary() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.white.withAlphaValue(0.1), Colors.grey.withAlphaValue(0.05)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withAlphaValue(0.2)),
        boxShadow: [
          BoxShadow(color: Colors.black.withAlphaValue(0.3), blurRadius: 20, offset: const Offset(0, 8)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Total Earnings', style: TextStyle(fontSize: 18, color: Colors.white)),
          const SizedBox(height: 12),
          Text(
            _iqdFormat.format(_earningsData!['totalEarnings']),
            style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 8),
          Text(
            'Net: ${_iqdFormat.format(_earningsData!['netEarnings'])}',
            style: TextStyle(fontSize: 16, color: Colors.green.shade300, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStatsGrid() {
    final data = _earningsData!;
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _buildStatCard('Total Rides', '${data['totalRides']}', Icons.local_taxi, Colors.blue),
        _buildStatCard('Hours Online', '${data['totalHours']}h', Icons.access_time, Colors.purple),
        _buildStatCard('Average Rating', '${data['rating']}⭐', Icons.star, Colors.amber),
        _buildStatCard(
          'Earnings/Hour',
          _iqdFormat.format(data['totalEarnings'] / (data['totalHours'] > 0 ? data['totalHours'] : 1)),
          Icons.monetization_on,
          Colors.green,
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withAlphaValue(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
        boxShadow: [BoxShadow(color: color.withAlphaValue(0.1), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 4),
          Text(title, style: const TextStyle(fontSize: 12, color: Colors.white70), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildEarningsBreakdown() {
    final data = _earningsData!;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withAlphaValue(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Earnings Breakdown', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 16),
          _buildBreakdownItem('Base Fare', data['baseFare'], Colors.blue),
          _buildBreakdownItem('Tips', data['tips'], Colors.green),
          _buildBreakdownItem('Bonus', data['bonus'], Colors.purple),
          _buildBreakdownItem('Commission', -data['commission'], Colors.red),
          const Divider(color: Colors.white24, height: 24),
          _buildBreakdownItem('Net Earnings', data['netEarnings'], Colors.white, isTotal: true),
        ],
      ),
    );
  }

  Widget _buildBreakdownItem(String label, dynamic rawAmount, Color color, {bool isTotal = false}) {
    final amount = (rawAmount is num) ? rawAmount : 0;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: isTotal ? 16 : 14, fontWeight: isTotal ? FontWeight.bold : FontWeight.normal, color: isTotal ? Colors.white : Colors.white70)),
          Text('${amount < 0 ? '-' : ''}${_iqdFormat.format(amount.abs())}', style: TextStyle(fontSize: isTotal ? 16 : 14, fontWeight: isTotal ? FontWeight.bold : FontWeight.w600, color: color)),
        ],
      ),
    );
  }

  Widget _buildPerformanceMetrics() {
    final data = _earningsData!;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withAlphaValue(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Performance Metrics', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 16),
          _buildMetricRow('Acceptance Rate', '${data['acceptanceRate']}%', Colors.green),
          _buildMetricRow('Cancellation Rate', '${data['cancellationRate']}%', Colors.red),
          _buildMetricRow('Average Trip Distance', '${data['avgTripDistance']} km', Colors.blue),
          _buildMetricRow('Average Trip Duration', '${data['avgTripDuration']} min', Colors.purple),
        ],
      ),
    );
  }

  Widget _buildMetricRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 14, color: Colors.white70)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: color.withAlphaValue(0.2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color.withAlphaValue(0.5)),
            ),
            child: Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: color)),
          ),
        ],
      ),
    );
  }
}