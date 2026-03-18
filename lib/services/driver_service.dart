// lib/services/driver_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/driver_model.dart';
import '../models/vehicle_model.dart';
import '../models/trip_model.dart';

class DriverService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get current driver stream
  Stream<Driver?> getCurrentDriver() {
    final User? user = _auth.currentUser;
    if (user == null) return Stream.value(null);

    return _firestore
        .collection('drivers')
        .doc(user.uid)
        .snapshots()
        .map((snapshot) {
          if (!snapshot.exists) return null;
          return Driver.fromFirestore(snapshot);
        });
  }

  // Get assigned vehicle stream
  Stream<Vehicle?> getAssignedVehicle(String? vehicleId) {
    if (vehicleId == null) return Stream.value(null);

    return _firestore
        .collection('vehicles')
        .doc(vehicleId)
        .snapshots()
        .map((snapshot) {
          if (!snapshot.exists) return null;
          return Vehicle.fromFirestore(snapshot);
        });
  }

  // Get current active trip
  Stream<Trip?> getCurrentTrip(String driverId, String companyId) {
    return _firestore
        .collection('trips')
        .where('driverId', isEqualTo: driverId)
        .where('companyId', isEqualTo: companyId)
        .where('status', whereIn: ['assigned', 'started', 'in_progress'])
        .limit(1)
        .snapshots()
        .map((querySnapshot) {
          if (querySnapshot.docs.isEmpty) return null;
          return Trip.fromFirestore(querySnapshot.docs.first);
        });
  }

  // Update driver status
  Future<void> updateDriverStatus(String driverId, String status) async {
    await _firestore.collection('drivers').doc(driverId).update({
      'status': status,
      'lastActive': FieldValue.serverTimestamp(),
    });
  }

  // Get today's stats
  Future<Map<String, dynamic>> getTodayStats(String driverId, String companyId) async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    try {
      final tripsQuery = await _firestore
          .collection('trips')
          .where('driverId', isEqualTo: driverId)
          .where('companyId', isEqualTo: companyId)
          .where('startTime', isGreaterThanOrEqualTo: startOfDay)
          .where('startTime', isLessThan: endOfDay)
          .where('status', isEqualTo: 'completed')
          .get();

      double earnings = 0;
      int rideCount = tripsQuery.docs.length;

      for (var doc in tripsQuery.docs) {
        earnings += (doc.data()['earnings'] as num?)?.toDouble() ?? 0;
      }

      return {
        'rides': rideCount.toString(),
        'earnings': '\$${earnings.toStringAsFixed(0)}',
      };
    } catch (e) {
      return {
        'rides': '0',
        'earnings': '\$0',
      };
    }
  }

  // Get upcoming trips
  Stream<List<Trip>> getUpcomingTrips(String driverId, String companyId) {
    return _firestore
        .collection('trips')
        .where('driverId', isEqualTo: driverId)
        .where('companyId', isEqualTo: companyId)
        .where('status', isEqualTo: 'assigned')
        .orderBy('startTime', descending: false)
        .limit(5)
        .snapshots()
        .map((querySnapshot) {
          return querySnapshot.docs
              .map((doc) => Trip.fromFirestore(doc))
              .toList();
        });
  }

  // Get maintenance tasks
  Stream<List<Map<String, dynamic>>> getMaintenanceTasks(String vehicleId) {
    return _firestore
        .collection('maintenance')
        .where('vehicleId', isEqualTo: vehicleId)
        .where('status', isEqualTo: 'pending')
        .orderBy('dueDate', descending: false)
        .snapshots()
        .map((querySnapshot) {
          return querySnapshot.docs.map((doc) {
            final data = doc.data();
            return {
              'vehicle': data['vehicleName'] ?? 'Vehicle',
              'task': data['task'] ?? 'Maintenance',
              'due': _getDueText(data['dueDate'] as Timestamp?),
            };
          }).toList();
        });
  }

  String _getDueText(Timestamp? dueDate) {
    if (dueDate == null) return 'Unknown';
    
    final now = DateTime.now();
    final due = dueDate.toDate();
    final difference = due.difference(now).inDays;
    
    if (difference < 0) return 'Overdue';
    if (difference == 0) return 'Today';
    if (difference == 1) return 'Tomorrow';
    return '$difference days';
  }
}