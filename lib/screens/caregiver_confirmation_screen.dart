import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'success_screen.dart';

class CaregiverConfirmationScreen extends StatefulWidget {
  final String patientId;
  final String patientName;

  const CaregiverConfirmationScreen({
    super.key, 
    required this.patientId, 
    required this.patientName
  });

  @override
  State<CaregiverConfirmationScreen> createState() => _CaregiverConfirmationScreenState();
}

class _CaregiverConfirmationScreenState extends State<CaregiverConfirmationScreen> {
  bool _isLoading = false;

  void _confirmAndLink() async {
    setState(() => _isLoading = true);
    final auth = Provider.of<AuthProvider>(context, listen: false);

    // Actual Database Update happens here
    bool success = await auth.linkPatient(widget.patientId);

    setState(() => _isLoading = false);

    if (success) {
      // Go to Success Screen
      Navigator.pushReplacement(
        context, 
        MaterialPageRoute(builder: (_) => const SuccessScreen())
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Connection failed. Please try again."))
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Confirm Patient")),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.person_search, size: 80, color: Colors.blueGrey),
            const SizedBox(height: 24),
            
            const Text(
              "Is this the correct patient?",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),

            // Details Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Column(
                children: [
                  _buildDetailRow("Patient Name", widget.patientName),
                  const Divider(height: 24),
                  _buildDetailRow("User ID", widget.patientId),
                ],
              ),
            ),

            const SizedBox(height: 40),

            // Confirm Button
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else
              ElevatedButton(
                onPressed: _confirmAndLink,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00C896),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text("Yes, Confirm & Connect", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            
            const SizedBox(height: 16),

            // Cancel Button
            OutlinedButton(
              onPressed: () => Navigator.pop(context), // Go back to re-enter ID
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text("No, Re-enter ID"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ],
    );
  }
}