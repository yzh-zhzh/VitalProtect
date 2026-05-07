import 'package:health/health.dart';
import 'package:permission_handler/permission_handler.dart';

class HealthService {
  final Health _health = Health();

  Future<bool> requestPermissions() async {
    // 1. Check if Health Connect is accessible
    HealthConnectSdkStatus? status = await _health.getHealthConnectSdkStatus();
    
    // If the manifest <queries> block is wrong, this returns 'sdkUnavailable'
    if (status == HealthConnectSdkStatus.sdkUnavailable || 
        status == HealthConnectSdkStatus.sdkUnavailableProviderUpdateRequired) {
      await _health.installHealthConnect();
      return false; 
    }

    // 2. Request Activity Recognition (Steps)
    await Permission.activityRecognition.request();

    // 3. Define Types
    final types = [
      HealthDataType.HEART_RATE,
      HealthDataType.STEPS,
      HealthDataType.BLOOD_OXYGEN,
      HealthDataType.SLEEP_SESSION,
    ];

    final permissions = types.map((e) => HealthDataAccess.READ).toList();

    try {
      // 4. Request Authorization
      bool authorized = await _health.requestAuthorization(
        types,
        permissions: permissions,
      );
      return authorized;
    } catch (e) {
      print("Permission Exception: $e");
      return false;
    }
  }

  Future<Map<String, dynamic>> fetchHealthData() async {
    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day);
    final yesterday = now.subtract(const Duration(hours: 24));

    int steps = 0;
    int heartRate = 0;
    int spo2 = 0;
    String sleepDuration = "0h 0m";
    List<HealthDataPoint> heartRateHistory = [];
    List<HealthDataPoint> spo2History = [];

    try {
      // Steps
      steps = await _health.getTotalStepsInInterval(midnight, now) ?? 0;

      // Sleep
      List<HealthDataPoint> sleepData = await _health.getHealthDataFromTypes(
        startTime: yesterday,
        endTime: now,
        types: [HealthDataType.SLEEP_SESSION],
      );
      
      sleepData = _health.removeDuplicates(sleepData);
      int totalSleepMin = 0;
      for (var s in sleepData) {
        if (s.value is NumericHealthValue) {
           totalSleepMin += (s.value as NumericHealthValue).numericValue.toInt();
        }
      }
      int hours = totalSleepMin ~/ 60;
      int mins = totalSleepMin % 60;
      sleepDuration = "${hours}h ${mins}m";

      // History
      List<HealthDataPoint> rawHistory = await _health.getHealthDataFromTypes(
        startTime: yesterday,
        endTime: now,
        types: [HealthDataType.HEART_RATE, HealthDataType.BLOOD_OXYGEN],
      );
      rawHistory = _health.removeDuplicates(rawHistory);

      for (var point in rawHistory) {
        if (point.type == HealthDataType.HEART_RATE) {
          heartRateHistory.add(point);
        } else if (point.type == HealthDataType.BLOOD_OXYGEN) {
          spo2History.add(point);
        }
      }

      heartRateHistory.sort((a, b) => b.dateTo.compareTo(a.dateTo));
      spo2History.sort((a, b) => b.dateTo.compareTo(a.dateTo));

      if (heartRateHistory.isNotEmpty) {
        heartRate = (heartRateHistory.first.value as NumericHealthValue).numericValue.toInt();
      }
      if (spo2History.isNotEmpty) {
        double val = (spo2History.first.value as NumericHealthValue).numericValue.toDouble();
        spo2 = (val <= 1.0) ? (val * 100).toInt() : val.toInt();
      }

    } catch (e) {
      print("Fetch Error: $e");
    }

    return {
      'steps': steps,
      'heartRate': heartRate,
      'spo2': spo2,
      'sleep': sleepDuration,
      'hrHistory': heartRateHistory,
      'spo2History': spo2History,
    };
  }
}