// lib/providers/auth_provider.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/driver_model.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  Driver? _currentDriver;
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  Driver? get currentDriver => _currentDriver;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  AuthProvider() {
    _auth.authStateChanges().listen((User? user) async {
      if (user != null) {
        await _loadDriverData(user.uid);
      } else {
        _currentDriver = null;
        notifyListeners();
      }
    });
  }

  Future<void> _loadDriverData(String uid) async {
    try {
      final driverDoc = await _firestore.collection('drivers').doc(uid).get();
      
      if (driverDoc.exists) {
        _currentDriver = Driver.fromFirestore(driverDoc);
      } else {
        _currentDriver = null;
      }
      notifyListeners();
    } catch (e) {
      // Use debugPrint instead of print for production
      debugPrint('Error loading driver data: $e');
      _currentDriver = null;
      notifyListeners();
    }
  }

  // Register driver with email and password
  // Updated registerDriver method in auth_provider.dart
Future<bool> registerDriver(String email, String password) async {
  _isLoading = true;
  _errorMessage = null;
  notifyListeners();

  try {
    // First, create the Firebase Auth user
    final userCredential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    
    // Now check if driver exists in drivers collection with this email
    final driverQuery = await _firestore
        .collection('drivers')
        .where('email', isEqualTo: email)
        .limit(1)
        .get();

    if (driverQuery.docs.isEmpty) {
      // No driver record found - this might be a problem
      // You could create a basic driver record here
      await _firestore.collection('drivers').doc(userCredential.user!.uid).set({
        'email': email,
        'name': email.split('@')[0], // Temporary name
        'companyId': 'default_company', // You might want to handle this differently
        'role': 'driver',
        'status': 'pending',
        'authCreated': true,
        'authCreatedAt': FieldValue.serverTimestamp(),
        'uid': userCredential.user!.uid,
      });
      
      _errorMessage = 'Account created but no driver profile found. Please contact admin.';
    } else {
      // Driver record exists - update it with auth info
      final driverDoc = driverQuery.docs.first;
      final driverData = driverDoc.data();
      
      await _firestore.collection('drivers').doc(userCredential.user!.uid).set({
        ...driverData,
        'uid': userCredential.user!.uid,
        'authCreated': true,
        'authCreatedAt': FieldValue.serverTimestamp(),
      });

      // Delete old document if ID is different
      if (driverDoc.id != userCredential.user!.uid) {
        await _firestore.collection('drivers').doc(driverDoc.id).delete();
      }
    }

    // Send email verification
    await userCredential.user!.sendEmailVerification();

    _isLoading = false;
    notifyListeners();
    return true;

  } on FirebaseAuthException catch (e) {
    _isLoading = false;
    _errorMessage = _handleAuthException(e);
    notifyListeners();
    return false;
  } catch (e) {
    _isLoading = false;
    _errorMessage = 'Registration failed: ${e.toString()}';
    notifyListeners();
    return false;
  }
}

  // Sign in method
  Future<bool> signIn(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Authenticate with Firebase Auth
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      // Check if driver exists in drivers collection
      final driverDoc = await _firestore
          .collection('drivers')
          .doc(result.user!.uid)
          .get();
      
      if (!driverDoc.exists) {
        // Check if driver exists by email (maybe they registered but document wasn't updated correctly)
        final driverQuery = await _firestore
            .collection('drivers')
            .where('email', isEqualTo: email)
            .limit(1)
            .get();
            
        if (driverQuery.docs.isNotEmpty) {
          // Update the driver document with the correct UID
          final driverData = driverQuery.docs.first.data();
          await _firestore.collection('drivers').doc(result.user!.uid).set({
            ...driverData,
            'uid': result.user!.uid,
          });
          // Delete old document
          await _firestore.collection('drivers').doc(driverQuery.docs.first.id).delete();
          
          // Load the driver data
          _currentDriver = Driver.fromFirestore(
            await _firestore.collection('drivers').doc(result.user!.uid).get()
          );
        } else {
          // No driver record found
          await _auth.signOut();
          _errorMessage = 'No driver account found with this email. Please register first.';
          _isLoading = false;
          notifyListeners();
          return false;
        }
      } else {
        // Load driver data
        _currentDriver = Driver.fromFirestore(driverDoc);
      }
      
      // Check if email is verified
      if (!result.user!.emailVerified) {
        // Show warning but still allow login
        _errorMessage = 'Please verify your email address. Check your inbox.';
      }
      
      _isLoading = false;
      notifyListeners();
      return true;
      
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      if (e.code == 'user-not-found') {
        _errorMessage = 'No account found. Please register first.';
      } else {
        _errorMessage = _handleAuthException(e);
      }
      notifyListeners();
      return false;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'An unexpected error occurred';
      notifyListeners();
      return false;
    }
  }

  // Resend verification email
  Future<void> resendVerificationEmail() async {
    try {
      await _auth.currentUser?.sendEmailVerification();
      _errorMessage = 'Verification email sent!';
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to send verification email';
      notifyListeners();
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
    _currentDriver = null;
    notifyListeners();
  }

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Handle auth exceptions
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Wrong password provided.';
      case 'invalid-email':
        return 'Invalid email address.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'email-already-in-use':
        return 'An account already exists with this email. Please login.';
      case 'weak-password':
        return 'Password is too weak. Please use at least 6 characters.';
      case 'too-many-requests':
        return 'Too many attempts. Try again later.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';
      default:
        return 'Authentication failed: ${e.message}';
    }
  }
}