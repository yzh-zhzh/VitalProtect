import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart'; 
import '../providers/health_provider.dart';

class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({super.key});

  Future<void> _makePhoneCall(BuildContext context, String phoneNumber) async {
    final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Cannot launch dialer")));
      }
    }
  }

  Future<void> _sendEmail(BuildContext context, String recipient, HealthProvider health) async {
    // FIX: Replaced stressLevel with Sleep info
    String body = "URGENT: I am feeling unwell.\n\n"
                  "My Current Vitals:\n"
                  "- Heart Rate: ${health.heartRate} bpm\n"
                  "- SpO2: ${health.spo2}%\n"
                  "- Sleep (Last 24h): ${health.sleep}\n\n"
                  "Please help!";
    
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: recipient,
      query: 'subject=URGENT: SOS Alert&body=$body',
    );

    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Cannot launch email app")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final health = context.watch<HealthProvider>();
    final contacts = health.contacts;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Emergency SOS"),
        backgroundColor: Colors.redAccent,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            color: Colors.red[50],
            width: double.infinity,
            child: const Column(
              children: [
                Icon(Icons.warning_amber_rounded, size: 60, color: Colors.red),
                SizedBox(height: 10),
                Text(
                  "Help is on the way", 
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.red)
                ),
                Text("Contact your designated caregivers immediately.", textAlign: TextAlign.center),
              ],
            ),
          ),
          Expanded(
            child: contacts.isEmpty 
              ? const Center(child: Text("No emergency contacts added.")) 
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: contacts.length,
                  itemBuilder: (context, index) {
                    final contact = contacts[index];
                    return Card(
                      elevation: 3,
                      margin: const EdgeInsets.only(bottom: 16),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(contact.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 5),
                            Text("Phone: ${contact.phone}"),
                            Text("Email: ${contact.email}"),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton.icon(
                                    icon: const Icon(Icons.call),
                                    label: const Text("Call"),
                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                                    onPressed: () => _makePhoneCall(context, contact.phone),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    icon: const Icon(Icons.email),
                                    label: const Text("Email"),
                                    style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                                    onPressed: () => _sendEmail(context, contact.email, health),
                                  ),
                                ),
                              ],
                            )
                          ],
                        ),
                      ),
                    );
                  },
                ),
          ),
        ],
      ),
    );
  }
}