import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';
import 'auth_widgets.dart';
import 'login_screen.dart';
import 'reset_password_screen.dart';
import 'responsive_layout.dart';

/// Shown after the user requests a password reset email.
class ResetPasswordSentScreen extends StatelessWidget {
  const ResetPasswordSentScreen({super.key, required this.email});

  final String email;

  String get _maskedEmail {
    final parts = email.split('@');
    if (parts.length != 2) return email;
    final local = parts[0];
    final domain = parts[1];
    if (local.length <= 2) return '$local***@$domain';
    return '${local.substring(0, 2)}${'*' * (local.length - 2).clamp(1, 6)}@$domain';
  }

  void _backToLogin(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil<void>(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarDividerColor: Colors.transparent,
        systemStatusBarContrastEnforced: false,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          top: false,
          bottom: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final shellWidth = ResponsiveLayout.maxContentWidth(
                context,
              ).clamp(0.0, constraints.maxWidth);
              final h = constraints.maxHeight;
              final heroHeight = (h * 0.34)
                  .clamp(200.0, 320.0)
                  .clamp(0.0, h * 0.44);
              final overlap = (h * 0.05).clamp(32.0, 64.0);
              final cardTopPad = 24.0 + overlap * 0.35;

              return Align(
                alignment: Alignment.topCenter,
                child: SizedBox(
                  width: shellWidth,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        height: heroHeight,
                        child: ClipRect(
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      const Color(0xFFE8F8F6),
                                      AppColors.teal.withValues(alpha: 0.12),
                                      Colors.white,
                                    ],
                                    stops: const [0.0, 0.55, 1.0],
                                  ),
                                ),
                              ),
                              Positioned(
                                right: -24,
                                top: h * 0.06,
                                child: Icon(
                                  Icons.mark_email_unread_rounded,
                                  size: 120,
                                  color: AppColors.teal.withValues(alpha: 0.08),
                                ),
                              ),
                              Align(
                                alignment: Alignment.topLeft,
                                child: Padding(
                                  padding: EdgeInsets.fromLTRB(
                                    4,
                                    topInset + 2,
                                    20,
                                    16,
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      IconButton(
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(
                                          minWidth: 40,
                                          minHeight: 36,
                                        ),
                                        onPressed: () =>
                                            Navigator.of(context).maybePop(),
                                        icon: Icon(
                                          Icons.arrow_back_ios_new_rounded,
                                          color: AppColors.navy.withValues(
                                            alpha: 0.88,
                                          ),
                                          size: 19,
                                        ),
                                      ),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const MediCareLogoRow(),
                                            const SizedBox(height: 36),
                                            Text.rich(
                                              TextSpan(
                                                children: [
                                                  TextSpan(
                                                    text: 'Check your\n',
                                                    style: TextStyle(
                                                      fontSize: 30,
                                                      height: 1.02,
                                                      letterSpacing: -1.1,
                                                      fontWeight:
                                                          FontWeight.w900,
                                                      color: AppColors.navy,
                                                    ),
                                                  ),
                                                  TextSpan(
                                                    text: 'inbox',
                                                    style: TextStyle(
                                                      fontSize: 30,
                                                      height: 1.02,
                                                      letterSpacing: -0.75,
                                                      fontWeight:
                                                          FontWeight.w900,
                                                      color: AppColors.teal,
                                                      shadows: [
                                                        Shadow(
                                                          color: AppColors.teal
                                                              .withValues(
                                                                alpha: 0.22,
                                                              ),
                                                          blurRadius: 12,
                                                          offset: const Offset(
                                                            0,
                                                            1.5,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            Text(
                                              'We sent reset instructions to your email.',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall
                                                  ?.copyWith(
                                                    color: AppColors.muted
                                                        .withValues(
                                                          alpha: 0.94,
                                                        ),
                                                    fontSize: 13,
                                                    height: 1.42,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        top: heroHeight - overlap,
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: AuthFormPanel(
                          cornerRadius: 36,
                          elevatedShadow: true,
                          contentPadding: EdgeInsets.fromLTRB(
                            24,
                            cardTopPad,
                            24,
                            18 + bottomInset,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 14,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.teal.withValues(alpha: 0.06),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: AppColors.teal.withValues(
                                      alpha: 0.18,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(
                                      Icons.alternate_email_rounded,
                                      color: AppColors.teal.withValues(
                                        alpha: 0.9,
                                      ),
                                      size: 22,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Sent to',
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelSmall
                                                ?.copyWith(
                                                  color: AppColors.muted,
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 11,
                                                  letterSpacing: 0.04,
                                                ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            _maskedEmail,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium
                                                ?.copyWith(
                                                  color: AppColors.navy,
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 15,
                                                  letterSpacing: -0.2,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 18),
                              Text(
                                'Open the email on this device and follow the link, or enter the reset code on the next screen if your care team provided one.',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: AppColors.muted.withValues(
                                        alpha: 0.92,
                                      ),
                                      fontSize: 13,
                                      height: 1.48,
                                      fontWeight: FontWeight.w500,
                                    ),
                              ),
                              const Spacer(),
                              AuthPrimaryButton(
                                label: 'Enter token from email',
                                onPressed: () {
                                  Navigator.of(context).push<void>(
                                    MaterialPageRoute<void>(
                                      builder: (_) => ResetPasswordScreen(
                                        initialEmail: email,
                                      ),
                                    ),
                                  );
                                },
                                height: 52,
                                fontSize: 15.5,
                                cornerRadius: 15,
                                iconSize: 19,
                              ),
                              const SizedBox(height: 10),
                              AuthPrimaryButton(
                                label: 'Back to Log In',
                                onPressed: () => _backToLogin(context),
                                height: 52,
                                fontSize: 15.5,
                                cornerRadius: 15,
                                iconSize: 19,
                              ),
                              const SizedBox(height: 10),
                              Center(
                                child: TextButton(
                                  onPressed: () =>
                                      Navigator.of(context).maybePop(),
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppColors.teal,
                                    textStyle: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13.5,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 4,
                                      horizontal: 8,
                                    ),
                                    minimumSize: Size.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: const Text('Use a different email'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
