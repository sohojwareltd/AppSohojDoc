import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'api/auth_repository.dart';
import 'app_colors.dart';
import 'auth_widgets.dart';
import 'responsive_layout.dart';
import 'reset_password_sent_screen.dart';
import 'verify_reset_code_screen.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  static const _heroAsset = 'assets/loginscreen/login_screen_image.png';

  final _email = TextEditingController();
  var _sending = false;

  static const _fieldIconColor = AppColors.muted;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _onSendResetLink() async {
    final email = _email.text.trim();
    if (email.isEmpty) return;
    setState(() => _sending = true);
    try {
      await AuthRepository.instance.forgotPassword(email);
      if (!mounted) return;
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => ResetPasswordSentScreen(email: email),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AuthRepository.instance.readableError(e))),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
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
              final heroHeight = (h * 0.36)
                  .clamp(220.0, 360.0)
                  .clamp(0.0, h * 0.48);
              final overlap = (h * 0.052).clamp(36.0, 68.0);
              final textMaxWidth = (shellWidth * 0.72).clamp(0.0, 380.0);
              final bottomInset = MediaQuery.paddingOf(context).bottom;
              final cardTopPad = 26.0 + overlap * 0.38;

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
                                  scale: 1.08,
                                  alignment: const Alignment(0.2, -0.06),
                                  child: Image.asset(
                                    _heroAsset,
                                    fit: BoxFit.cover,
                                    alignment: const Alignment(0.2, -0.04),
                                    filterQuality: FilterQuality.high,
                                  ),
                                ),
                              ),
                              Positioned.fill(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.centerLeft,
                                      end: Alignment.centerRight,
                                      colors: [
                                        Colors.white.withValues(alpha: 0.9),
                                        Colors.white.withValues(alpha: 0.35),
                                        Colors.white.withValues(alpha: 0.0),
                                      ],
                                      stops: const [0.0, 0.42, 1.0],
                                    ),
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
                                              const SizedBox(height: 40),
                                              Text.rich(
                                                TextSpan(
                                                  children: [
                                                    TextSpan(
                                                      text: 'Forgot\n',
                                                      style: TextStyle(
                                                        fontSize: 32,
                                                        height: 1.02,
                                                        letterSpacing: -1.25,
                                                        fontWeight:
                                                            FontWeight.w900,
                                                        color: AppColors.navy,
                                                      ),
                                                    ),
                                                    TextSpan(
                                                      text: 'Password?',
                                                      style: TextStyle(
                                                        fontSize: 32,
                                                        height: 1.02,
                                                        letterSpacing: -0.85,
                                                        fontWeight:
                                                            FontWeight.w900,
                                                        color: AppColors.teal,
                                                        shadows: [
                                                          Shadow(
                                                            color: AppColors
                                                                .teal
                                                                .withValues(
                                                                  alpha: 0.24,
                                                                ),
                                                            blurRadius: 14,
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
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              const SizedBox(height: 8),
                                              Text(
                                                'No worries — we will email you reset instructions.',
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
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
                                                      letterSpacing: 0.01,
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
                                  'Recover account',
                                  style: Theme.of(context).textTheme.titleLarge
                                      ?.copyWith(
                                        color: AppColors.navy,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 28,
                                        height: 1.06,
                                        letterSpacing: -0.65,
                                      ),
                                ),
                                const SizedBox(height: 16),
                                AuthTextField(
                                  large: true,
                                  label: 'Email Address',
                                  controller: _email,
                                  hint: 'Enter your account email',
                                  icon: Icons.mail_outline_rounded,
                                  prefixIconColor: _fieldIconColor.withValues(
                                    alpha: 0.88,
                                  ),
                                  keyboardType: TextInputType.emailAddress,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'If an account exists for this address, you will receive a secure link shortly.',
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: AppColors.muted.withValues(
                                          alpha: 0.9,
                                        ),
                                        fontSize: 12.5,
                                        height: 1.45,
                                        fontWeight: FontWeight.w500,
                                      ),
                                ),
                                const SizedBox(height: 18),
                                AuthPrimaryButton(
                                  label: _sending
                                      ? 'Sending…'
                                      : 'Send reset link',
                                  onPressed: _sending ? null : _onSendResetLink,
                                  height: 52,
                                  fontSize: 15.5,
                                  cornerRadius: 15,
                                  iconSize: 19,
                                ),
                                const SizedBox(height: 12),
                                Center(
                                  child: TextButton(
                                    onPressed: () {
                                      Navigator.of(context).push<void>(
                                        MaterialPageRoute<void>(
                                          builder: (_) => VerifyResetCodeScreen(
                                            accountEmail: _email.text.trim(),
                                          ),
                                        ),
                                      );
                                    },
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
                                    child: const Text(
                                      'I already have a reset code',
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Center(
                                  child: Text.rich(
                                    TextSpan(
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            color: AppColors.muted,
                                            fontSize: 14,
                                            height: 1.35,
                                            letterSpacing: 0.01,
                                          ),
                                      children: [
                                        const TextSpan(
                                          text: 'Remember your password? ',
                                        ),
                                        WidgetSpan(
                                          alignment:
                                              PlaceholderAlignment.baseline,
                                          baseline: TextBaseline.alphabetic,
                                          child: GestureDetector(
                                            onTap: () => Navigator.of(
                                              context,
                                            ).maybePop(),
                                            child: Text(
                                              'Log In',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium
                                                  ?.copyWith(
                                                    color: AppColors.teal,
                                                    fontWeight: FontWeight.w800,
                                                    fontSize: 14,
                                                    decoration: TextDecoration
                                                        .underline,
                                                    decorationColor:
                                                        AppColors.teal,
                                                  ),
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
