import 'package:flutter/material.dart';
import 'home.dart';
import 'memories_screen.dart';
import 'profile_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AriAmi',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const MainNavigationScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;
  
  final List<Widget> _pages = [
    const HomeScreen(),
    const MemoriesScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 15,
              offset: const Offset(0, -5),
            ),
          ],
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildBottomNavItem(
                  iconPath: 'assets/icons/home.dart',
                  isActive: _selectedIndex == 0,
                  index: 0,
                ),
                
                _buildBottomNavItem(
                  iconPath: 'assets/icons/clock.dart',
                  isActive: _selectedIndex == 1,
                  index: 1,
                ),
                
                _buildBottomNavItem(
                  iconPath: 'assets/icons/profile.dart',
                  isActive: _selectedIndex == 2,
                  index: 2,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavItem({
    required String iconPath,
    required bool isActive,
    required int index,
  }) {
    return GestureDetector(
      onTap: () => setState(() => _selectedIndex = index),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFFE080BA).withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              iconPath,
              width: 24,
              height: 24,
              color: isActive ? const Color(0xFFE080BA) : const Color(0xFF718096),
              errorBuilder: (context, error, stackTrace) {
                IconData fallbackIcon;
                if (iconPath.contains('home')) {
                  fallbackIcon = Icons.home;
                } else if (iconPath.contains('clock')) {
                  fallbackIcon = Icons.access_time;
                } else {
                  fallbackIcon = Icons.person;
                }
                
                return Icon(
                  fallbackIcon,
                  size: 24,
                  color: isActive ? const Color(0xFFE080BA) : const Color(0xFF718096),
                );
              },
            ),
            
            if (isActive) ...[
              const SizedBox(height: 4),
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: const Color(0xFFE080BA),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}