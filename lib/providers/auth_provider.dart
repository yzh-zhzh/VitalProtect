import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:math';

class AuthProvider with ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  bool _isLoggedIn = false;
  String _currentUserId = '';
  String _currentUserName = '';
  String _currentUserEmail = '';
  String _userRole = 'User';
  String _docId = ''; 
  String _connectedPatientId = '';
  String _connectedPatientName = '';
  
  Map<String, String> _tempRegisterData = {};
  String _generatedOtp = '';

  bool get isLoggedIn => _isLoggedIn;
  String get userRole => _userRole;
  String get currentUserId => _currentUserId;
  String get currentUserName => _currentUserName;
  String get currentUserEmail => _currentUserEmail;
  String get connectedPatientId => _connectedPatientId;
  String get connectedPatientName => _connectedPatientName;

  // --- 1. LOGIN ---
  Future<bool> login(String userId, String password, String role) async {
    try {
      final snapshot = await _db.collection('users')
          .where('userId', isEqualTo: userId)
          .where('password', isEqualTo: password)
          .where('role', isEqualTo: role)
          .get();

      if (snapshot.docs.isNotEmpty) {
        final data = snapshot.docs.first.data();
        _isLoggedIn = true;
        _currentUserId = data['userId'];
        _currentUserName = data['name'] ?? 'User';
        _currentUserEmail = data['email'] ?? ''; 
        _userRole = role;
        _docId = snapshot.docs.first.id;
        
        if (role == 'Caregiver') {
          _connectedPatientId = data['connectedPatientId'] ?? '';
          _connectedPatientName = data['connectedPatientName'] ?? '';
        }
        
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      print("Login Error: $e");
      return false;
    }
  }

  void logout() {
    _isLoggedIn = false;
    _currentUserId = '';
    _currentUserName = '';
    _currentUserEmail = '';
    _connectedPatientId = '';
    _connectedPatientName = '';
    _docId = '';
    notifyListeners();
  }

  // --- 2. REGISTER ---
  String generateOtp() {
    var rng = Random();
    _generatedOtp = (rng.nextInt(900000) + 100000).toString(); 
    return _generatedOtp;
  }

  void storeTempRegisterData(String name, String email, String userId, String password, String role) {
    _tempRegisterData = {
      'name': name,
      'email': email,
      'userId': userId,
      'password': password,
      'role': role
    };
  }

  Future<void> completeRegistration() async {
    DocumentReference ref = await _db.collection('users').add(_tempRegisterData);
    
    _isLoggedIn = true;
    _currentUserId = _tempRegisterData['userId']!;
    _currentUserName = _tempRegisterData['name']!;
    _currentUserEmail = _tempRegisterData['email']!;
    _userRole = _tempRegisterData['role']!;
    _docId = ref.id; 
    
    _tempRegisterData.clear();
    notifyListeners();
  }

  // --- 3. PROFILE UPDATE ---
  Future<bool> updateProfile(String newName, String newUserId, String newEmail) async {
    try {
      if (_docId.isEmpty) return false;

      await _db.collection('users').doc(_docId).update({
        'name': newName,
        'userId': newUserId,
        'email': newEmail,
      });

      _currentUserName = newName;
      _currentUserId = newUserId;
      _currentUserEmail = newEmail;
      notifyListeners();
      return true;
    } catch (e) {
      print("Update Error: $e");
      return false;
    }
  }

  // --- 4. CAREGIVER: FETCH PATIENT NAME (NEW) ---
  // Just checks existence and gets name. Does NOT link yet.
  Future<String?> fetchPatientName(String patientId) async {
    try {
      final snapshot = await _db.collection('users')
          .where('userId', isEqualTo: patientId)
          .where('role', isEqualTo: 'User')
          .get();
      
      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs.first.data()['name'] ?? 'Unknown';
      }
      return null; // Not found
    } catch (e) {
      print("Error fetching patient: $e");
      return null;
    }
  }

  // --- 5. CAREGIVER: LINK PATIENT (PERMANENT SAVE) ---
  Future<bool> linkPatient(String patientId) async {
    try {
      final snapshot = await _db.collection('users')
          .where('userId', isEqualTo: patientId)
          .where('role', isEqualTo: 'User')
          .get();
      
      if (snapshot.docs.isNotEmpty) {
        final patientData = snapshot.docs.first.data();
        String patientName = patientData['name'] ?? 'Unknown';

        if (_docId.isNotEmpty) {
          await _db.collection('users').doc(_docId).update({
            'connectedPatientId': patientId,
            'connectedPatientName': patientName 
          });
          _connectedPatientId = patientId;
          _connectedPatientName = patientName;
          notifyListeners();
          return true;
        }
      }
      return false;
    } catch (e) {
      print("Error linking patient: $e");
      return false;
    }
  }

  // --- 6. RECOVERY ---
  Future<Map<String, String>?> recoverAccount(String email) async {
    final snapshot = await _db.collection('users')
        .where('email', isEqualTo: email)
        .get();

    if (snapshot.docs.isNotEmpty) {
      final data = snapshot.docs.first.data();
      return {
        'userId': data['userId'],
        'password': data['password']
      };
    }
    return null;
  }
}