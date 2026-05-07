import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/health_provider.dart';
import 'emergency_screen.dart';
import 'details_screen.dart'; 
import 'ecg_history_screen.dart'; 
import 'health_status_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final health = context.watch<HealthProvider>();
    String todayStr = DateFormat('MMM d').format(DateTime.now());

    // Show error if sync failed
    if (health.errorMessage != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(health.errorMessage!), backgroundColor: Colors.red),
        );
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Live Dashboard"),
        actions: [
          IconButton(
            icon: health.isLoading 
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) 
              : const Icon(Icons.sync, color: Colors.blue),
            onPressed: () {
               ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Syncing with Health Connect..."))
              );
              context.read<HealthProvider>().syncHealthData();
            },
          ),
          IconButton(
            icon: const Icon(Icons.account_circle, color: Colors.black87),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen())),
          ),
         if (health.isEmergency)
             IconButton(
              icon: const Icon(Icons.warning, color: Colors.red),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EmergencyScreen())),
            )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildStatusBanner(context, health),
            const SizedBox(height: 16),
            _buildMiniECGButton(context),
            const SizedBox(height: 20),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildVitalCard(context, "Heart Rate", "${health.heartRate} bpm", Icons.favorite, health.heartRate > 100 ? Colors.red : Colors.redAccent, () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => DetailsScreen(
                      title: "Heart Rate", unit: "BPM", color: Colors.redAccent, 
                      value: health.heartRate.toString(), dateText: todayStr, 
                      points: health.heartRateSpots
                    )));
                }),
                _buildVitalCard(context, "SpO2", "${health.spo2}%", Icons.water_drop, Colors.blueAccent, () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => DetailsScreen(
                      title: "SpO2", unit: "%", color: Colors.blueAccent, 
                      value: health.spo2.toString(), dateText: todayStr, 
                      points: health.spo2Spots
                    )));
                }),
                
                // REPLACED STRESS WITH SLEEP
                _buildVitalCard(context, "Sleep", health.sleep, Icons.bed, Colors.deepPurple, () {}),
                
                _buildVitalCard(context, "Steps", "${health.steps}", Icons.directions_walk, Colors.green, () {}),
              ],
            ),
            const SizedBox(height: 20),
            _buildWaterTracker(context, health),
          ],
        ),
      ),
    );
  }
  
  Widget _buildStatusBanner(BuildContext context, HealthProvider health) {
    bool isHealthy = !health.isEmergency;
    return GestureDetector(
      onTap: () {
        if (!isHealthy) Navigator.push(context, MaterialPageRoute(builder: (_) => const HealthStatusScreen()));
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(color: isHealthy ? Colors.green : Colors.red, borderRadius: BorderRadius.circular(12)),
        child: Center(child: Text(isHealthy ? "Healthy" : "Unhealthy (Tap for details)", style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold))),
      ),
    );
  }

  Widget _buildMiniECGButton(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EcgHistoryScreen())),
      child: Container(
        height: 80, padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Row(children: [
                Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.red[50], borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.monitor_heart, color: Colors.redAccent, size: 30)),
                const SizedBox(width: 16),
                const Text("Live ECG", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ]),
            const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 18),
        ]),
      ),
    );
  }

  Widget _buildVitalCard(BuildContext context, String title, String value, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, color: color, size: 30), const SizedBox(height: 10),
          Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
          Text(title, style: const TextStyle(color: Colors.grey)),
        ]),
      ),
    );
  }

  Widget _buildWaterTracker(BuildContext context, HealthProvider health) {
    return Container(
      padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [const BoxShadow(color: Colors.black12, blurRadius: 10)]),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text("Water Intake", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              Text("${health.waterIntake} / 8 cups", style: const TextStyle(fontSize: 14, color: Colors.grey)),
          ]),
          IconButton(onPressed: () => context.read<HealthProvider>().addWater(), icon: const Icon(Icons.add_circle, color: Colors.blue, size: 32))
      ]),
    );
  }
}