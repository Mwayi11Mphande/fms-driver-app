// lib/screens/homepage.dart
import 'package:flutter/material.dart';
// Remove the unused provider import
import '../services/driver_service.dart';
import '../models/driver_model.dart';
import '../models/vehicle_model.dart';
import '../models/trip_model.dart';
import '../widgets/live_location_widget.dart';

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  int _selectedIndex = 0;
  final DriverService _driverService = DriverService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          'Eagle Driver App',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.green[700],
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications, color: Colors.white),
            onPressed: () {
              Navigator.pushNamed(context, '/notifications');
            },
          ),
          StreamBuilder<Driver?>(
            stream: _driverService.getCurrentDriver(),
            builder: (context, snapshot) {
              if (snapshot.hasData && snapshot.data != null) {
                final driver = snapshot.data!;
                return GestureDetector(
                  onTap: () {
                    Navigator.pushNamed(context, '/profile');
                  },
                  child: CircleAvatar(
                    backgroundColor: Colors.white,
                    backgroundImage: driver.photoUrl != null
                        ? NetworkImage(driver.photoUrl!)
                        : null,
                    child: driver.photoUrl == null
                        ? Text(
                            driver.name.isNotEmpty ? driver.name[0].toUpperCase() : 'D',
                            style: TextStyle(color: Colors.green[700], fontWeight: FontWeight.bold),
                          )
                        : null,
                  ),
                );
              }
              return const CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.person, color: Colors.green),
              );
            },
          ),
          const SizedBox(width: 8), // Add some spacing
        ],
      ),
      body: StreamBuilder<Driver?>(
        stream: _driverService.getCurrentDriver(),
        builder: (context, driverSnapshot) {
          if (driverSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (driverSnapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error: ${driverSnapshot.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => setState(() {}),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final driver = driverSnapshot.data;
          if (driver == null) {
            return const Center(
              child: Text('No driver data found. Please contact support.'),
            );
          }

          return _buildHomeContent(driver);
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
          switch (index) {
            case 0:
              // Already on home
              break;
            case 1:
              Navigator.pushNamed(context, '/schedule');
              break;
            case 2:
              Navigator.pushNamed(context, '/vehicles');
              break;
            case 3:
              Navigator.pushNamed(context, '/analytics');
              break;
            case 4:
              Navigator.pushNamed(context, '/profile');
              break;
          }
        },
        selectedItemColor: Colors.green[700],
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
              icon: Icon(Icons.calendar_today), label: 'Schedule'),
          BottomNavigationBarItem(
              icon: Icon(Icons.directions_car), label: 'Vehicles'),
          BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart), label: 'Analytics'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
      floatingActionButton: Builder(
        builder: (context) {
          return StreamBuilder<Driver?>(
            stream: _driverService.getCurrentDriver(),
            builder: (context, driverSnapshot) {
              final driver = driverSnapshot.data;
              
              return StreamBuilder<Trip?>(
                stream: driver != null
                    ? _driverService.getCurrentTrip(driver.uid, driver.companyId)
                    : null,
                builder: (context, tripSnapshot) {
                  final hasActiveTrip = tripSnapshot.hasData && tripSnapshot.data != null;
                  
                  return FloatingActionButton(
                    onPressed: hasActiveTrip
                        ? () {
                            Navigator.pushNamed(
                              context,
                              '/navigation',
                              arguments: tripSnapshot.data,
                            );
                          }
                        : null,
                    backgroundColor: hasActiveTrip ? Colors.green[700] : Colors.grey,
                    child: Icon(
                      hasActiveTrip ? Icons.navigation : Icons.directions_car_filled,
                      color: Colors.white,
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildHomeContent(Driver driver) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome Card with Real Data
          _buildWelcomeCard(driver),

          const SizedBox(height: 20),

          // Quick Stats Row with Real Data
          FutureBuilder<Map<String, dynamic>>(
            future: _driverService.getTodayStats(driver.uid, driver.companyId),
            builder: (context, statsSnapshot) {
              final rides = statsSnapshot.data?['rides'] ?? '0';
              final earnings = statsSnapshot.data?['earnings'] ?? '\$0';
              
              return Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.schedule,
                      title: 'Today\'s Rides',
                      value: rides,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.attach_money,
                      title: 'Earnings',
                      value: earnings,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: StreamBuilder<Vehicle?>(
                      stream: _driverService.getAssignedVehicle(driver.assignedVehicleId),
                      builder: (context, vehicleSnapshot) {
                        final fuelLevel = vehicleSnapshot.data?.fuelLevel ?? 75;
                        return _buildStatCard(
                          icon: Icons.battery_alert,
                          title: 'Fuel Level',
                          value: '${fuelLevel.round()}%',
                          color: fuelLevel < 20 ? Colors.red : Colors.orange,
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 20),

          // Live Location & Navigation Section
          StreamBuilder<Trip?>(
            stream: _driverService.getCurrentTrip(driver.uid, driver.companyId),
            builder: (context, tripSnapshot) {
              final currentTrip = tripSnapshot.data;
              return LiveLocationWidget(
                driver: driver,
                currentTrip: currentTrip,
                onStartNavigation: () {
                  if (currentTrip != null) {
                    Navigator.pushNamed(
                      context,
                      '/navigation',
                      arguments: currentTrip,
                    );
                  }
                },
              );
            },
          ),

          const SizedBox(height: 20),

          // Schedule Section with Real Data
          StreamBuilder<List<Trip>>(
            stream: _driverService.getUpcomingTrips(driver.uid, driver.companyId),
            builder: (context, scheduleSnapshot) {
              if (scheduleSnapshot.hasError) {
                return _buildSection(
                  title: 'Today\'s Schedule',
                  icon: Icons.calendar_today,
                  actionText: 'View All',
                  onAction: () => Navigator.pushNamed(context, '/schedule'),
                  child: const Center(
                    child: Text('Error loading schedule'),
                  ),
                );
              }

              final schedules = scheduleSnapshot.data ?? [];
              
              return _buildSection(
                title: 'Today\'s Schedule',
                icon: Icons.calendar_today,
                actionText: 'View All',
                onAction: () => Navigator.pushNamed(context, '/schedule'),
                child: schedules.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Center(
                          child: Text('No upcoming trips today'),
                        ),
                      )
                    : Column(
                        children: schedules
                            .map((trip) => _buildScheduleItem(trip))
                            .toList(),
                      ),
              );
            },
          ),

          const SizedBox(height: 20),

          // Maintenance Section with Real Data
          if (driver.assignedVehicleId != null)
            StreamBuilder<List<Map<String, dynamic>>>(
              stream: _driverService.getMaintenanceTasks(driver.assignedVehicleId!),
              builder: (context, maintenanceSnapshot) {
                if (maintenanceSnapshot.hasError) {
                  return const SizedBox.shrink();
                }

                final tasks = maintenanceSnapshot.data ?? [];
                
                return _buildSection(
                  title: 'Maintenance Alerts',
                  icon: Icons.build,
                  actionText: 'Details',
                  onAction: () => Navigator.pushNamed(context, '/maintenance'),
                  child: tasks.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Center(
                            child: Text('No maintenance alerts'),
                          ),
                        )
                      : Column(
                          children: tasks
                              .map((task) => _buildMaintenanceItem(task))
                              .toList(),
                        ),
                );
              },
            ),

          const SizedBox(height: 20),

          // Quick Actions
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
                    'Quick Actions',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildActionButton(
                        icon: Icons.assignment,
                        label: 'Start Shift',
                        onTap: () => _driverService.updateDriverStatus(
                          driver.uid,
                          'on_duty',
                        ),
                      ),
                      _buildActionButton(
                        icon: Icons.report,
                        label: 'Report Issue',
                        onTap: () => Navigator.pushNamed(context, '/report'),
                      ),
                      _buildActionButton(
                        icon: Icons.chat,
                        label: 'Support',
                        onTap: () => Navigator.pushNamed(context, '/support'),
                      ),
                      _buildActionButton(
                        icon: Icons.settings,
                        label: 'Settings',
                        onTap: () => Navigator.pushNamed(context, '/settings'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeCard(Driver driver) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.green[700]!, Colors.green[800]!],
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: Colors.white,
              radius: 30,
              child: Text(
                driver.name.isNotEmpty ? driver.name[0].toUpperCase() : 'D',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.green[700],
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Welcome Back,',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    driver.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  StreamBuilder<Vehicle?>(
                    stream: _driverService.getAssignedVehicle(driver.assignedVehicleId),
                    builder: (context, snapshot) {
                      String vehicleText = 'No vehicle assigned';
                      if (snapshot.hasData && snapshot.data != null) {
                        final vehicle = snapshot.data!;
                        vehicleText = 'Assigned: ${vehicle.model} - ${vehicle.plateNumber}';
                      }
                      return Row(
                        children: [
                          const Icon(
                            Icons.directions_car,
                            color: Colors.white,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              vehicleText,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontSize: 14,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required String actionText,
    required VoidCallback onAction,
    required Widget child,
  }) {
    return Card(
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
                Row(
                  children: [
                    Icon(icon, color: Colors.green[700]),
                    const SizedBox(width: 8),
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                TextButton(
                  onPressed: onAction,
                  child: Text(actionText),
                ),
              ],
            ),
            const SizedBox(height: 10),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildScheduleItem(Trip trip) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.green[100],
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              trip.startTime != null
                  ? '${trip.startTime!.hour.toString().padLeft(2, '0')}:${trip.startTime!.minute.toString().padLeft(2, '0')}'
                  : 'TBD',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  trip.pickupLocation.length > 30
                      ? '${trip.pickupLocation.substring(0, 30)}...'
                      : trip.pickupLocation,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  'To: ${trip.dropoffLocation}',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: trip.status == 'assigned' 
                  ? Colors.blue.withValues(alpha: 0.1)
                  : Colors.green.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              trip.status == 'assigned' ? 'Ready' : 'Started',
              style: TextStyle(
                color: trip.status == 'assigned' ? Colors.blue : Colors.green,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMaintenanceItem(Map<String, dynamic> task) {
    Color getDueColor(String due) {
      if (due == 'Overdue') return Colors.red;
      if (due == 'Today' || due == 'Tomorrow') return Colors.orange;
      if (due.contains('day')) {
        try {
          int days = int.parse(due.split(' ')[0]);
          if (days <= 3) return Colors.red;
          if (days <= 7) return Colors.orange;
        } catch (e) {
          return Colors.blue;
        }
      }
      return Colors.blue;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: getDueColor(task['due']).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              Icons.build,
              color: getDueColor(task['due']),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task['vehicle'],
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(task['task']),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: getDueColor(task['due']).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              'Due: ${task['due']}',
              style: TextStyle(
                color: getDueColor(task['due']),
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.green[50],
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.green[700]),
          ),
          const SizedBox(height: 5),
          Text(
            label,
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }
} 