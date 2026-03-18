// import 'package:flutter/material.dart';
// import 'package:flutter_map/flutter_map.dart';
// import 'package:latlong2/latlong.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:provider/provider.dart';
// import '../services/location_service.dart';

// class TrackingScreen extends StatefulWidget {
//   final String truckId;
  
//   const TrackingScreen({Key? key, required this.truckId}) : super(key: key);

//   @override
//   _TrackingScreenState createState() => _TrackingScreenState();
// }

// class _TrackingScreenState extends State<TrackingScreen> {
//   final MapController _mapController = MapController();
//   LatLng? _currentPosition;
//   List<LatLng> _routePoints = [];
  
//   @override
//   void initState() {
//     super.initState();
//     _setupLocationListener();
//   }

//   void _setupLocationListener() {
//     FirebaseFirestore.instance
//         .collection('trucks')
//         .doc(widget.truckId)
//         .snapshots()
//         .listen((snapshot) {
//       if (snapshot.exists && mounted) {
//         final location = snapshot.data()?['lastKnownLocation'];
//         if (location != null) {
//           setState(() {
//             _currentPosition = LatLng(location['lat'], location['lng']);
            
//             // Add to route history
//             _routePoints.add(_currentPosition!);
//             if (_routePoints.length > 100) {
//               _routePoints.removeAt(0);
//             }
//           });
          
//           // Animate map to new position
//           _mapController.animateCamera(
//             CameraUpdate.newCameraPosition(
//               CameraPosition(
//                 target: _currentPosition!,
//                 zoom: 15.0,
//               ),
//             ),
//           );
//         }
//       }
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Live Tracking - Truck ${widget.truckId}'),
//         actions: [
//           IconButton(
//             icon: Icon(Icons.center_focus_strong),
//             onPressed: _centerOnCurrentLocation,
//           ),
//           IconButton(
//             icon: Icon(Icons.timeline),
//             onPressed: _toggleRouteHistory,
//           ),
//         ],
//       ),
//       body: _currentPosition == null
//           ? Center(child: CircularProgressIndicator())
//           : FlutterMap(
//               mapController: _mapController,
//               options: MapOptions(
//                 center: _currentPosition,
//                 zoom: 15.0,
//                 maxZoom: 19.0,
//                 minZoom: 3.0,
//                 interactiveFlags: 
//                     InteractiveFlag.all & ~InteractiveFlag.rotate,
//               ),
//               children: [
//                 // OpenStreetMap tiles
//                 TileLayer(
//                   urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
//                   userAgentPackageName: 'com.yourcompany.fleetapp',
//                   subdomains: ['a', 'b', 'c'],
//                   tileProvider: CachedTileProvider(),
//                 ),
                
//                 // Route polyline
//                 if (_routePoints.length > 1)
//                   PolylineLayer(
//                     polylines: [
//                       Polyline(
//                         points: _routePoints,
//                         color: Colors.blue.withOpacity(0.5),
//                         strokeWidth: 4.0,
//                       ),
//                     ],
//                   ),
                
//                 // Current location marker
//                 MarkerLayer(
//                   markers: [
//                     Marker(
//                       point: _currentPosition!,
//                       width: 80,
//                       height: 80,
//                       builder: (ctx) => Container(
//                         child: Stack(
//                           alignment: Alignment.center,
//                           children: [
//                             // Pulse animation
//                             Container(
//                               width: 50,
//                               height: 50,
//                               decoration: BoxDecoration(
//                                 shape: BoxShape.circle,
//                                 color: Colors.blue.withOpacity(0.2),
//                               ),
//                             ),
//                             // Inner marker
//                             Container(
//                               width: 20,
//                               height: 20,
//                               decoration: BoxDecoration(
//                                 shape: BoxShape.circle,
//                                 color: Colors.blue,
//                                 border: Border.all(
//                                   color: Colors.white,
//                                   width: 3,
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//     );
//   }

//   void _centerOnCurrentLocation() {
//     if (_currentPosition != null) {
//       _mapController.animateCamera(
//         CameraUpdate.newCameraPosition(
//           CameraPosition(
//             target: _currentPosition!,
//             zoom: 15.0,
//           ),
//         ),
//       );
//     }
//   }

//   void _toggleRouteHistory() {
//     // Show route history dialog or toggle visibility
//     showModalBottomSheet(
//       context: context,
//       builder: (ctx) => Container(
//         padding: EdgeInsets.all(16),
//         height: 300,
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               'Route History',
//               style: TextStyle(
//                 fontSize: 18,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//             SizedBox(height: 16),
//             Expanded(
//               child: ListView.builder(
//                 itemCount: _routePoints.length,
//                 itemBuilder: (ctx, index) {
//                   final point = _routePoints[index];
//                   return ListTile(
//                     leading: Icon(Icons.location_on),
//                     title: Text('${point.latitude.toStringAsFixed(6)}'),
//                     subtitle: Text('${point.longitude.toStringAsFixed(6)}'),
//                   );
//                 },
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// // Custom tile provider for caching
// class CachedTileProvider extends TileProvider {
//   final Map<String, Uint8List> _cache = {};

//   @override
//   ImageProvider getImage(TileCoordinates coordinates, TileLayer options) {
//     final key = '${coordinates.z}/${coordinates.x}/${coordinates.y}';
    
//     if (_cache.containsKey(key)) {
//       return MemoryImage(_cache[key]!);
//     }
    
//     return NetworkImage(
//       options.urlTemplate!
//           .replaceAll('{z}', coordinates.z.toString())
//           .replaceAll('{x}', coordinates.x.toString())
//           .replaceAll('{y}', coordinates.y.toString()),
//     );
//   }
// }