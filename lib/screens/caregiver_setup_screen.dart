import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'caregiver_confirmation_screen.dart'; // NEW IMPORT

class CaregiverSetupScreen extends StatefulWidget {
  const CaregiverSetupScreen({super.key});

  @override
  State<CaregiverSetupScreen> createState() => _CaregiverSetupScreenState();
}

class _CaregiverSetupScreenState extends State<CaregiverSetupScreen> {
  final _patientIdCtrl = TextEditingController();
  String? _errorMsg;
  bool _isLoading = false;

  void _verify() async {
    setState(() {
      _isLoading = true;
      _errorMsg = null;
    });
    
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final patientId = _patientIdCtrl.text.trim();

    // 1. Just fetch the name first (Don't link yet)
    String? patientName = await auth.fetchPatientName(patientId);

    setState(() => _isLoading = false);

    if (patientName != null) {
      // 2. Name found -> Go to Confirmation Screen
      Navigator.push(
        context, 
        MaterialPageRoute(
          builder: (_) => CaregiverConfirmationScreen(
            patientId: patientId, 
            patientName: patientName
          )
        )
      );
    } else {
      setState(() => _errorMsg = "User ID not found. Please check and try again.");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Connect to Patient")),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Enter the Patient's User ID to monitor:", 
              textAlign: TextAlign.center, 
              style: TextStyle(fontSize: 18)
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _patientIdCtrl,
              decoration: InputDecoration(
                labelText: "Patient User ID",
                border: const OutlineInputBorder(),
                errorText: _errorMsg,
              ),
            ),
            const SizedBox(height: 20),
            if (_isLoading)
              const CircularProgressIndicator()
            else
              ElevatedButton(
                onPressed: _verify, 
                child: const Text("Next: Verify Details")
              ),
          ],
        ),
      ),
    );
  }
}