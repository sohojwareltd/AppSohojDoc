import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'api/auth_repository.dart';
import 'app_colors.dart';
import 'auth_widgets.dart';
import 'login_screen.dart';
import 'responsive_layout.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({
    super.key,
    this.initialEmail = '',
    this.initialToken = '',
  });

  /// Email the reset was requested for (must match Laravel reset token).
  final String initialEmail;
  final String initialToken;

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  static const _heroAsset = 'assets/registerscreen/register_screen_image.png';

  final _email = TextEditingController();
  final _token = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  var _submitting = false;
  var _obscurePassword = true;
  var _obscureConfirm = true;

  static const _fieldIconColor = AppColors.muted;

  @override
  void initState() {
    super.initState();
    _email.text = widget.initialEmail;
    _token.text = widget.initialToken;
  }

  @override
  void dispose() {
    _email.dispose();
    _token.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _onUpdatePassword() async {
    if (_submitting) return;
    final em = _email.text.trim();
    final tok = _token.text.trim();
    final p1 = _password.text;
    final p2 = _confirm.text;
    if (em.isEmpty || tok.isEmpty || p1.length < 8 || p1 != p2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Fill email, token from email, and matching passwords.',
          ),
        ),
      );
      return;
    }
    setState(() => _submitting = true);
    try {
      await AuthRepository.instance.resetPassword(
        email: em,
        token: tok,
        password: p1,
        passwordConfirmation: p2,
      );
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil<void>(
        MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AuthRepository.instance.readableError(e))),
      );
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
                                  alignment: const Alignment(.15, -0.06),
                                  child: Image.asset(
                                    _heroAsset,
                                    fit: BoxFit.cover,
                                    alignment: const Alignment(.15, -0.04),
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
                                                      text: 'Set new\n',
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
                                                      text: 'Password',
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
                                                'Choose a strong password you have not used here before.',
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
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: SingleChildScrollView(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Text(
                                        'Update password',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleLarge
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
                                        dense: true,
                                        label: 'Email',
                                        controller: _email,
                                        hint: 'Account email',
                                        icon: Icons.mail_outline_rounded,
                                        prefixIconColor: _fieldIconColor
                                            .withValues(alpha: 0.88),
                                        keyboardType:
                                            TextInputType.emailAddress,
                                      ),
                                      const SizedBox(height: 8),
                                      AuthTextField(
                                        dense: true,
                                        label: 'Reset token',
                                        controller: _token,
                                        hint: 'Paste the token from your email',
                                        icon: Icons.vpn_key_outlined,
                                        prefixIconColor: _fieldIconColor
                                            .withValues(alpha: 0.88),
                                      ),
                                      const SizedBox(height: 8),
                                      AuthTextField(
                                        dense: true,
                                        label: 'New password',
                                        controller: _password,
                                        hint: 'Create a new password',
                                        icon: Icons.lock_outline_rounded,
                                        prefixIconColor: _fieldIconColor
                                            .withValues(alpha: 0.88),
                                        obscureText: _obscurePassword,
                                        suffix: IconButton(
                                          visualDensity: VisualDensity.compact,
                                          padding: EdgeInsets.zero,
                                          constraints: const BoxConstraints(
                                            minWidth: 40,
                                            minHeight: 40,
                                          ),
                                          onPressed: () => setState(
                                            () => _obscurePassword =
                                                !_obscurePassword,
                                          ),
                                          icon: Icon(
                                            _obscurePassword
                                                ? Icons.visibility_outlined
                                                : Icons.visibility_off_outlined,
                                            color: _fieldIconColor,
                                            size: 22,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'At least 8 characters · 1 uppercase · 1 number',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              color: AppColors.teal,
                                              fontWeight: FontWeight.w700,
                                              fontSize: 12.5,
                                              height: 1.35,
                                              letterSpacing: 0.02,
                                            ),
                                      ),
                                      const SizedBox(height: 8),
                                      AuthTextField(
                                        dense: true,
                                        label: 'Confirm password',
                                        controller: _confirm,
                                        hint: 'Re-enter your new password',
                                        icon: Icons.lock_outline_rounded,
                                        prefixIconColor: _fieldIconColor
                                            .withValues(alpha: 0.88),
                                        obscureText: _obscureConfirm,
                                        suffix: IconButton(
                                          visualDensity: VisualDensity.compact,
                                          padding: EdgeInsets.zero,
                                          constraints: const BoxConstraints(
                                            minWidth: 40,
                                            minHeight: 40,
                                          ),
                                          onPressed: () => setState(
                                            () => _obscureConfirm =
                                                !_obscureConfirm,
                                          ),
                                          icon: Icon(
                                            _obscureConfirm
                                                ? Icons.visibility_outlined
                                                : Icons.visibility_off_outlined,
                                            color: _fieldIconColor,
                                            size: 22,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 18),
                              AuthPrimaryButton(
                                label: _submitting
                                    ? 'Updating…'
                                    : 'Update password',
                                onPressed: _submitting
                                    ? null
                                    : _onUpdatePassword,
                                height: 52,
                                fontSize: 15.5,
                                cornerRadius: 15,
                                iconSize: 19,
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
