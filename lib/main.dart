import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart'; 
import 'providers/health_provider.dart';
import 'providers/auth_provider.dart';
import 'screens/main_scaffold.dart';
import 'screens/login_screen.dart';
import 'screens/caregiver_dashboard.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => HealthProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: const VitalProtectApp(),
    ),
  );
}

class VitalProtectApp extends StatelessWidget {
  const VitalProtectApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VitalProtect',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00C896), 
          brightness: Brightness.light,
          primary: const Color(0xFF00C896),
          secondary: const Color(0xFF007EA7),
        ),
        textTheme: GoogleFonts.poppinsTextTheme(), 
        scaffoldBackgroundColor: const Color(0xFFF4F6F8),
      ),
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    
    if (!auth.isLoggedIn) {
      return const LoginScreen();
    }

    if (auth.userRole == 'Caregiver') {
      return const CaregiverDashboard();
    } else {
      return const MainScaffold();
    }
  }
}