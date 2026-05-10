import 'package:flutter/material.dart';
import 'dashboard_screen.dart';
import '../series/series_screen.dart';
import '../guides/guides_screen.dart';
import '../candidat/candidat_screen.dart';
import '../cours/cours_list_screen.dart';
import '../conduite/conduite_hub_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({Key? key}) : super(key: key);

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const DashboardScreen(), // Represents "SERIES" tab conceptually in the mockup
    GuidesScreen(),
    const CandidatScreen(),
    const CoursListScreen(),
    const ConduiteHubScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B101E),
      body: _screens[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF0B101E),
          border: Border(top: BorderSide(color: Colors.white.withOpacity(0.05))),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(0, Icons.flag_outlined, 'SERIES'),
                _buildNavItem(1, Icons.menu_book_outlined, 'GUIDES'),
                _buildNavItem(2, Icons.person_search_outlined, 'CANDIDATE'),
                _buildNavItem(3, Icons.school_outlined, 'COURSES'),
                _buildNavItem(4, Icons.drive_eta_rounded, 'CONDUITE'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = _currentIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          _currentIndex = index;
        });
      },
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 24,
            color: isSelected ? const Color(0xFF00E5FF) : const Color(0xFF64748B),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 9,
              color: isSelected ? const Color(0xFF00E5FF) : const Color(0xFF64748B),
              fontWeight: isSelected ? FontWeight.w900 : FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
