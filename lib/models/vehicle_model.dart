import 'package:cloud_firestore/cloud_firestore.dart';

class Vehicle {
  final String vehicleId;
  final String companyId;
  final String plateNumber;
  final String model;
  final String? driverId;
  final String status;
  final double? fuelLevel;
  final int? odometer;
  final DateTime? lastMaintenance;

  Vehicle({
    required this.vehicleId,
    required this.companyId,
    required this.plateNumber,
    required this.model,
    this.driverId,
    required this.status,
    this.fuelLevel,
    this.odometer,
    this.lastMaintenance,
  });

  factory Vehicle.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Vehicle(
      vehicleId: doc.id,
      companyId: data['companyId'] ?? '',
      plateNumber: data['plateNumber'] ?? '',
      model: data['model'] ?? '',
      driverId: data['driverId'],
      status: data['status'] ?? 'active',
      fuelLevel: (data['fuelLevel'] as num?)?.toDouble(),
      odometer: data['odometer'],
      lastMaintenance: (data['lastMaintenance'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'companyId': companyId,
      'plateNumber': plateNumber,
      'model': model,
      'driverId': driverId,
      'status': status,
      'fuelLevel': fuelLevel,
      'odometer': odometer,
      'lastMaintenance': lastMaintenance != null ? Timestamp.fromDate(lastMaintenance!) : null,
    };
  }

  String get displayName => '$model - $plateNumber';
}