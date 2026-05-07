import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/email_service.dart';
import 'otp_verification_screen.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailCtrl = TextEditingController();
  bool _isLoading = false;

  void _handleRecovery() async {
    setState(() => _isLoading = true);
    final auth = Provider.of<AuthProvider>(context, listen: false);
    
    // 1. Check if email exists in Firebase
    final result = await auth.recoverAccount(_emailCtrl.text.trim());
    
    if (result != null) {
      // 2. Generate OTP
      String otp = auth.generateOtp();

      // 3. Send Email
      final emailService = EmailService();
      bool sent = await emailService.sendOtpEmail(_emailCtrl.text.trim(), otp);
      
      setState(() => _isLoading = false);

      if (sent) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("OTP sent to your email.")));
        Navigator.push(context, MaterialPageRoute(builder: (_) => OtpVerificationScreen(
          correctOtp: otp, 
          isRegistration: false,
          recoveredData: result,
        )));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Error sending email. Showing demo.")));
        _showDemoDialog(otp, result);
      }
    } else {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Email not found in our records.")));
    }
  }

  void _showDemoDialog(String otp, Map<String, String> data) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Demo Mode"),
        content: Text("Your code is: $otp"),
        actions: [TextButton(onPressed: () {
          Navigator.pop(ctx);
          Navigator.push(context, MaterialPageRoute(builder: (_) => OtpVerificationScreen(
            correctOtp: otp, 
            isRegistration: false,
            recoveredData: data,
          )));
        }, child: const Text("OK"))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Recovery")),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text(
              "Enter your registered email address. We will send you a One-Time Password to recover your account.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 30),
            TextField(
              controller: _emailCtrl, 
              decoration: const InputDecoration(labelText: "Email Address", border: OutlineInputBorder(), prefixIcon: Icon(Icons.email))
            ),
            const SizedBox(height: 30),
            if (_isLoading) 
              const CircularProgressIndicator()
            else 
              ElevatedButton(
                onPressed: _handleRecovery,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: Colors.white,
                ),
                child: const Text("Send OTP"),
              ),
          ],
        ),
      ),
    );
  }
}