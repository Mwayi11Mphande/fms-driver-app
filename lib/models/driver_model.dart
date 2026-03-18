// lib/models/driver_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class Driver {
  final String uid;
  final String companyId;
  final String name;
  final String email;
  final String? phone;
  final String? assignedVehicleId;
  final String status;
  final String role;
  final String? photoUrl;  // Add this field

  Driver({
    required this.uid,
    required this.companyId,
    required this.name,
    required this.email,
    this.phone,
    this.assignedVehicleId,
    required this.status,
    required this.role,
    this.photoUrl,  // Add this
  });

  factory Driver.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Driver(
      uid: doc.id,
      companyId: data['companyId'] ?? '',
      name: data['name'] ?? 'Unknown',
      email: data['email'] ?? '',
      phone: data['phone'],
      assignedVehicleId: data['assignedVehicleId'],
      status: data['status'] ?? 'offline',
      role: data['role'] ?? 'driver',
      photoUrl: data['photoUrl'],  // Add this
    );
  }
}