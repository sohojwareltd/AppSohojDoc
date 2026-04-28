import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'api/auth_repository.dart';
import 'app_colors.dart';
import 'auth_widgets.dart';
import 'login_screen.dart';
import 'responsive_layout.dart';

/// Email verification after sign-up. Push from your registration flow once the
/// backend sends a verification code or link.
class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key, required this.email});

  final String email;

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  static const _heroAsset = 'assets/registerscreen/register_screen_image.png';

  final _code = TextEditingController();
  var _resending = false;

  static const _fieldIconColor = AppColors.muted;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  String get _maskedEmail {
    final email = widget.email;
    final parts = email.split('@');
    if (parts.length != 2) return email;
    final local = parts[0];
    final domain = parts[1];
    if (local.length <= 2) return '$local***@$domain';
    return '${local.substring(0, 2)}${'*' * (local.length - 2).clamp(1, 6)}@$domain';
  }

  void _onVerify() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Open the verification link in your email. After verifying, log in again.',
        ),
      ),
    );
    Navigator.of(context).pushAndRemoveUntil<void>(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Future<void> _resend() async {
    if (_resending) return;
    setState(() => _resending = true);
    try {
      await AuthRepository.instance.resendVerificationEmail();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Verification email sent.')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AuthRepository.instance.readableError(e))),
      );
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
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
                  .clamp(210.0, 320.0)
                  .clamp(0.0, h * 0.45);
              final overlap = (h * 0.05).clamp(32.0, 64.0);
              final textMaxWidth = (shellWidth * 0.72).clamp(0.0, 380.0);
              final bottomInset = MediaQuery.paddingOf(context).bottom;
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
                            clipBehavior: Clip.hardEdge,
                            children: [
                              Positioned.fill(
                                child: Transform.scale(
                                  scale: 1.06,
                                  alignment: const Alignment(.12, -0.05),
                                  child: Image.asset(
                                    _heroAsset,
                                    fit: BoxFit.cover,
                                    alignment: const Alignment(.12, -0.03),
                                    filterQuality: FilterQuality.high,
                                  ),
                                ),
                              ),
                              Align(
                                alignment: Alignment.topLeft,
                                child: Padding(
                                  padding: EdgeInsets.fromLTRB(
                                    4,
                                    topInset + 2,
                                    20,
                                    12,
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
                                        child: ConstrainedBox(
                                          constraints: BoxConstraints(
                                            maxWidth: textMaxWidth,
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const MediCareLogoRow(),
                                              const SizedBox(height: 32),
                                              Text.rich(
                                                TextSpan(
                                                  children: [
                                                    TextSpan(
                                                      text: 'Verify your\n',
                                                      style: TextStyle(
                                                        fontSize: 28,
                                                        height: 1.02,
                                                        letterSpacing: -1.0,
                                                        fontWeight:
                                                            FontWeight.w900,
                                                        color: AppColors.navy,
                                                      ),
                                                    ),
                                                    TextSpan(
                                                      text: 'email',
                                                      style: TextStyle(
                                                        fontSize: 28,
                                                        height: 1.02,
                                                        letterSpacing: -0.65,
                                                        fontWeight:
                                                            FontWeight.w900,
                                                        color: AppColors.teal,
                                                        shadows: [
                                                          Shadow(
                                                            color: AppColors
                                                                .teal
                                                                .withValues(
                                                                  alpha: 0.22,
                                                                ),
                                                            blurRadius: 12,
                                                            offset:
                                                                const Offset(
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
                                                'Enter the code we sent to finish creating your account.',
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
                                                      fontWeight:
                                                          FontWeight.w600,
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
                            14 + bottomInset,
                          ),
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  'Almost there',
                                  style: Theme.of(context).textTheme.titleLarge
                                      ?.copyWith(
                                        color: AppColors.navy,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 28,
                                        height: 1.06,
                                        letterSpacing: -0.65,
                                      ),
                                ),
                                const SizedBox(height: 12),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.teal.withValues(
                                      alpha: 0.06,
                                    ),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: AppColors.teal.withValues(
                                        alpha: 0.16,
                                      ),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.forward_to_inbox_rounded,
                                        color: AppColors.teal.withValues(
                                          alpha: 0.88,
                                        ),
                                        size: 20,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          _maskedEmail,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.copyWith(
                                                color: AppColors.navy,
                                                fontWeight: FontWeight.w800,
                                                fontSize: 14,
                                                letterSpacing: -0.15,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 16),
                                AuthTextField(
                                  large: true,
                                  label: 'Verification code',
                                  controller: _code,
                                  hint: 'Enter the 6-digit code',
                                  icon: Icons.verified_user_outlined,
                                  prefixIconColor: _fieldIconColor.withValues(
                                    alpha: 0.88,
                                  ),
                                  keyboardType: TextInputType.number,
                                ),
                                const SizedBox(height: 18),
                                AuthPrimaryButton(
                                  label: 'Verify & continue',
                                  onPressed: _onVerify,
                                  height: 52,
                                  fontSize: 15.5,
                                  cornerRadius: 15,
                                  iconSize: 19,
                                ),
                                const SizedBox(height: 12),
                                Center(
                                  child: TextButton(
                                    onPressed: _resending ? null : _resend,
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
                                    child: Text(
                                      _resending ? 'Sending…' : 'Resend email',
                                    ),
                                  ),
                                ),
                              ],
                            ),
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
