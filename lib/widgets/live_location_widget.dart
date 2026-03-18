import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/driver_model.dart';
import '../models/trip_model.dart';

class LiveLocationWidget extends StatelessWidget {
  final Driver driver;
  final Trip? currentTrip;
  final VoidCallback onStartNavigation;

  const LiveLocationWidget({
    super.key,
    required this.driver,
    this.currentTrip,
    required this.onStartNavigation,
  });

  @override
  Widget build(BuildContext context) {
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
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: currentTrip != null
                            ? Colors.green[100]
                            : Colors.blue[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        currentTrip != null ? Icons.navigation : Icons.location_on,
                        color: currentTrip != null ? Colors.green[700] : Colors.blue[700],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          currentTrip != null ? 'Active Trip' : 'Live Location',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (currentTrip != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Destination: ${currentTrip!.dropoffLocation}',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
                if (currentTrip != null)
                  IconButton(
                    icon: const Icon(Icons.share),
                    onPressed: () {
                      _shareTripLocation(currentTrip!);
                    },
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              height: 200,
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
                image: currentTrip != null
                    ? const DecorationImage(
                        image: NetworkImage(
                          'https://maps.googleapis.com/maps/api/staticmap?'
                          'size=600x300&maptype=roadmap&markers=color:green%7C40.7128,-74.0060&'
                          'markers=color:red%7C40.7580,-73.9855&path=color:0x0000ff|weight:5|'
                          '40.7128,-74.0060|40.7580,-73.9855&key=YOUR_API_KEY',
                        ),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: currentTrip == null
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.map,
                            size: 50,
                            color: Colors.green[700],
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'No Active Trip',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 5),
                          const Text(
                            'You\'ll see navigation here when assigned',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    )
                  : null,
            ),
            if (currentTrip != null) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildTripInfo(
                      icon: Icons.location_on,
                      label: 'Pickup',
                      value: currentTrip!.pickupLocation,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildTripInfo(
                      icon: Icons.location_on,
                      label: 'Dropoff',
                      value: currentTrip!.dropoffLocation,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _launchGoogleMaps(currentTrip!),
                      icon: const Icon(Icons.map),
                      label: const Text('Open Maps'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: onStartNavigation,
                      icon: const Icon(Icons.navigation),
                      label: const Text('Start Navigation'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green[700],
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTripInfo({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _launchGoogleMaps(Trip trip) async {
    final url = trip.googleMapsUrl;
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      throw 'Could not launch $url';
    }
  }

  void _shareTripLocation(Trip trip) async {
    // Implement sharing functionality
    final url = trip.googleMapsUrl;
    // You can use share_plus package here
  }
}