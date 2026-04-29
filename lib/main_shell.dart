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
  /// 0 home, 1 labs, 2 prescriptions, 3 profile, 4 book (chamber flow).
  var _bodyIndex = 0;
  var _previousBodyIndex = 0;
  var _homeRefreshKey = 0;
  final GlobalKey<NavigatorState> _bookingNavKey = GlobalKey<NavigatorState>();

  /// Bottom bar slot index (0–4; index 2 is Book).
  int _barIndexForBody(int body) {
    return switch (body) {
      0 => 0,
      1 => 1,
      2 => 3,
      3 => 4,
      4 => 2,
      _ => 0,
    };
  }

  void _exitBookingFlow() {
    if (!mounted) return;
    setState(() {
      _bodyIndex = _previousBodyIndex;
      _homeRefreshKey++;
    });
  }

  void _openBooking() {
    setState(() {
      if (_bodyIndex != 4) {
        _previousBodyIndex = _bodyIndex;
      }
      _bodyIndex = 4;
    });
  }

  void _onBookTabTap() {
    if (_bodyIndex == 4) {
      _bookingNavKey.currentState?.popUntil((route) => route.isFirst);
      return;
    }
    _openBooking();
  }

  void _onBarTap(int index) {
    if (index == 2) {
      _onBookTabTap();
      return;
    }
    setState(() {
      final wasBooking = _bodyIndex == 4;
      _bodyIndex = switch (index) {
        0 => 0,
        1 => 1,
        3 => 2,
        4 => 3,
        _ => _bodyIndex,
      };
      if (wasBooking && _bodyIndex != 4) {
        _homeRefreshKey++;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    const outerRadius = 22.0;
    const innerRadius = 14.0;
    const barHeight = 58.0;
    const islandBottomGap = 8.0;
    final reservedBodyBottomSpace = barHeight + islandBottomGap + 10 + bottomInset;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: const Color(0xFFF8FAFB),
        systemNavigationBarColor: Colors.white,
      ),
      child: Scaffold(
        extendBody: true,
        backgroundColor: const Color(0xFFF8FAFB),
        body: Padding(
          padding: EdgeInsets.only(bottom: reservedBodyBottomSpace),
          child: IndexedStack(
            index: _bodyIndex,
            children: [
              HomeDashboard(
                userName: widget.userName,
                refreshKey: _homeRefreshKey,
              ),
              const LabReportsScreen(),
              const PrescriptionsScreen(),
              const ProfileScreen(),
              Navigator(
                key: _bookingNavKey,
                onGenerateInitialRoutes: (navigator, initialRoute) => [
                  MaterialPageRoute<void>(
                    builder: (_) => SelectChamberScreen(
                      onExitBooking: _exitBookingFlow,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        bottomNavigationBar: Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Container(
              margin: EdgeInsets.fromLTRB(
                12,
                0,
                12,
                islandBottomGap + bottomInset,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(outerRadius),
                border: Border.all(
                  color: AppColors.divider.withValues(alpha: 0.55),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(outerRadius),
                child: Material(
                  color: Colors.white.withValues(alpha: 0.9),
                  child: SizedBox(
                    height: barHeight,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(6, 6, 6, 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: _NavIconItem(
                              selected: _barIndexForBody(_bodyIndex) == 0,
                              icon: Icons.home_outlined,
                              selectedIcon: Icons.home_rounded,
                              innerRadius: innerRadius,
                              onTap: () => _onBarTap(0),
                            ),
                          ),
                          Expanded(
                            child: _NavIconItem(
                              selected: _barIndexForBody(_bodyIndex) == 1,
                              icon: Icons.science_outlined,
                              selectedIcon: Icons.science_rounded,
                              innerRadius: innerRadius,
                              onTap: () => _onBarTap(1),
                            ),
                          ),
                          Expanded(
                            child: _BookNavItem(
                              selected: _barIndexForBody(_bodyIndex) == 2,
                              onTap: () => _onBarTap(2),
                            ),
                          ),
                          Expanded(
                            child: _NavIconItem(
                              selected: _barIndexForBody(_bodyIndex) == 3,
                              icon: Icons.medication_outlined,
                              selectedIcon: Icons.medication_rounded,
                              innerRadius: innerRadius,
                              onTap: () => _onBarTap(3),
                            ),
                          ),
                          Expanded(
                            child: _NavIconItem(
                              selected: _barIndexForBody(_bodyIndex) == 4,
                              icon: Icons.person_outline_rounded,
                              selectedIcon: Icons.person_rounded,
                              innerRadius: innerRadius,
                              onTap: () => _onBarTap(4),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavIconItem extends StatelessWidget {
  const _NavIconItem({
    required this.selected,
    required this.icon,
    required this.selectedIcon,
    required this.innerRadius,
    required this.onTap,
  });

  final bool selected;
  final IconData icon;
  final IconData selectedIcon;
  final double innerRadius;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(innerRadius),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          alignment: Alignment.center,
          height: double.infinity,
          decoration: BoxDecoration(
            color: selected
                ? AppColors.teal.withValues(alpha: 0.14)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(innerRadius),
          ),
          child: AnimatedSlide(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            offset: selected ? const Offset(0, -0.14) : Offset.zero,
            child: AnimatedScale(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              scale: selected ? 1.08 : 1.0,
              child: Icon(
                selected ? selectedIcon : icon,
                size: 22,
                color: selected ? AppColors.teal : AppColors.muted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BookNavItem extends StatelessWidget {
  const _BookNavItem({
    required this.selected,
    required this.onTap,
  });

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        splashColor: AppColors.teal.withValues(alpha: 0.12),
        child: Center(
          child: Transform.translate(
            offset: Offset(0, selected ? -3 : -1),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              width: selected ? 46 : 42,
              height: selected ? 46 : 42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.teal,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.teal.withValues(alpha: selected ? 0.4 : 0.3),
                    blurRadius: selected ? 12 : 9,
                    offset: const Offset(0, 4),
                  ),
                ],
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.92),
                  width: 2.5,
                ),
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.add_rounded,
                color: Colors.white,
                size: selected ? 27 : 25,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
