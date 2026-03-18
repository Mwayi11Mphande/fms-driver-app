// analytics_page.dart
import 'package:flutter/material.dart';

class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage({super.key});

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage> {
  String _selectedPeriod = 'weekly'; // weekly, monthly, yearly
  
  // Sample analytics data
  Map<String, dynamic> weeklyStats = {
    'totalDistance': 450,
    'totalHours': 38,
    'totalJobs': 24,
    'fuelUsed': 120,
    'earnings': 1850,
    'fuelCost': 240,
  };

  List<Map<String, dynamic>> dailyPerformance = [
    {'day': 'Mon', 'jobs': 5, 'distance': 85, 'earnings': 350},
    {'day': 'Tue', 'jobs': 4, 'distance': 70, 'earnings': 300},
    {'day': 'Wed', 'jobs': 6, 'distance': 95, 'earnings': 420},
    {'day': 'Thu', 'jobs': 3, 'distance': 60, 'earnings': 250},
    {'day': 'Fri', 'jobs': 5, 'distance': 80, 'earnings': 360},
    {'day': 'Sat', 'jobs': 1, 'distance': 40, 'earnings': 170},
    {'day': 'Sun', 'jobs': 0, 'distance': 0, 'earnings': 0},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics'),
        centerTitle: true,
        backgroundColor: Colors.green[700],
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: () {
              // Export analytics
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Period Selector
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildPeriodButton('Daily', 'daily'),
                    _buildPeriodButton('Weekly', 'weekly'),
                    _buildPeriodButton('Monthly', 'monthly'),
                    _buildPeriodButton('Yearly', 'yearly'),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Summary Cards
            Row(
              children: [
                Expanded(child: _buildStatCard('Total Jobs', '${weeklyStats['totalJobs']}', Icons.assignment)),
                const SizedBox(width: 10),
                Expanded(child: _buildStatCard('Distance', '${weeklyStats['totalDistance']} km', Icons.directions)),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: _buildStatCard('Hours', '${weeklyStats['totalHours']} hrs', Icons.timer)),
                const SizedBox(width: 10),
                Expanded(child: _buildStatCard('Fuel Used', '${weeklyStats['fuelUsed']} L', Icons.local_gas_station)),
              ],
            ),

            const SizedBox(height: 20),

            // Earnings Card
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Earnings',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green[50],
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '\$${weeklyStats['earnings']}',
                            style: const TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildEarningBreakdown(),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Performance Chart
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Performance This Week',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 200,
                      child: _buildPerformanceChart(),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Efficiency Metrics
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Efficiency Metrics',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildEfficiencyRow('Fuel Efficiency', '7.5 km/L', Icons.local_gas_station),
                    _buildEfficiencyRow('Time per Job', '1.6 hrs', Icons.timer),
                    _buildEfficiencyRow('Distance per Job', '18.8 km', Icons.directions),
                    _buildEfficiencyRow('Earnings per Hour', '\$48.68', Icons.attach_money),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Goals
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Weekly Goals',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildGoalProgress('Jobs Completed', 24, 30),
                    _buildGoalProgress('Earnings Target', 1850, 2000),
                    _buildGoalProgress('Fuel Efficiency', 7.5, 8.0),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPeriodButton(String label, String value) {
    return ElevatedButton(
      onPressed: () {
        setState(() {
          _selectedPeriod = value;
        });
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: _selectedPeriod == value
            ? Colors.green[700]
            : Colors.grey[200],
        foregroundColor: _selectedPeriod == value
            ? Colors.white
            : Colors.black,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
      child: Text(label),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: Colors.green[700], size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEarningBreakdown() {
    return Column(
      children: [
        _buildBreakdownItem('Base Earnings', '\$1,500'),
        _buildBreakdownItem('Overtime', '\$200'),
        _buildBreakdownItem('Bonuses', '\$150'),
        const Divider(),
        _buildBreakdownItem('Total', '\$1,850', isTotal: true),
      ],
    );
  }

  Widget _buildBreakdownItem(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: isTotal ? Colors.green[700] : Colors.black,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isTotal ? 18 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: isTotal ? Colors.green[700] : Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceChart() {
    double maxEarnings = dailyPerformance
        .map((e) => e['earnings'] as int)
        .reduce((a, b) => a > b ? a : b)
        .toDouble();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: dailyPerformance.map((dayData) {
        double height = (dayData['earnings'] / maxEarnings) * 150;
        return Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              '\$${dayData['earnings']}',
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              width: 30,
              height: height,
              decoration: BoxDecoration(
                color: Colors.green[700],
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              dayData['day'],
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildEfficiencyRow(String metric, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: Colors.green[700], size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              metric,
              style: const TextStyle(fontSize: 14),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.green[50],
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              value,
              style: TextStyle(
                color: Colors.green[700],
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoalProgress(String goal, double current, double target) {
    double progress = current / target;
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                goal,
                style: const TextStyle(fontSize: 14),
              ),
              Text(
                '${(progress * 100).toStringAsFixed(1)}%',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.grey[200],
            color: progress >= 1 ? Colors.green : Colors.orange,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                current.toString(),
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
              Text(
                target.toString(),
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}