import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:health/health.dart';
import '../services/health_service.dart';

// --- DATA MODELS ---

class EcgRecord {
  final String id;
  final String diagnosis;
  final String description;
  final DateTime timestamp;
  final int avgHeartRate;
  final List<FlSpot> dataPoints;

  EcgRecord({
    required this.id,
    required this.diagnosis,
    required this.description,
    required this.timestamp,
    required this.avgHeartRate,
    required this.dataPoints,
  });
}

class Contact {
  String id;
  String name;
  String phone;
  String email;
  Contact({this.id = '', required this.name, required this.phone, required this.email});
}

class Medication {
  String id;
  String name;
  String dose;
  String time;
  bool taken;
  Medication({this.id = '', required this.name, required this.dose, required this.time, required this.taken});
}

// --- PROVIDER ---

class HealthProvider with ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final HealthService _healthService = HealthService();

  // 1. HEALTH DATA
  int _heartRate = 0;
  int _spo2 = 0;
  int _steps = 0;
  String _sleep = "0h 0m"; 
  
  List<HealthDataPoint> _hrHistory = [];
  List<HealthDataPoint> _spo2History = [];

  // 2. APP STATE
  final List<FlSpot> _ecgPoints = [];
  double _timeCounter = 0;
  Timer? _animTimer;
  final List<EcgRecord> _ecgHistory = [];
  List<Contact> _contacts = [];
  List<Medication> _medications = [];
  List<String> _healthWarnings = [];
  bool _isEmergency = false;
  String? _errorMessage;
  bool _isLoading = false;

  // --- GETTERS ---
  int get heartRate => _heartRate;
  int get spo2 => _spo2;
  int get steps => _steps;
  String get sleep => _sleep;
  
  List<FlSpot> get ecgPoints => _ecgPoints;
  List<EcgRecord> get ecgHistory => _ecgHistory;
  List<Contact> get contacts => _contacts;
  List<Medication> get medications => _medications;
  List<String> get healthWarnings => _healthWarnings;
  bool get isEmergency => _isEmergency;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _isLoading;
  int get waterIntake => 0; 

  // --- GRAPH HELPERS ---
  List<FlSpot> get heartRateSpots {
    if (_hrHistory.isEmpty) return [];
    return _hrHistory.map((e) {
      double hour = e.dateTo.hour + (e.dateTo.minute / 60.0);
      double val = (e.value as NumericHealthValue).numericValue.toDouble();
      return FlSpot(hour, val);
    }).toList();
  }

  List<FlSpot> get spo2Spots {
    if (_spo2History.isEmpty) return [];
    return _spo2History.map((e) {
      double hour = e.dateTo.hour + (e.dateTo.minute / 60.0);
      double val = (e.value as NumericHealthValue).numericValue.toDouble();
      if (val <= 1.0) val = val * 100;
      return FlSpot(hour, val);
    }).toList();
  }

  // --- CONSTRUCTOR ---
  HealthProvider() {
    _startVisualizer();
    _fetchContacts();
    _fetchMedications();
    _generateDummyEcgHistory();
    // Sync on startup
    syncHealthData();
  }

  // --- SYNC ACTION ---
  Future<void> syncHealthData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      bool authorized = await _healthService.requestPermissions();
      if (authorized) {
        final data = await _healthService.fetchHealthData();
        
        _steps = data['steps'];
        _heartRate = data['heartRate'];
        _spo2 = data['spo2'];
        _sleep = data['sleep'];
        _hrHistory = data['hrHistory'];
        _spo2History = data['spo2History'];

        _checkHealthStatus();
      } else {
        _errorMessage = "Permissions Denied. Please enable Health Connect.";
      }
    } catch (e) {
      _errorMessage = "Sync Error: $e";
      print("Sync Error: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _checkHealthStatus() {
    _healthWarnings.clear();
    if (_heartRate > 120) _healthWarnings.add("Heart Rate Critical (>120 BPM)");
    if (_spo2 > 0 && _spo2 < 90) _healthWarnings.add("Low Blood Oxygen (<90%)");
    _isEmergency = _healthWarnings.isNotEmpty;
  }

  // --- VISUALIZER ---
  void _startVisualizer() {
    _animTimer?.cancel();
    _animTimer = Timer.periodic(const Duration(milliseconds: 40), (timer) {
      double bpm = _heartRate > 0 ? _heartRate.toDouble() : 60.0;
      double speed = bpm / 60.0;
      double val = sin(_timeCounter * speed) * 0.1;
      if ((_timeCounter * speed) % 3.14 < 0.2) val += 0.8; 
      _ecgPoints.add(FlSpot(_timeCounter, val));
      _timeCounter += 0.1;
      if (_ecgPoints.length > 100) _ecgPoints.removeAt(0);
      notifyListeners();
    });
  }

  void _generateDummyEcgHistory() {
    _ecgHistory.add(EcgRecord(
      id: '1', diagnosis: 'Sinus Rhythm', description: 'Normal Heartbeat', 
      timestamp: DateTime.now(), avgHeartRate: 72, 
      dataPoints: List.generate(50, (i) => FlSpot(i.toDouble(), sin(i * 0.5)))
    ));
  }

  // --- FIRESTORE ACTIONS ---
  Future<void> _fetchContacts() async {
    try {
      final snapshot = await _db.collection('contacts').get();
      _contacts = snapshot.docs.map((doc) => Contact(
        id: doc.id, name: doc['name'], phone: doc['phone'], email: doc['email']
      )).toList();
      notifyListeners();
    } catch (e) { print("Error contacts: $e"); }
  }

  Future<void> addContact(String name, String phone, String email) async {
    DocumentReference ref = await _db.collection('contacts').add({'name': name, 'phone': phone, 'email': email});
    _contacts.add(Contact(id: ref.id, name: name, phone: phone, email: email));
    notifyListeners();
  }

  Future<void> removeContact(int index) async {
    String id = _contacts[index].id;
    await _db.collection('contacts').doc(id).delete();
    _contacts.removeAt(index);
    notifyListeners();
  }

  Future<void> _fetchMedications() async {
    try {
      final snapshot = await _db.collection('medications').get();
      _medications = snapshot.docs.map((doc) => Medication(
        id: doc.id, name: doc['name'], dose: doc['dose'], time: doc['time'], taken: doc['taken']
      )).toList();
      notifyListeners();
    } catch (e) { print("Error meds: $e"); }
  }

  Future<void> addMedication(String name, String dose, String time) async {
    DocumentReference ref = await _db.collection('medications').add({'name': name, 'dose': dose, 'time': time, 'taken': false});
    _medications.add(Medication(id: ref.id, name: name, dose: dose, time: time, taken: false));
    notifyListeners();
  }

  Future<void> updateMedication(int index, String name, String dose, String time) async {
    String id = _medications[index].id;
    await _db.collection('medications').doc(id).update({'name': name, 'dose': dose, 'time': time});
    _medications[index]..name = name..dose = dose..time = time;
    notifyListeners();
  }

  Future<void> toggleMedicationTaken(int index, bool isTaken) async {
    String id = _medications[index].id;
    await _db.collection('medications').doc(id).update({'taken': isTaken});
    _medications[index].taken = isTaken;
    notifyListeners();
  }

  Future<void> removeMedication(int index) async {
    String id = _medications[index].id;
    await _db.collection('medications').doc(id).delete();
    _medications.removeAt(index);
    notifyListeners();
  }

  void addWater() { notifyListeners(); }

  @override
  void dispose() {
    _animTimer?.cancel();
    super.dispose();
  }
}