import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';
import 'auth_widgets.dart';
import 'reset_password_screen.dart';
import 'responsive_layout.dart';

class VerifyResetCodeScreen extends StatefulWidget {
  const VerifyResetCodeScreen({super.key, this.accountEmail = ''});

  final String accountEmail;

  @override
  State<VerifyResetCodeScreen> createState() => _VerifyResetCodeScreenState();
}

class _VerifyResetCodeScreenState extends State<VerifyResetCodeScreen> {
  static const _heroAsset = 'assets/loginscreen/login_screen_image.png';

  final _code = TextEditingController();

  static const _fieldIconColor = AppColors.muted;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _onContinue() {
    if (_code.text.trim().isEmpty) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ResetPasswordScreen(
          initialEmail: widget.accountEmail,
          initialToken: _code.text.trim(),
        ),
      ),
    );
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
              final heroHeight = (h * 0.32)
                  .clamp(200.0, 300.0)
                  .clamp(0.0, h * 0.42);
              final overlap = (h * 0.048).clamp(32.0, 60.0);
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
                                  alignment: const Alignment(0.1, -0.05),
                                  child: Image.asset(
                                    _heroAsset,
                                    fit: BoxFit.cover,
                                    alignment: const Alignment(0.1, -0.03),
                                    filterQuality: FilterQuality.high,
                                  ),
                                ),
                              ),
                              Positioned.fill(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        Colors.white.withValues(alpha: 0.88),
                                        Colors.white.withValues(alpha: 0.25),
                                        Colors.white.withValues(alpha: 0.0),
                                      ],
                                      stops: const [0.0, 0.45, 1.0],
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
                                                      text: 'Reset\n',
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
                                                      text: 'code',
                                                      style: TextStyle(
                                                        fontSize: 30,
                                                        height: 1.02,
                                                        letterSpacing: -0.75,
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
                                                'Paste the code from your email to continue.',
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
                                  'Verification',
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
                                  label: 'Reset code',
                                  controller: _code,
                                  hint: 'Enter the code from your email',
                                  icon: Icons.pin_outlined,
                                  prefixIconColor: _fieldIconColor.withValues(
                                    alpha: 0.88,
                                  ),
                                  keyboardType: TextInputType.text,
                                ),
                                const SizedBox(height: 18),
                                AuthPrimaryButton(
                                  label: 'Continue',
                                  onPressed: _onContinue,
                                  height: 52,
                                  fontSize: 15.5,
                                  cornerRadius: 15,
                                  iconSize: 19,
                                ),
                                const SizedBox(height: 12),
                                Center(
                                  child: TextButton(
                                    onPressed: () {},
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
                                    child: const Text('Resend code'),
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
