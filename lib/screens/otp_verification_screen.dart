import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'caregiver_setup_screen.dart'; // REQUIRED
import 'success_screen.dart'; // REQUIRED

class OtpVerificationScreen extends StatefulWidget {
  final String correctOtp;
  final bool isRegistration;
  final Map<String, String>? recoveredData; 

  const OtpVerificationScreen({
    super.key, 
    required this.correctOtp, 
    required this.isRegistration,
    this.recoveredData
  });

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final _otpCtrl = TextEditingController();
  bool _isWrong = false;

  void _verify() async {
    if (_otpCtrl.text == widget.correctOtp) {
      if (widget.isRegistration) {
        // --- REGISTRATION FLOW ---
        final auth = Provider.of<AuthProvider>(context, listen: false);
        await auth.completeRegistration(); // Saves to Firebase & sets role

        // FIX: Check Role to determine next screen
        if (auth.userRole == 'Caregiver') {
          // Caregivers go to Setup Screen first
          Navigator.pushReplacement(
            context, 
            MaterialPageRoute(builder: (_) => const CaregiverSetupScreen())
          );
        } else {
          // Users go straight to Success Screen
          Navigator.pushReplacement(
            context, 
            MaterialPageRoute(builder: (_) => const SuccessScreen())
          );
        }
      } else {
        // --- RECOVERY FLOW ---
        Navigator.push(context, MaterialPageRoute(builder: (_) => _RecoveryResultScreen(data: widget.recoveredData!)));
      }
    } else {
      setState(() => _isWrong = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Verify Email")),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text("Enter the OTP sent to your email."),
            const SizedBox(height: 20),
            TextField(
              controller: _otpCtrl,
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              style: TextStyle(color: _isWrong ? Colors.red : Colors.black, fontSize: 24, letterSpacing: 8),
              decoration: InputDecoration(
                hintText: "######",
                errorText: _isWrong ? "Wrong One-Time Passcode entered! Please Try Again." : null,
                errorStyle: const TextStyle(color: Colors.red),
              ),
            ),
            const SizedBox(height: 30),
            ElevatedButton(onPressed: _verify, child: const Text("Verify Code")),
          ],
        ),
      ),
    );
  }
}

// (Keep _RecoveryResultScreen unchanged below)
class _RecoveryResultScreen extends StatelessWidget {
  final Map<String, String> data;
  const _RecoveryResultScreen({required this.data});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Account Recovered")),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle, size: 80, color: Colors.green),
              const SizedBox(height: 20),
              const Text(
                "Here are your credentials:", 
                style: TextStyle(fontSize: 18),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      Text("User ID: ${data['userId']}", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      Text("Password: ${data['password']}", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: () => Navigator.popUntil(context, (route) => route.isFirst), 
                child: const Text("Back to Login")
              ),
            ],
          ),
        ),
      ),
    );
  }
}