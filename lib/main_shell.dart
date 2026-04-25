import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';
import 'booking/select_chamber_screen.dart';
import 'home_dashboard.dart';
import 'tabs/lab_reports_screen.dart';
import 'tabs/prescriptions_screen.dart';
import 'tabs/profile_screen.dart';

/// Root after sign-in: home, labs, book (opens flow), prescriptions, profile.
class MainShell extends StatefulWidget {
  const MainShell({super.key, this.userName = 'Patient'});

  final String userName;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  /// 0 home, 1 labs, 2 prescriptions, 3 profile.
  var _bodyIndex = 0;

  /// Bottom bar index for [BottomNavigationBar] (0–4; index 2 is Book only).
  int _barIndexForBody(int body) {
    return switch (body) {
      0 => 0,
      1 => 1,
      2 => 3,
      3 => 4,
      _ => 0,
    };
  }

  void _openBooking() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const SelectChamberScreen()),
    );
  }

  void _onBarTap(int index) {
    if (index == 2) {
      _openBooking();
      return;
    }
    setState(() {
      _bodyIndex = switch (index) {
        0 => 0,
        1 => 1,
        3 => 2,
        4 => 3,
        _ => _bodyIndex,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: const Color(0xFFF8FAFB),
        systemNavigationBarColor: Colors.white,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFB),
        body: IndexedStack(
          index: _bodyIndex,
          children: [
            HomeDashboard(userName: widget.userName),
            const LabReportsScreen(),
            const PrescriptionsScreen(),
            const ProfileScreen(),
          ],
        ),
        bottomNavigationBar: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: AppColors.teal,
          unselectedItemColor: AppColors.muted,
          selectedFontSize: 12,
          unselectedFontSize: 11,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w800),
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
          currentIndex: _barIndexForBody(_bodyIndex),
          onTap: _onBarTap,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.science_outlined),
              label: 'Labs',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_month_rounded),
              label: 'Book',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.medication_outlined),
              label: 'Rx',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
