import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'medication_screen.dart';
import 'chat_screen.dart';
import 'emergency_screen.dart';
import 'profile_screen.dart';
import 'details_screen.dart';
import 'health_status_screen.dart';
import '../providers/health_provider.dart';
import '../providers/auth_provider.dart';

class CaregiverDashboard extends StatefulWidget {
  const CaregiverDashboard({super.key});

  @override
  State<CaregiverDashboard> createState() => _CaregiverDashboardState();
}

class _CaregiverDashboardState extends State<CaregiverDashboard> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    
    String connectionText = auth.connectedPatientName.isNotEmpty 
        ? auth.connectedPatientName 
        : (auth.connectedPatientId.isNotEmpty ? auth.connectedPatientId : "No Patient");

    final List<Widget> pages = [
      const _CaregiverHomeView(), 
      const MedicationScreen(),
      const ChatScreen(),
      const EmergencyScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Caregiver View", style: TextStyle(fontSize: 18)),
            Text("Connected to: $connectionText", style: const TextStyle(fontSize: 13, color: Colors.white70)),
          ],
        ),
        backgroundColor: Colors.blueGrey,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen())),
          )
        ],
      ),
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        height: 60,
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.monitor_heart), label: 'Monitor'),
          NavigationDestination(icon: Icon(Icons.medication), label: 'Meds'),
          NavigationDestination(icon: Icon(Icons.smart_toy), label: 'AI'),
          NavigationDestination(icon: Icon(Icons.emergency), label: 'SOS'),
        ],
      ),
    );
  }
}

class _CaregiverHomeView extends StatelessWidget {
  const _CaregiverHomeView();

  @override
  Widget build(BuildContext context) {
    final health = context.watch<HealthProvider>();
    bool isHealthy = !health.isEmergency;
    String todayStr = DateFormat('MMM d').format(DateTime.now());

    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GestureDetector(
            onTap: () {
               if (!isHealthy) Navigator.push(context, MaterialPageRoute(builder: (_) => const HealthStatusScreen()));
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: isHealthy ? Colors.green : Colors.red,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  isHealthy ? "Patient Status: Healthy" : "Status: Unhealthy (Check Details)",
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
          
          const SizedBox(height: 10),
          
          Expanded(
            flex: 3, 
            child: GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.4, 
              physics: const NeverScrollableScrollPhysics(), 
              children: [
                _buildCompactCard(context, "Heart Rate", "${health.heartRate} bpm", Icons.favorite, health.heartRate > 100 ? Colors.red : Colors.redAccent, () {
                   Navigator.push(context, MaterialPageRoute(builder: (_) => DetailsScreen(
                     title: "Heart Rate", 
                     unit: "BPM", 
                     color: Colors.redAccent, 
                     value: health.heartRate.toString(), 
                     dateText: todayStr,
                     points: health.heartRateSpots,
                   )));
                }),
                _buildCompactCard(context, "SpO2", "${health.spo2}%", Icons.water_drop, Colors.blueAccent, () {
                   Navigator.push(context, MaterialPageRoute(builder: (_) => DetailsScreen(
                     title: "SpO2", 
                     unit: "%", 
                     color: Colors.blueAccent, 
                     value: health.spo2.toString(),
                     dateText: todayStr,
                     points: health.spo2Spots,
                   )));
                }),
                _buildCompactCard(context, "Sleep", health.sleep, Icons.bed, Colors.deepPurple, () {}),
                _buildCompactCard(context, "Steps", "${health.steps}", Icons.directions_walk, Colors.green, () {}),
              ],
            ),
          ),
          // ... (Rest of UI) ...
           const SizedBox(height: 10),

          Expanded(
            flex: 1, 
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                       Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: Colors.red[50], borderRadius: BorderRadius.circular(8)),
                        child: const Icon(Icons.monitor_heart, color: Colors.redAccent),
                      ),
                      const SizedBox(width: 12),
                      const Text("Live ECG Signal", style: TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const Text("Normal Rhythm", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactCard(BuildContext context, String title, String value, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 4),
            Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
            Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}