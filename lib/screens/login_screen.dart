import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'register_screen.dart';
import 'forgot_password_screen.dart';
import 'main_scaffold.dart'; // NEW IMPORT
import 'caregiver_dashboard.dart'; // NEW IMPORT

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool isCaregiver = false;
  final _userIdController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _showError = false;

  void _handleLogin() async {
    setState(() => _showError = false);
    
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final role = isCaregiver ? 'Caregiver' : 'User';
    
    // Attempt Login
    bool success = await auth.login(
      _userIdController.text.trim(), 
      _passwordController.text.trim(), 
      role
    );

    if (success) {
      // FIX: Explicitly navigate to the dashboard upon success
      if (isCaregiver) {
        Navigator.pushReplacement(
          context, 
          MaterialPageRoute(builder: (_) => const CaregiverDashboard())
        );
      } else {
        Navigator.pushReplacement(
          context, 
          MaterialPageRoute(builder: (_) => const MainScaffold())
        );
      }
    } else {
      setState(() => _showError = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.health_and_safety, size: 80, color: Color(0xFF00C896)),
                const SizedBox(height: 10),
                Text(
                  "VitalProtect",
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold, color: const Color(0xFF00C896))
                ),
                const SizedBox(height: 40),

                // Role Toggle
                Row(
                  children: [
                    Expanded(child: _buildRoleButton("User", !isCaregiver)),
                    const SizedBox(width: 10),
                    Expanded(child: _buildRoleButton("Caregiver", isCaregiver)),
                  ],
                ),
                const SizedBox(height: 30),

                // Inputs
                TextField(
                  controller: _userIdController,
                  decoration: InputDecoration(
                    labelText: "User ID",
                    border: const OutlineInputBorder(),
                    errorText: _showError ? " " : null,
                    prefixIcon: const Icon(Icons.person),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: "Password",
                    border: const OutlineInputBorder(),
                    errorText: _showError ? "Wrong User ID or Password." : null,
                    prefixIcon: const Icon(Icons.lock),
                  ),
                ),

                const SizedBox(height: 10),
                
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const ForgotPasswordScreen()));
                    },
                    child: const Text("Forgot User ID / Password?"),
                  ),
                ),

                const SizedBox(height: 10),

                // Login Button
                ElevatedButton(
                  onPressed: _handleLogin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00C896),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text("LOG IN", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),

                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Don't have an account?"),
                    TextButton(
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen()));
                      },
                      child: const Text("Register Now"),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoleButton(String title, bool isSelected) {
    return ElevatedButton(
      onPressed: () {
        setState(() {
          isCaregiver = (title == "Caregiver");
          _showError = false;
        });
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: isSelected ? const Color(0xFF007EA7) : Colors.grey[200],
        foregroundColor: isSelected ? Colors.white : Colors.black54,
        elevation: isSelected ? 4 : 0,
      ),
      child: Text(title),
    );
  }
}