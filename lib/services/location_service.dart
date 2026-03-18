// import 'dart:async';
// import 'package:geolocator/geolocator.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter_background_service/flutter_background_service.dart';
// import 'package:firebase_core/firebase_core.dart';

// class LocationService {
//   static final LocationService _instance = LocationService._internal();
//   factory LocationService() => _instance;
//   LocationService._internal();

//   Timer? _locationTimer;
//   Position? _lastPosition;
//   String? _currentTruckId;
//   bool _isTracking = false;
  
//   // Update interval - 10 seconds for real-time, adjust based on needs
//   static const int UPDATE_INTERVAL_SECONDS = 10;
//   static const int DISTANCE_FILTER_METERS = 50; // Only update if moved 50m

//   Future<void> initialize() async {
//     bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
//     if (!serviceEnabled) {
//       throw Exception('Location services are disabled.');
//     }

//     LocationPermission permission = await Geolocator.checkPermission();
//     if (permission == LocationPermission.denied) {
//       permission = await Geolocator.requestPermission();
//       if (permission == LocationPermission.denied) {
//         throw Exception('Location permissions are denied.');
//       }
//     }

//     if (permission == LocationPermission.deniedForever) {
//       throw Exception('Location permissions are permanently denied.');
//     }

//     // Initialize background service
//     await initializeBackgroundService();
//   }

//   Future<void> initializeBackgroundService() async {
//     final service = FlutterBackgroundService();
    
//     await service.configure(
//       androidConfiguration: AndroidConfiguration(
//         onStart: onStart,
//         autoStart: true,
//         isForegroundMode: true,
//         notificationChannelId: 'location_tracking',
//         initialNotificationTitle: 'Fleet Tracking',
//         initialNotificationContent: 'Tracking your location',
//         foregroundServiceNotificationId: 888,
//       ),
//       iosConfiguration: IosConfiguration(
//         autoStart: true,
//         onForeground: onStart,
//         onBackground: onIosBackground,
//       ),
//     );
//   }

//   @pragma('vm:entry-point')
//   static void onStart(ServiceInstance service) async {
//     if (service is AndroidServiceInstance) {
//       service.setAsForegroundService();
//     }

//     // Initialize Firebase if not already initialized
//     await Firebase.initializeApp();
    
//     // Start periodic location updates
//     Timer.periodic(Duration(seconds: UPDATE_INTERVAL_SECONDS), (timer) async {
//       if (service is AndroidServiceInstance) {
//         service.setForegroundNotificationInfo(
//           title: "Fleet Tracking Active",
//           content: "Last update: ${DateTime.now().toLocal()}",
//         );
//       }
      
//       try {
//         Position position = await Geolocator.getCurrentPosition(
//           desiredAccuracy: LocationAccuracy.high,
//         );
        
//         // Get truck ID from shared preferences or service parameter
//         final truckId = await getCurrentTruckId();
//         if (truckId != null) {
//           await updateLocationInFirestore(truckId, position);
//         }
//       } catch (e) {
//         print('Error updating location: $e');
//       }
//     });
//   }

//   @pragma('vm:entry-point')
//   static Future<bool> onIosBackground(ServiceInstance service) async {
//     WidgetsFlutterBinding.ensureInitialized();
//     await Firebase.initializeApp();
//     return true;
//   }

//   Future<void> startTracking(String truckId) async {
//     _currentTruckId = truckId;
//     _isTracking = true;
    
//     // Start background service
//     final service = FlutterBackgroundService();
//     service.startService();

//     // Set driver status to active in Firestore
//     await updateDriverStatus('active');
    
//     // Start immediate location updates
//     _locationTimer = Timer.periodic(
//       Duration(seconds: UPDATE_INTERVAL_SECONDS),
//       _updateLocation,
//     );
//   }

//   Future<void> stopTracking() async {
//     _isTracking = false;
//     _locationTimer?.cancel();
    
//     // Stop background service
//     final service = FlutterBackgroundService();
//     service.stopService();
    
//     // Update driver status
//     await updateDriverStatus('offline');
//   }

//   Future<void> _updateLocation(Timer timer) async {
//     if (!_isTracking || _currentTruckId == null) return;

//     try {
//       Position position = await Geolocator.getCurrentPosition(
//         desiredAccuracy: LocationAccuracy.high,
//       );

//       // Check if we should update (distance filter)
//       if (_shouldUpdateLocation(position)) {
//         await updateLocationInFirestore(_currentTruckId!, position);
//         _lastPosition = position;
//       }
//     } catch (e) {
//       print('Location update error: $e');
//     }
//   }

//   bool _shouldUpdateLocation(Position newPosition) {
//     if (_lastPosition == null) return true;
    
//     double distance = Geolocator.distanceBetween(
//       _lastPosition!.latitude,
//       _lastPosition!.longitude,
//       newPosition.latitude,
//       newPosition.longitude,
//     );
    
//     return distance >= DISTANCE_FILTER_METERS;
//   }

//   static Future<void> updateLocationInFirestore(
//     String truckId, 
//     Position position
//   ) async {
//     final firestore = FirebaseFirestore.instance;
//     final batch = firestore.batch();
    
//     // Update truck's last known location
//     final truckRef = firestore.collection('trucks').doc(truckId);
//     batch.update(truckRef, {
//       'lastKnownLocation': {
//         'lat': position.latitude,
//         'lng': position.longitude,
//         'timestamp': FieldValue.serverTimestamp(),
//         'speed': position.speed,
//         'heading': position.heading,
//       },
//       'lastUpdated': FieldValue.serverTimestamp(),
//     });

//     // Add to location history (limit to last 1000 locations)
//     final locationRef = truckRef.collection('locations').doc();
//     batch.set(locationRef, {
//       'lat': position.latitude,
//       'lng': position.longitude,
//       'timestamp': FieldValue.serverTimestamp(),
//       'speed': position.speed,
//       'heading': position.heading,
//       'accuracy': position.accuracy,
//     });

//     await batch.commit();
    
//     // Optional: Clean up old locations (keep last 1000)
//     await _cleanupOldLocations(truckId);
//   }

//   static Future<void> _cleanupOldLocations(String truckId) async {
//     final firestore = FirebaseFirestore.instance;
//     final locationsRef = firestore
//         .collection('trucks')
//         .doc(truckId)
//         .collection('locations')
//         .orderBy('timestamp', descending: true);

//     final snapshot = await locationsRef.get();
//     if (snapshot.docs.length > 1000) {
//       for (int i = 1000; i < snapshot.docs.length; i++) {
//         await snapshot.docs[i].reference.delete();
//       }
//     }
//   }

//   Future<void> updateDriverStatus(String status) async {
//     final driverId = await getCurrentDriverId();
//     if (driverId != null) {
//       await FirebaseFirestore.instance
//           .collection('drivers')
//           .doc(driverId)
//           .update({
//         'status': status,
//         'lastActive': FieldValue.serverTimestamp(),
//       });
//     }
//   }

//   static Future<String?> getCurrentTruckId() async {
//     // Implement based on your auth/storage solution
//     // Example using SharedPreferences
//     return 'TRUCK_ID_HERE';
//   }

//   static Future<String?> getCurrentDriverId() async {
//     // Implement based on your auth/storage solution
//     return 'DRIVER_ID_HERE';
//   }
// }