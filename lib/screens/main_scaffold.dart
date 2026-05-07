import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'medication_screen.dart';
import 'chat_screen.dart';
import 'emergency_screen.dart';

class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const HomeScreen(),
    const MedicationScreen(),
    const ChatScreen(),
    const EmergencyScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          // NEW: Hiding labels
          labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
          // NEW: Enlarging icons
          iconTheme: MaterialStateProperty.all(const IconThemeData(size: 32)), 
        ),
        child: NavigationBar(
          height: 70,
          selectedIndex: _currentIndex,
          onDestinationSelected: (int index) {
            setState(() {
              _currentIndex = index;
            });
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.monitor_heart_outlined),
              selectedIcon: Icon(Icons.monitor_heart),
              label: 'Vitals',
            ),
            NavigationDestination(
              icon: Icon(Icons.medication_outlined),
              selectedIcon: Icon(Icons.medication),
              label: 'Meds',
            ),
            NavigationDestination(
              icon: Icon(Icons.smart_toy_outlined),
              selectedIcon: Icon(Icons.smart_toy),
              label: 'AI Coach',
            ),
            NavigationDestination(
              icon: Icon(Icons.emergency_outlined, color: Colors.red),
              selectedIcon: Icon(Icons.emergency, color: Colors.red),
              label: 'SOS',
            ),
          ],
        ),
      ),
    );
  }
}