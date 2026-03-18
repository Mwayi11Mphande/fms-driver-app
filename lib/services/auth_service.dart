// // lib/providers/auth_provider.dart
// import 'package:flutter/material.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import '../models/driver_model.dart';

// class AuthProvider extends ChangeNotifier {
//   final FirebaseAuth _auth = FirebaseAuth.instance;
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
//   Driver? _currentDriver;
//   bool _isLoading = false;
//   String? _errorMessage;

//   // Getters
//   Driver? get currentDriver => _currentDriver;
//   bool get isLoading => _isLoading;
//   String? get errorMessage => _errorMessage;

//   AuthProvider() {
//     _auth.authStateChanges().listen((User? user) async {
//       if (user != null) {
//         await _loadDriverData(user.uid);
//       } else {
//         _currentDriver = null;
//         notifyListeners();
//       }
//     });
//   }

//   Future<void> _loadDriverData(String uid) async {
//     try {
//       // First try to get from drivers collection
//       final driverDoc = await _firestore.collection('drivers').doc(uid).get();
      
//       if (driverDoc.exists) {
//         _currentDriver = Driver.fromFirestore(driverDoc);
//       } else {
//         // If not in drivers, try users collection
//         final userDoc = await _firestore.collection('users').doc(uid).get();
//         if (userDoc.exists) {
//           _currentDriver = Driver.fromUserFirestore(userDoc);
//         }
//       }
//       notifyListeners();
//     } catch (e) {
//       print('Error loading driver data: $e');
//       _currentDriver = null;
//       notifyListeners();
//     }
//   }

//   Future<bool> signIn(String email, String password) async {
//     _isLoading = true;
//     _errorMessage = null;
//     notifyListeners();

//     try {
//       UserCredential result = await _auth.signInWithEmailAndPassword(
//         email: email,
//         password: password,
//       );
      
//       // Verify user is a driver
//       final userDoc = await _firestore
//           .collection('users')
//           .doc(result.user!.uid)
//           .get();
      
//       if (!userDoc.exists || userDoc.data()?['role'] != 'driver') {
//         await _auth.signOut();
//         _errorMessage = 'Access denied. Driver account required.';
//         _isLoading = false;
//         notifyListeners();
//         return false;
//       }
      
//       await _loadDriverData(result.user!.uid);
//       _isLoading = false;
//       notifyListeners();
//       return true;
//     } on FirebaseAuthException catch (e) {
//       _isLoading = false;
//       _errorMessage = _handleAuthException(e);
//       notifyListeners();
//       return false;
//     } catch (e) {
//       _isLoading = false;
//       _errorMessage = 'An unexpected error occurred';
//       notifyListeners();
//       return false;
//     }
//   }

//   Future<void> signOut() async {
//     await _auth.signOut();
//     _currentDriver = null;
//     notifyListeners();
//   }

//   void clearError() {
//     _errorMessage = null;
//     notifyListeners();
//   }

//   String _handleAuthException(FirebaseAuthException e) {
//     switch (e.code) {
//       case 'user-not-found':
//         return 'No user found with this email.';
//       case 'wrong-password':
//         return 'Wrong password provided.';
//       case 'invalid-email':
//         return 'Invalid email address.';
//       case 'user-disabled':
//         return 'This account has been disabled.';
//       case 'too-many-requests':
//         return 'Too many attempts. Try again later.';
//       default:
//         return 'Authentication failed: ${e.message}';
//     }
//   }
// }