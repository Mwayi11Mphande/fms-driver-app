// schedule_page.dart
// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

class SchedulePage extends StatefulWidget {
  const SchedulePage({super.key});

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  int _selectedTab = 0; // 0: Today, 1: Upcoming, 2: Completed
  
  // Sample schedule data
  List<Map<String, dynamic>> todaySchedules = [
    {
      'id': '1',
      'time': '08:00 AM',
      'location': '123 Main St, Downtown',
      'customer': 'ABC Corporation',
      'type': 'Pickup',
      'status': 'upcoming',
      'duration': '2 hours',
      'notes': 'Large shipment - bring pallet jack',
    },
    {
      'id': '2',
      'time': '10:30 AM',
      'location': '456 Airport Road',
      'customer': 'Global Logistics',
      'type': 'Delivery',
      'status': 'in_progress',
      'duration': '1.5 hours',
      'notes': 'Fragile items - handle with care',
    },
    {
      'id': '3',
      'time': '02:00 PM',
      'location': '789 Industrial Park',
      'customer': 'Tech Supplies Inc.',
      'type': 'Pickup',
      'status': 'upcoming',
      'duration': '3 hours',
      'notes': 'Multiple stops within complex',
    },
  ];

  List<Map<String, dynamic>> upcomingSchedules = [
    {
      'date': 'Tomorrow',
      'schedules': [
        {
          'time': '09:00 AM',
          'location': 'Corporate Headquarters',
          'customer': 'Mega Corp',
          'type': 'Pickup',
        },
        {
          'time': '01:30 PM',
          'location': 'Shipping Port',
          'customer': 'Import Export Co.',
          'type': 'Delivery',
        },
      ],
    },
    {
      'date': 'Oct 15, 2023',
      'schedules': [
        {
          'time': '08:00 AM',
          'location': 'Manufacturing Plant',
          'customer': 'Auto Parts Inc.',
          'type': 'Pickup',
        },
      ],
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Schedule'),
        centerTitle: true,
        backgroundColor: Colors.green[700],
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {
              _showFilterDialog();
            },
          ),
          IconButton(
            icon: const Icon(Icons.calendar_month),
            onPressed: () {
              // Open calendar view
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Date and stats
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.green[50],
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Today',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'October 12, 2023',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green[700],
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        '3 Jobs Today',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatItem('Total Hours', '6.5 hrs'),
                    Container(
                      width: 1,
                      height: 30,
                      color: Colors.grey[300],
                    ),
                    _buildStatItem('Distance', '85 km'),
                    Container(
                      width: 1,
                      height: 30,
                      color: Colors.grey[300],
                    ),
                    _buildStatItem('Stops', '5'),
                  ],
                ),
              ],
            ),
          ),

          // Tabs
          Container(
            color: Colors.white,
            child: Row(
              children: [
                _buildTab('Today', 0),
                _buildTab('Upcoming', 1),
                _buildTab('Completed', 2),
              ],
            ),
          ),

          // Schedule List
          Expanded(
            child: _selectedTab == 0
                ? _buildTodaySchedule()
                : _selectedTab == 1
                    ? _buildUpcomingSchedule()
                    : _buildCompletedSchedule(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Start current job
          _startCurrentJob();
        },
        icon: const Icon(Icons.play_arrow),
        label: const Text('Start Next Job'),
        backgroundColor: Colors.green[700],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildTab(String label, int index) {
    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            _selectedTab = index;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: _selectedTab == index
                    ? Colors.green[700]!
                    : Colors.transparent,
                width: 3,
              ),
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: _selectedTab == index
                  ? FontWeight.bold
                  : FontWeight.normal,
              color: _selectedTab == index
                  ? Colors.green[700]
                  : Colors.grey[600],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTodaySchedule() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: todaySchedules.length,
      itemBuilder: (context, index) {
        final schedule = todaySchedules[index];
        return _buildScheduleCard(schedule, true);
      },
    );
  }

  Widget _buildUpcomingSchedule() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: upcomingSchedules.length,
      itemBuilder: (context, index) {
        final daySchedule = upcomingSchedules[index];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                daySchedule['date'],
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
            ),
            ...daySchedule['schedules'].map<Widget>((schedule) {
              return _buildScheduleCard(schedule, false);
            }).toList(),
          ],
        );
      },
    );
  }

  Widget _buildCompletedSchedule() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.history,
            size: 80,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 16),
          Text(
            'No completed jobs yet',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleCard(Map<String, dynamic> schedule, bool isToday) {
    Color getStatusColor(String status) {
      switch (status) {
        case 'in_progress':
          return Colors.orange;
        case 'completed':
          return Colors.green;
        case 'cancelled':
          return Colors.red;
        default:
          return Colors.blue;
      }
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () {
          _showScheduleDetails(schedule);
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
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
                      schedule['type'] ?? 'Job',
                      style: TextStyle(
                        color: Colors.green[700],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (isToday && schedule.containsKey('status'))
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: getStatusColor(schedule['status'])
                            .withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        schedule['status'].toString().replaceAll('_', ' '),
                        style: TextStyle(
                          color: getStatusColor(schedule['status']),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: Colors.green[100],
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        schedule['time'].toString().split(' ')[0],
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          schedule['customer'] ?? 'Customer',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.location_on,
                              size: 16,
                              color: Colors.grey[600],
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                schedule['location'] ?? 'Location',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 14,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        if (schedule.containsKey('duration'))
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.timer,
                                  size: 16,
                                  color: Colors.grey[600],
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  schedule['duration'],
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        // Navigate to location
                        _navigateToLocation(schedule['location']);
                      },
                      icon: const Icon(Icons.directions),
                      label: const Text('Navigate'),
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (isToday && schedule['status'] == 'upcoming')
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          _startJob(schedule);
                        },
                        icon: const Icon(Icons.play_arrow),
                        label: const Text('Start'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green[700],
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
      ),
    );
  }

  void _showScheduleDetails(Map<String, dynamic> schedule) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 60,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Job Details',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 20),
              _buildDetailRow(
                'Time',
                schedule['time'] ?? 'N/A',
                Icons.access_time,
              ),
              _buildDetailRow(
                'Location',
                schedule['location'] ?? 'N/A',
                Icons.location_on,
              ),
              _buildDetailRow(
                'Customer',
                schedule['customer'] ?? 'N/A',
                Icons.person,
              ),
              _buildDetailRow(
                'Type',
                schedule['type'] ?? 'N/A',
                Icons.category,
              ),
              if (schedule.containsKey('duration'))
                _buildDetailRow(
                  'Estimated Duration',
                  schedule['duration'],
                  Icons.timer,
                ),
              if (schedule.containsKey('notes'))
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    const Text(
                      'Notes:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(schedule['notes']),
                  ],
                ),
              const SizedBox(height: 30),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: const Text('Close'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        // Action button based on status
                        _startJob(schedule);
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green[700],
                      ),
                      child: const Text('Start Job'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: Colors.green[700]),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Filter Schedule'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildFilterOption('Pickup Only'),
              _buildFilterOption('Delivery Only'),
              _buildFilterOption('High Priority'),
              _buildFilterOption('Within 50km'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                // Apply filters
                Navigator.pop(context);
              },
              child: const Text('Apply'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFilterOption(String label) {
    return CheckboxListTile(
      title: Text(label),
      value: false,
      onChanged: (value) {},
      controlAffinity: ListTileControlAffinity.leading,
      contentPadding: EdgeInsets.zero,
    );
  }

  void _startCurrentJob() {
    // Logic to start current job
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Starting job...'),
        backgroundColor: Colors.green[700],
      ),
    );
  }

  void _startJob(Map<String, dynamic> schedule) {
    // Logic to start specific job
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Start Job'),
        content: Text('Start ${schedule['type']} job for ${schedule['customer']}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Job started for ${schedule['customer']}'),
                  backgroundColor: Colors.green[700],
                ),
              );
            },
            child: const Text('Start'),
          ),
        ],
      ),
    );
  }

  void _navigateToLocation(String location) {
    // Open navigation app
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Opening navigation to $location'),
      ),
    );
  }
}