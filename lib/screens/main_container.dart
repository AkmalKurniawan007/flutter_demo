// File: lib/screens/main_container.dart

import 'package:flutter/material.dart';
import '../constants/colors.dart'; // Naik satu folder untuk cari constants
import 'home/home_screen.dart';
import 'scan/scan_screen.dart';
import 'wardrobe/wardrobe_screen.dart';
import 'profile/profile_screen.dart';

class MainContainer extends StatefulWidget {
  const MainContainer({super.key});

  @override
  State<MainContainer> createState() => _MainContainerState();
}

class _MainContainerState extends State<MainContainer> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const ScanScreen(),
    const WardrobeScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        backgroundColor: Colors.white,
        elevation: 5,
        // Perbaikan kecil: withOpacity deprecated di flutter baru, tapi masih bisa dipakai.
        // Jika mau update gunakan: .withAlpha(128) atau biarkan dulu.
        indicatorColor: AppColors.primary.withOpacity(0.5),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.camera_alt_outlined),
            selectedIcon: Icon(Icons.camera_alt),
            label: 'Scan',
          ),
          NavigationDestination(
            icon: Icon(Icons.door_sliding_outlined),
            selectedIcon: Icon(Icons.door_sliding),
            label: 'Lemari',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
