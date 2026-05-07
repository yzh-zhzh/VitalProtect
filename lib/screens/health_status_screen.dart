import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/health_provider.dart';

class HealthStatusScreen extends StatelessWidget {
  const HealthStatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final health = context.watch<HealthProvider>();
    final warnings = health.healthWarnings;

    return Scaffold(
      appBar: AppBar(title: const Text("Health Analysis")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                const Icon(Icons.warning_amber_rounded, color: Colors.red, size: 40),
                const SizedBox(width: 10),
                Text(
                  "${warnings.length} Abnormalities Detected",
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.red),
                ),
              ],
            ),
            const Divider(height: 30, thickness: 2),

            // List of Warnings
            if (warnings.isEmpty)
              const Text("Your vitals have returned to normal ranges.")
            else
              ...warnings.map((warning) => _buildWarningCard(warning)),

            const SizedBox(height: 30),
            
            // Medical Advice Section
            const Text("Recommended Actions", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            _buildAdviceCard(
              "Consult a Doctor", 
              "Your vitals are outside the normal range. Please visit a clinic if you feel dizzy, short of breath, or experience chest pain.",
              Icons.local_hospital
            ),
            _buildAdviceCard(
              "Rest & Hydrate", 
              "Sit down and drink water. Stress or dehydration can sometimes cause temporary spikes in heart rate.",
              Icons.self_improvement
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWarningCard(String text) {
    return Card(
      color: Colors.red[50],
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            const Icon(Icons.error, color: Colors.red),
            const SizedBox(width: 10),
            Expanded(child: Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
          ],
        ),
      ),
    );
  }

  Widget _buildAdviceCard(String title, String desc, IconData icon) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(backgroundColor: Colors.blue[50], child: Icon(icon, color: Colors.blue)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(desc),
      ),
    );
  }
}