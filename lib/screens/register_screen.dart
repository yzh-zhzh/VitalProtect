import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/email_service.dart'; 
import 'otp_verification_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  String _selectedRole = 'User';
  final _nameCtrl = TextEditingController(); // NEW
  final _emailCtrl = TextEditingController();
  final _userIdCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();
  bool _isLoading = false;

  void _handleRegister() async {
    if (_nameCtrl.text.isEmpty || _emailCtrl.text.isEmpty || _userIdCtrl.text.isEmpty || _passCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please fill all fields")));
      return;
    }
    if (_passCtrl.text != _confirmPassCtrl.text) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Passwords do not match")));
      return;
    }

    setState(() => _isLoading = true);
    final auth = Provider.of<AuthProvider>(context, listen: false);
    
    // Store data (Including Name)
    auth.storeTempRegisterData(
      _nameCtrl.text.trim(), // NEW
      _emailCtrl.text.trim(), 
      _userIdCtrl.text.trim(), 
      _passCtrl.text.trim(), 
      _selectedRole
    );
    
    String otp = auth.generateOtp();
    final emailService = EmailService();
    bool sent = await emailService.sendOtpEmail(_emailCtrl.text.trim(), otp);

    setState(() => _isLoading = false);

    if (sent) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("OTP sent to your email!")));
      Navigator.push(context, MaterialPageRoute(builder: (_) => OtpVerificationScreen(correctOtp: otp, isRegistration: true)));
    } else {
      // Fallback Demo
      _showDemoDialog(otp);
    }
  }

  void _showDemoDialog(String otp) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Demo Mode"),
        content: Text("Since email failed, here is your code: $otp"),
        actions: [TextButton(onPressed: () {
          Navigator.pop(ctx);
          Navigator.push(context, MaterialPageRoute(builder: (_) => OtpVerificationScreen(correctOtp: otp, isRegistration: true)));
        }, child: const Text("OK"))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Register")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<String>(
              value: _selectedRole,
              decoration: const InputDecoration(labelText: "I am a...", border: OutlineInputBorder()),
              items: const [
                DropdownMenuItem(value: "User", child: Text("User (Patient)")),
                DropdownMenuItem(value: "Caregiver", child: Text("Caregiver")),
              ],
              onChanged: (val) => setState(() => _selectedRole = val!),
            ),
            const SizedBox(height: 16),
            
            // NEW: Name Field
            TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: "Full Name", border: OutlineInputBorder(), prefixIcon: Icon(Icons.person))),
            const SizedBox(height: 16),
            
            TextField(controller: _emailCtrl, decoration: const InputDecoration(labelText: "Email Address", border: OutlineInputBorder(), prefixIcon: Icon(Icons.email))),
            const SizedBox(height: 16),
            TextField(controller: _userIdCtrl, decoration: const InputDecoration(labelText: "Set User ID", border: OutlineInputBorder(), prefixIcon: Icon(Icons.badge))),
            const SizedBox(height: 16),
            TextField(controller: _passCtrl, obscureText: true, decoration: const InputDecoration(labelText: "Password", border: OutlineInputBorder(), prefixIcon: Icon(Icons.lock))),
            const SizedBox(height: 16),
            TextField(controller: _confirmPassCtrl, obscureText: true, decoration: const InputDecoration(labelText: "Confirm Password", border: OutlineInputBorder(), prefixIcon: Icon(Icons.lock_outline))),
            const SizedBox(height: 24),
            
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else
              ElevatedButton(
                onPressed: _handleRegister,
                style: ElevatedButton.styleFrom(backgroundColor: Theme.of(context).primaryColor, foregroundColor: Colors.white, padding: const EdgeInsets.all(16)),
                child: const Text("Register & Verify Email"),
              ),
          ],
        ),
      ),
    );
  }
}