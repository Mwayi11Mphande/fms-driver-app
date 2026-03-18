// vehicles_page.dart
import 'package:flutter/material.dart';

class VehiclesPage extends StatefulWidget {
  const VehiclesPage({super.key});

  @override
  State<VehiclesPage> createState() => _VehiclesPageState();
}

class _VehiclesPageState extends State<VehiclesPage> {
  int _selectedVehicleIndex = 0;
  
  List<Map<String, dynamic>> vehicles = [
    {
      'id': 'TRK-1234',
      'name': 'Main Delivery Truck',
      'type': 'Heavy Duty Truck',
      'status': 'active',
      'fuelLevel': 78,
      'odometer': 45230,
      'lastService': '2023-10-01',
      'nextService': '2023-11-01',
      'issues': ['Tire pressure low', 'Oil change due'],
      'image': 'assets/truck.png',
    },
    {
      'id': 'VAN-5678',
      'name': 'Support Van',
      'type': 'Cargo Van',
      'status': 'maintenance',
      'fuelLevel': 45,
      'odometer': 12340,
      'lastService': '2023-09-15',
      'nextService': '2023-10-15',
      'issues': ['Brakes inspection', 'AC not working'],
      'image': 'assets/van.png',
    },
    {
      'id': 'SUV-9012',
      'name': 'Supervisor Vehicle',
      'type': 'SUV',
      'status': 'available',
      'fuelLevel': 90,
      'odometer': 25670,
      'lastService': '2023-10-10',
      'nextService': '2023-11-10',
      'issues': [],
      'image': 'assets/suv.png',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final selectedVehicle = vehicles[_selectedVehicleIndex];
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vehicles'),
        centerTitle: true,
        backgroundColor: Colors.green[700],
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              // Add new vehicle
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Vehicle Selection
          SizedBox(
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: vehicles.length,
              itemBuilder: (context, index) {
                final vehicle = vehicles[index];
                return _buildVehicleTab(vehicle, index);
              },
            ),
          ),

          // Vehicle Details
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Vehicle Status
                  _buildStatusCard(selectedVehicle),
                  
                  const SizedBox(height: 20),
                  
                  // Vehicle Info
                  _buildInfoCard(selectedVehicle),
                  
                  const SizedBox(height: 20),
                  
                  // Fuel and Maintenance
                  Row(
                    children: [
                      Expanded(
                        child: _buildFuelCard(selectedVehicle),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildMaintenanceCard(selectedVehicle),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Issues/Notifications
                  if (selectedVehicle['issues'].isNotEmpty)
                    _buildIssuesCard(selectedVehicle),
                  
                  const SizedBox(height: 20),
                  
                  // Quick Actions
                  _buildActionsCard(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleTab(Map<String, dynamic> vehicle, int index) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedVehicleIndex = index;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(12),
        width: 120,
        decoration: BoxDecoration(
          color: _selectedVehicleIndex == index
              ? Colors.green[700]
              : Colors.grey[200],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _selectedVehicleIndex == index
                ? Colors.green[700]!
                : Colors.transparent,
            width: 2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _getVehicleIcon(vehicle['type']),
              color: _selectedVehicleIndex == index
                  ? Colors.white
                  : Colors.green[700],
              size: 24,
            ),
            const SizedBox(height: 8),
            Text(
              vehicle['id'],
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: _selectedVehicleIndex == index
                    ? Colors.white
                    : Colors.black,
              ),
            ),
            Text(
              vehicle['type'],
              style: TextStyle(
                fontSize: 10,
                color: _selectedVehicleIndex == index
                    ? Colors.white
                    : Colors.grey[600],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  IconData _getVehicleIcon(String type) {
    if (type.contains('Truck')) return Icons.local_shipping;
    if (type.contains('Van')) return Icons.directions_bus;
    if (type.contains('SUV')) return Icons.directions_car;
    return Icons.directions_car;
  }

  Widget _buildStatusCard(Map<String, dynamic> vehicle) {
    Color getStatusColor(String status) {
      switch (status) {
        case 'active':
          return Colors.green;
        case 'maintenance':
          return Colors.orange;
        case 'available':
          return Colors.blue;
        case 'inactive':
          return Colors.red;
        default:
          return Colors.grey;
      }
    }

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.green[50],
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(
                  _getVehicleIcon(vehicle['type']),
                  size: 40,
                  color: Colors.green[700],
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    vehicle['name'],
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    vehicle['id'],
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: getStatusColor(vehicle['status']).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      vehicle['status'].toUpperCase(),
                      style: TextStyle(
                        color: getStatusColor(vehicle['status']),
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(Map<String, dynamic> vehicle) {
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
            const Text(
              'Vehicle Information',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoRow('Vehicle Type', vehicle['type']),
            _buildInfoRow('Odometer', '${vehicle['odometer']} km'),
            _buildInfoRow('Last Service', vehicle['lastService']),
            _buildInfoRow('Next Service', vehicle['nextService']),
            _buildInfoRow('Insurance', 'Valid until 2024-06-30'),
            _buildInfoRow('Registration', 'Expires 2024-12-31'),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 14,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFuelCard(Map<String, dynamic> vehicle) {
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
            const Row(
              children: [
                Icon(Icons.local_gas_station, size: 20),
                SizedBox(width: 8),
                Text(
                  'Fuel Level',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: vehicle['fuelLevel'] / 100,
              backgroundColor: Colors.grey[200],
              color: _getFuelColor(vehicle['fuelLevel']),
              minHeight: 10,
              borderRadius: BorderRadius.circular(5),
            ),
            const SizedBox(height: 8),
            Text(
              '${vehicle['fuelLevel']}%',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _getFuelStatus(vehicle['fuelLevel']),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: _getFuelColor(vehicle['fuelLevel']),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getFuelColor(int level) {
    if (level > 50) return Colors.green;
    if (level > 25) return Colors.orange;
    return Colors.red;
  }

  String _getFuelStatus(int level) {
    if (level > 70) return 'Good';
    if (level > 40) return 'Low';
    return 'Very Low - Refuel Needed';
  }

  Widget _buildMaintenanceCard(Map<String, dynamic> vehicle) {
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
            const Row(
              children: [
                Icon(Icons.build, size: 20),
                SizedBox(width: 8),
                Text(
                  'Maintenance',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildMaintenanceItem('Oil Change', 'Due in 2 days'),
            _buildMaintenanceItem('Tire Rotation', 'Due in 1 week'),
            _buildMaintenanceItem('Brake Check', 'Due in 2 weeks'),
            _buildMaintenanceItem('General Service', 'Due in 1 month'),
          ],
        ),
      ),
    );
  }

  Widget _buildMaintenanceItem(String task, String status) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              task,
              style: const TextStyle(fontSize: 14),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.orange[50],
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              status,
              style: TextStyle(
                color: Colors.orange[700],
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIssuesCard(Map<String, dynamic> vehicle) {
    return Card(
      elevation: 3,
      color: Colors.red[50],
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.red[200]!, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.warning, color: Colors.red[700]),
                const SizedBox(width: 8),
                const Text(
                  'Issues & Notifications',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...vehicle['issues'].map<Widget>((issue) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Icon(Icons.circle, size: 8, color: Colors.red[700]),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        issue,
                        style: TextStyle(color: Colors.red[700]),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  // Report issue
                },
                icon: const Icon(Icons.add),
                label: const Text('Report New Issue'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red[700],
                  side: BorderSide(color: Colors.red[700]!),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionsCard() {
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
            const Text(
              'Quick Actions',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _buildActionButton(
                  Icons.local_gas_station,
                  'Refuel',
                  () {
                    _showRefuelDialog();
                  },
                ),
                _buildActionButton(
                  Icons.build,
                  'Service',
                  () {
                    _showServiceDialog();
                  },
                ),
                _buildActionButton(
                  Icons.assignment,
                  'Checklist',
                  () {
                    // Open checklist
                  },
                ),
                _buildActionButton(
                  Icons.photo_camera,
                  'Inspect',
                  () {
                    // Open inspection
                  },
                ),
                _buildActionButton(
                  Icons.report,
                  'Report',
                  () {
                    // Report issue
                  },
                ),
                _buildActionButton(
                  Icons.history,
                  'History',
                  () {
                    // Show history
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 100,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.green[50],
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.green[100]!),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.green[700], size: 24),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                color: Colors.green[700],
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showRefuelDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Record Fuel Fill-up'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'Amount (Liters)',
                prefixIcon: Icon(Icons.local_gas_station),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'Cost',
                prefixIcon: Icon(Icons.attach_money),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'Odometer Reading',
                prefixIcon: Icon(Icons.speed),
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Fuel record saved'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showServiceDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Schedule Service'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField(
              decoration: const InputDecoration(
                labelText: 'Service Type',
              ),
              items: [
                'Oil Change',
                'Tire Rotation',
                'Brake Service',
                'General Maintenance',
                'Annual Inspection',
              ].map((String value) {
                return DropdownMenuItem(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
              onChanged: (value) {},
            ),
            const SizedBox(height: 12),
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'Notes',
                alignLabelWithHint: true,
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Service scheduled'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Schedule'),
          ),
        ],
      ),
    );
  }
}