import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameCtrl = TextEditingController();
  final _userIdCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  bool _isEditing = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final auth = Provider.of<AuthProvider>(context, listen: false);
    _nameCtrl.text = auth.currentUserName;
    _userIdCtrl.text = auth.currentUserId;
    _emailCtrl.text = auth.currentUserEmail; 
  }

  void _handleUpdate() async {
    setState(() => _isLoading = true);
    final auth = Provider.of<AuthProvider>(context, listen: false);
    
    bool success = await auth.updateProfile(
      _nameCtrl.text.trim(),
      _userIdCtrl.text.trim(), 
      _emailCtrl.text.trim()
    );

    setState(() {
      _isLoading = false;
      if (success) _isEditing = false;
    });

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Profile Updated Successfully")));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Failed to update profile")));
    }
  }

  void _handleLogout() {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    auth.logout();
    Navigator.pushAndRemoveUntil(
      context, 
      MaterialPageRoute(builder: (_) => const LoginScreen()), 
      (route) => false
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isCaregiver = auth.userRole == 'Caregiver';

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Profile"),
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.close : Icons.edit),
            onPressed: () {
              setState(() {
                _isEditing = !_isEditing;
                if (!_isEditing) {
                  _nameCtrl.text = auth.currentUserName;
                  _userIdCtrl.text = auth.currentUserId;
                  _emailCtrl.text = auth.currentUserEmail;
                }
              });
            },
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            CircleAvatar(
              radius: 50,
              backgroundColor: isCaregiver ? Colors.blueGrey : Colors.teal,
              child: Icon(Icons.person, size: 50, color: Colors.white),
            ),
            const SizedBox(height: 16),
            
            // NEW: Welcome Header
            Text("Welcome, ${auth.currentUserName}!", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            Text(auth.userRole, style: const TextStyle(fontWeight: FontWeight.w500, color: Colors.grey)),
            
            const SizedBox(height: 30),

            TextField(
              controller: _nameCtrl,
              enabled: _isEditing,
              decoration: const InputDecoration(labelText: "Full Name", border: OutlineInputBorder(), prefixIcon: Icon(Icons.person)),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _userIdCtrl,
              enabled: _isEditing,
              decoration: const InputDecoration(labelText: "User ID", border: OutlineInputBorder(), prefixIcon: Icon(Icons.badge)),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _emailCtrl,
              enabled: _isEditing,
              decoration: const InputDecoration(labelText: "Email Address", border: OutlineInputBorder(), prefixIcon: Icon(Icons.email)),
            ),
            
            // Show Connected Patient (With Name)
            if (isCaregiver) ...[
              const SizedBox(height: 20),
              const Align(
                alignment: Alignment.centerLeft, 
                child: Text("Monitoring Patient:", style: TextStyle(color: Colors.grey, fontSize: 12))
              ),
              const SizedBox(height: 5),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: Colors.grey[400]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      auth.connectedPatientName.isNotEmpty ? auth.connectedPatientName : "No Patient",
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    Text(
                      "ID: ${auth.connectedPatientId}",
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 30),

            if (_isEditing)
              _isLoading 
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: _handleUpdate,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white, fixedSize: const Size(200, 45)),
                    child: const Text("Save Changes"),
                  ),
            
            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _handleLogout,
                icon: const Icon(Icons.logout),
                label: const Text("Log Out"),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}