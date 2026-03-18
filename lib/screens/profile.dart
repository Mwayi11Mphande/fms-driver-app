// profile_page.dart
import 'package:flutter/material.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Map<String, dynamic> driverProfile = {
    'name': 'John Doe',
    'employeeId': 'DRV-2023-001',
    'phone': '+1 (555) 123-4567',
    'email': 'john.doe@eaglefleet.com',
    'licenseNumber': 'DL-12345678',
    'licenseExpiry': '2025-12-31',
    'certifications': ['Hazardous Materials', 'Defensive Driving', 'First Aid'],
    'vehicleAssigned': 'TRK-1234',
    'totalHours': 1250,
    'rating': 4.8,
    'joinedDate': '2022-03-15',
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        centerTitle: true,
        backgroundColor: Colors.green[700],
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              // Edit profile
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile Header
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.green[700]!,
                          width: 3,
                        ),
                      ),
                      child: CircleAvatar(
                        backgroundColor: Colors.green[100],
                        child: Text(
                          driverProfile['name'].split(' ').map((n) => n[0]).join(),
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            driverProfile['name'],
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            driverProfile['employeeId'],
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(
                                Icons.star,
                                color: Colors.amber[700],
                                size: 20,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                driverProfile['rating'].toString(),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Icon(
                                Icons.timer,
                                color: Colors.green[700],
                                size: 20,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${driverProfile['totalHours']} hrs',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Contact Information
            _buildSection(
              title: 'Contact Information',
              icon: Icons.contact_mail,
              children: [
                _buildInfoItem('Phone', driverProfile['phone'], Icons.phone),
                _buildInfoItem('Email', driverProfile['email'], Icons.email),
                _buildInfoItem('Joined Date', driverProfile['joinedDate'], Icons.calendar_today),
              ],
            ),

            const SizedBox(height: 20),

            // Driver License
            _buildSection(
              title: 'Driver License',
              icon: Icons.card_membership,
              children: [
                _buildInfoItem('License Number', driverProfile['licenseNumber'], Icons.badge),
                _buildInfoItem('Expiry Date', driverProfile['licenseExpiry'], Icons.calendar_month),
              ],
            ),

            const SizedBox(height: 20),

            // Certifications
            _buildSection(
              title: 'Certifications',
              icon: Icons.verified,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: driverProfile['certifications']
                      .map<Widget>((cert) => Chip(
                            label: Text(cert),
                            backgroundColor: Colors.green[50],
                            labelStyle: TextStyle(color: Colors.green[700]),
                          ))
                      .toList(),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Assigned Vehicle
            _buildSection(
              title: 'Assigned Vehicle',
              icon: Icons.directions_car,
              children: [
                Card(
                  color: Colors.green[50],
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(Icons.local_shipping, color: Colors.green[700]),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                driverProfile['vehicleAssigned'],
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Text('Main Delivery Truck'),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.arrow_forward, color: Colors.green[700]),
                          onPressed: () {
                            // Navigate to vehicle details
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Settings Section
            _buildSection(
              title: 'Settings',
              icon: Icons.settings,
              children: [
                _buildSettingItem(
                  'Notifications',
                  Icons.notifications,
                  () {},
                ),
                _buildSettingItem(
                  'Privacy & Security',
                  Icons.security,
                  () {},
                ),
                _buildSettingItem(
                  'Payment Methods',
                  Icons.payment,
                  () {},
                ),
                _buildSettingItem(
                  'Preferences',
                  Icons.tune,
                  () {},
                ),
                _buildSettingItem(
                  'Help & Support',
                  Icons.help,
                  () {},
                ),
                _buildSettingItem(
                  'About',
                  Icons.info,
                  () {},
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Logout Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  _showLogoutDialog();
                },
                icon: const Icon(Icons.logout),
                label: const Text('Logout'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[50],
                  foregroundColor: Colors.red[700],
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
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
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: Colors.green[700], size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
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

  Widget _buildSettingItem(String title, IconData icon, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Colors.green[700]),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Perform logout
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Logged out successfully'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red[700],
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}