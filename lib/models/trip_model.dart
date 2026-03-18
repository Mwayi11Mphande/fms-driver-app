import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class Trip {
  final String tripId;
  final String companyId;
  final String driverId;
  final String? vehicleId;
  final String status; // 'assigned', 'started', 'in_progress', 'completed', 'cancelled'
  final String pickupLocation;
  final String dropoffLocation;
  final GeoPoint pickupCoordinates;
  final GeoPoint dropoffCoordinates;
  final DateTime? startTime;
  final DateTime? endTime;
  final double? distance;
  final String? notes;
  final String? customerName;
  final String? customerPhone;

  Trip({
    required this.tripId,
    required this.companyId,
    required this.driverId,
    this.vehicleId,
    required this.status,
    required this.pickupLocation,
    required this.dropoffLocation,
    required this.pickupCoordinates,
    required this.dropoffCoordinates,
    this.startTime,
    this.endTime,
    this.distance,
    this.notes,
    this.customerName,
    this.customerPhone,
  });

  factory Trip.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Trip(
      tripId: doc.id,
      companyId: data['companyId'] ?? '',
      driverId: data['driverId'] ?? '',
      vehicleId: data['vehicleId'],
      status: data['status'] ?? 'assigned',
      pickupLocation: data['pickupLocation'] ?? '',
      dropoffLocation: data['dropoffLocation'] ?? '',
      pickupCoordinates: data['pickupCoordinates'] ?? const GeoPoint(0, 0),
      dropoffCoordinates: data['dropoffCoordinates'] ?? const GeoPoint(0, 0),
      startTime: (data['startTime'] as Timestamp?)?.toDate(),
      endTime: (data['endTime'] as Timestamp?)?.toDate(),
      distance: (data['distance'] as num?)?.toDouble(),
      notes: data['notes'],
      customerName: data['customerName'],
      customerPhone: data['customerPhone'],
    );
  }

  LatLng get pickupLatLng => LatLng(pickupCoordinates.latitude, pickupCoordinates.longitude);
  LatLng get dropoffLatLng => LatLng(dropoffCoordinates.latitude, dropoffCoordinates.longitude);

  String get googleMapsUrl {
    return 'https://www.google.com/maps/dir/?api=1&origin=${pickupCoordinates.latitude},${pickupCoordinates.longitude}&destination=${dropoffCoordinates.latitude},${dropoffCoordinates.longitude}&travelmode=driving';
  }
}