import 'package:flutter/material.dart';

import 'login_screen.dart';
import 'register_screen.dart';

/// MediCare onboarding-style splash using the doctor photo as full-screen background.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  static const Color _teal = Color(0xFF00B5A8);
  static const Color _navy = Color(0xFF0D1B2A);
  static const Color _muted = Color(0xFF6B7C8C);
  static const Color _lightTeal = Color(0xFFD8F3F0);
  static const Color _lightTealSurface = Color(0xFFE8F8F6);
  static const Color _divider = Color(0xFFE5E9EF);
  static const Color _starGold = Color(0xFFFFB020);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/splashscreen/doctor_splash_screen.png',
            fit: BoxFit.cover,
            alignment: const Alignment(0.15, -0.15),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.white.withValues(alpha: 0.00),
                  Colors.white.withValues(alpha: 0.00),
                  Colors.white.withValues(alpha: 0.80),
                  Colors.white.withValues(alpha: 0.97),
                ],
                stops: const [0.0, 0.0, 0.8, 1.0],
              ),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final content = Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildHeader(context),
                      const SizedBox(height: 28),
                      _buildHero(context),
                      const SizedBox(height:95),
                      _buildProfileCard(context),
                      const SizedBox(height: 14),
                      _buildPrimaryCta(context),
                      const SizedBox(height: 10),
                      _buildLoginRow(context),
                    ],
                  ),
                );

                if (constraints.maxHeight < 760) {
                  return SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: constraints.maxHeight),
                      child: content,
                    ),
                  );
                }

                return content;
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _AppLogoBadge(),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'MediCare',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: _navy,
                      fontWeight: FontWeight.w800,
                      fontSize: 20,
                      letterSpacing: -0.3,
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                'Your Health, Our Priority',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: _muted,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: _lightTealSurface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _lightTeal),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.verified_user_rounded, size: 16, color: _teal.withValues(alpha: 0.9)),
              const SizedBox(width: 6),
              Text(
                'Trusted Healthcare',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: _teal,
                      fontWeight: FontWeight.w700,
                      fontSize: 10.5,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHero(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: _navy,
                  fontWeight: FontWeight.w500,
                  height: 1.15,
                  fontSize: 45,
                  letterSpacing: -0.4,
                ),
            children: const [
              TextSpan(text: 'Expert Care, \nJust a\n'),
              TextSpan(
                text: 'Tap Away',
                style: TextStyle(color: _teal),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Container(
              width: 50,
              height: 4,
              decoration: BoxDecoration(
                color: _teal,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 4),
            Container(
              width: 10,
              height: 4,
              decoration: BoxDecoration(
                color: _teal,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: 250,
          height: 60,
          child: Text(
            'Book appointments, consult \nspecialists, and manage \nyour health with ease.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color.fromARGB(255, 0, 0, 0),
                  height: 1.45,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
          ),
        ),
      ],
    );
  }

  Widget _buildProfileCard(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 8,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      surfaceTintColor: Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _divider.withValues(alpha: 0.85)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: _lightTealSurface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: _lightTeal, width: 1.2),
                      boxShadow: [
                        BoxShadow(
                          color: _teal.withValues(alpha: 0.12),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(Icons.person_rounded, color: _teal, size: 28),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Dr. Fatima Ahmed',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: _navy,
                                fontWeight: FontWeight.w800,
                                fontSize: 16.5,
                                letterSpacing: -0.2,
                                height: 1.2,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'MBBS, FCPS (Medicine)',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: _teal,
                                fontWeight: FontWeight.w700,
                                fontSize: 12.5,
                                height: 1.2,
                              ),
                        ),
                        Text(
                          'Consultant Physician',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: _muted,
                                fontSize: 12,
                                height: 1.25,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _cardRow(
                context,
                icon: Icons.shield_rounded,
                title: '5+ Years Experience',
                subtitle: 'Providing trusted care to patients.',
              ),
              const Divider(height: 20, thickness: 0.8, color: _divider),
              _cardRow(
                context,
                icon: Icons.calendar_month_rounded,
                title: 'Available for Consultation',
                subtitle: 'In-person & Online appointments.',
              ),
              const Divider(height: 20, thickness: 0.8, color: _divider),
              _cardRow(
                context,
                icon: Icons.star_rounded,
                title: 'Patient Rating',
                subtitle: '4.9 / 5.0 (500+ Reviews)',
                subtitleBold: true,
                showRatingStars: true,
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        _patientAvatarStack(),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: _muted,
                                    fontSize: 12,
                                    height: 1.25,
                                  ),
                              children: const [
                                TextSpan(
                                  text: '2,500+ ',
                                  style: TextStyle(color: _teal, fontWeight: FontWeight.w800),
                                ),
                                TextSpan(text: 'Patients Treated.'),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    flex: 2,
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
                      decoration: BoxDecoration(
                        color: _lightTealSurface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: _lightTeal),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.shield_outlined, size: 18, color: _teal.withValues(alpha: 0.85)),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text.rich(
                              TextSpan(
                                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                      color: _muted,
                                      fontSize: 10,
                                      height: 1.35,
                                    ),
                                children: const [
                                  TextSpan(text: 'Your health is '),
                                  TextSpan(
                                    text: 'in safe hands',
                                    style: TextStyle(color: _teal, fontWeight: FontWeight.w800),
                                  ),
                                  TextSpan(text: '.'),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Overlapping patient avatars for the social-proof row (cleaner than chained translates).
  Widget _patientAvatarStack() {
    const colors = [
      Color(0xFF94A3B8),
      Color(0xFF64748B),
      Color(0xFF475569),
    ];
    const size = 26.0;
    const overlap = 9.0;
    final width = size + overlap * (colors.length - 1);
    return SizedBox(
      width: width,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (var i = 0; i < colors.length; i++)
            Positioned(
              left: i * overlap,
              child: _patientChip(colors[i]),
            ),
        ],
      ),
    );
  }

  Widget _cardRow(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    bool subtitleBold = false,
    bool showRatingStars = false,
  }) {
    return InkWell(
      onTap: () {},
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Icon(icon, color: _teal, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: _navy,
                          fontWeight: FontWeight.w800,
                          fontSize: 13.5,
                          height: 1.2,
                        ),
                  ),
                  if (showRatingStars) ...[
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        for (var i = 0; i < 4; i++)
                          Icon(Icons.star_rounded, size: 15, color: _starGold.withValues(alpha: 0.95)),
                        Icon(Icons.star_half_rounded, size: 15, color: _starGold.withValues(alpha: 0.95)),
                      ],
                    ),
                  ],
                  SizedBox(height: showRatingStars ? 4 : 2),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: subtitleBold ? _navy : _muted,
                          fontSize: 11.8,
                          height: 1.25,
                          fontWeight: subtitleBold ? FontWeight.w700 : FontWeight.w500,
                        ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(Icons.chevron_right_rounded, color: _muted.withValues(alpha: 0.45), size: 20),
            ),
          ],
        ),
      ),
    );
  }

  Widget _patientChip(Color color) {
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        border: Border.all(color: Colors.white, width: 2),
      ),
    );
  }

  Widget _buildPrimaryCta(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const RegisterScreen()),
          );
        },
        style: FilledButton.styleFrom(
          backgroundColor: _teal,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, letterSpacing: 0.2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Create Account'),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.arrow_forward_rounded, size: 18),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginRow(BuildContext context) {
    return Center(
      child: Text.rich(
        TextSpan(
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: _muted,
                fontSize: 14,
              ),
          children: [
            const TextSpan(text: 'Already have an account? '),
            WidgetSpan(
              alignment: PlaceholderAlignment.baseline,
              baseline: TextBaseline.alphabetic,
              child: GestureDetector(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
                  );
                },
                child: Text(
                  'Log in',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: _teal,
                        fontWeight: FontWeight.w800,
                        fontSize: 13.5,
                        decoration: TextDecoration.underline,
                        decorationColor: _teal,
                      ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureFooter(BuildContext context) {
    const items = [
      (Icons.calendar_today_outlined, 'Easy\nBooking'),
      (Icons.videocam_outlined, 'Online\nConsultations'),
      (Icons.lock_outline_rounded, 'Secure &\nPrivate'),
      (Icons.favorite_border_rounded, 'Patient\nFocused'),
    ];

    return Row(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0)
            Container(
              width: 1,
              height: 40,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              color: _lightTeal,
            ),
          Expanded(
            child: _footerItem(context, items[i].$1, items[i].$2),
          ),
        ],
      ],
    );
  }

  Widget _footerItem(BuildContext context, IconData icon, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 20, color: _teal.withValues(alpha: 0.75)),
        const SizedBox(height: 5),
        Text(
          label,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: _muted,
                fontSize: 9.5,
                height: 1.2,
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }
}

class _AppLogoBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: SplashScreen._teal,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: SplashScreen._teal.withValues(alpha: 0.35),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: const Stack(
        alignment: Alignment.center,
        children: [
          Icon(Icons.favorite_rounded, color: Colors.white, size: 22),
          Positioned(
            child: Icon(Icons.add_rounded, color: Colors.white, size: 12),
          ),
        ],
      ),
    );
  }
}
