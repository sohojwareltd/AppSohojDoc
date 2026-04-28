import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'api/api_errors.dart';
import 'api/auth_repository.dart';
import 'app_colors.dart';
import 'auth_widgets.dart';
import 'login_screen.dart';
import 'main_shell.dart';
import 'responsive_layout.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  static const _heroAsset = 'assets/registerscreen/register_screen_image.png';

  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  var _obscurePassword = true;
  var _obscureConfirm = true;
  var _agreed = true;
  var _submitting = false;

  Future<void> _register() async {
    if (_submitting || !_agreed) return;
    final name = _name.text.trim();
    final email = _email.text.trim();
    final phone = _phone.text.trim();
    final pass = _password.text;
    final confirm = _confirm.text;
    if (name.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Enter your full name.')));
      return;
    }
    if (email.isEmpty && phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter an email address or phone number.'),
        ),
      );
      return;
    }
    if (pass.length < 8 || pass != confirm) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Passwords must match and meet the rules.'),
        ),
      );
      return;
    }
    setState(() => _submitting = true);
    try {
      final user = await AuthRepository.instance.register(
        name: name,
        email: email.isEmpty ? null : email,
        phone: phone.isEmpty ? null : phone,
        password: pass,
        passwordConfirmation: confirm,
      );
      if (!mounted) return;
      final displayName = user['name'] as String? ?? name;
      Navigator.of(context).pushAndRemoveUntil<void>(
        MaterialPageRoute<void>(
          builder: (_) => MainShell(userName: displayName),
        ),
        (route) => false,
      );
    } catch (e, st) {
      logApiFailure('register', e, st);
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AuthRepository.instance.readableError(e))),
      );
    }
  }

  static const _fieldIconColor = AppColors.muted;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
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
                                                      text: 'Create\n',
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
                                                      text: 'Account',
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
                                                'Join MediCare — better health starts here.',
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
                                child: LayoutBuilder(
                                  builder: (context, panelConstraints) {
                                    return SingleChildScrollView(
                                      physics: const ClampingScrollPhysics(),
                                      keyboardDismissBehavior:
                                          ScrollViewKeyboardDismissBehavior
                                              .onDrag,
                                      child: ConstrainedBox(
                                        constraints: BoxConstraints(
                                          minHeight: panelConstraints.maxHeight,
                                          maxWidth: panelConstraints.maxWidth,
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              'Sign up',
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
                                              label: 'Full Name',
                                              controller: _name,
                                              hint: 'Enter your full name',
                                              icon:
                                                  Icons.person_outline_rounded,
                                              prefixIconColor: _fieldIconColor
                                                  .withValues(alpha: 0.88),
                                              keyboardType: TextInputType.name,
                                            ),
                                            const SizedBox(height: 8),
                                            AuthTextField(
                                              dense: true,
                                              label: 'Email Address',
                                              controller: _email,
                                              hint: 'Enter your email',
                                              icon: Icons.mail_outline_rounded,
                                              prefixIconColor: _fieldIconColor
                                                  .withValues(alpha: 0.88),
                                              keyboardType:
                                                  TextInputType.emailAddress,
                                            ),
                                            const SizedBox(height: 8),
                                            AuthTextField(
                                              dense: true,
                                              label: 'Phone Number',
                                              controller: _phone,
                                              hint: 'Enter your phone number',
                                              icon: Icons.phone_iphone_rounded,
                                              prefixIconColor: _fieldIconColor
                                                  .withValues(alpha: 0.88),
                                              keyboardType: TextInputType.phone,
                                            ),
                                            const SizedBox(height: 8),
                                            AuthTextField(
                                              dense: true,
                                              label: 'Password',
                                              controller: _password,
                                              hint: 'Create a password',
                                              icon: Icons.lock_outline_rounded,
                                              prefixIconColor: _fieldIconColor
                                                  .withValues(alpha: 0.88),
                                              obscureText: _obscurePassword,
                                              suffix: IconButton(
                                                visualDensity:
                                                    VisualDensity.compact,
                                                padding: EdgeInsets.zero,
                                                constraints:
                                                    const BoxConstraints(
                                                      minWidth: 40,
                                                      minHeight: 40,
                                                    ),
                                                onPressed: () => setState(
                                                  () => _obscurePassword =
                                                      !_obscurePassword,
                                                ),
                                                icon: Icon(
                                                  _obscurePassword
                                                      ? Icons
                                                            .visibility_outlined
                                                      : Icons
                                                            .visibility_off_outlined,
                                                  color: _fieldIconColor,
                                                  size: 22,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            const _PasswordRules(compact: true),
                                            const SizedBox(height: 8),
                                            AuthTextField(
                                              dense: true,
                                              label: 'Confirm Password',
                                              controller: _confirm,
                                              hint: 'Confirm your password',
                                              icon: Icons.lock_outline_rounded,
                                              prefixIconColor: _fieldIconColor
                                                  .withValues(alpha: 0.88),
                                              obscureText: _obscureConfirm,
                                              suffix: IconButton(
                                                visualDensity:
                                                    VisualDensity.compact,
                                                padding: EdgeInsets.zero,
                                                constraints:
                                                    const BoxConstraints(
                                                      minWidth: 40,
                                                      minHeight: 40,
                                                    ),
                                                onPressed: () => setState(
                                                  () => _obscureConfirm =
                                                      !_obscureConfirm,
                                                ),
                                                icon: Icon(
                                                  _obscureConfirm
                                                      ? Icons
                                                            .visibility_outlined
                                                      : Icons
                                                            .visibility_off_outlined,
                                                  color: _fieldIconColor,
                                                  size: 22,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 10),
                                            Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                SizedBox(
                                                  width: 26,
                                                  height: 26,
                                                  child: Checkbox(
                                                    materialTapTargetSize:
                                                        MaterialTapTargetSize
                                                            .shrinkWrap,
                                                    value: _agreed,
                                                    onChanged: (v) => setState(
                                                      () =>
                                                          _agreed = v ?? false,
                                                    ),
                                                    side: const BorderSide(
                                                      color:
                                                          AppColors.fieldBorder,
                                                      width: 1.4,
                                                    ),
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            5,
                                                          ),
                                                    ),
                                                    fillColor:
                                                        WidgetStateProperty.resolveWith(
                                                          (states) {
                                                            if (states.contains(
                                                              WidgetState
                                                                  .selected,
                                                            )) {
                                                              return AppColors
                                                                  .teal;
                                                            }
                                                            return Colors.white;
                                                          },
                                                        ),
                                                    checkColor: Colors.white,
                                                  ),
                                                ),
                                                const SizedBox(width: 4),
                                                Expanded(
                                                  child: Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                          top: 1,
                                                        ),
                                                    child: Wrap(
                                                      crossAxisAlignment:
                                                          WrapCrossAlignment
                                                              .center,
                                                      spacing: 0,
                                                      runSpacing: 2,
                                                      children: [
                                                        Text(
                                                          'I agree to the ',
                                                          style: Theme.of(context)
                                                              .textTheme
                                                              .bodySmall
                                                              ?.copyWith(
                                                                color: AppColors
                                                                    .muted,
                                                                fontSize: 12.5,
                                                                height: 1.35,
                                                                letterSpacing:
                                                                    0.01,
                                                              ),
                                                        ),
                                                        GestureDetector(
                                                          onTap: () {},
                                                          child: Text(
                                                            'Terms of Service',
                                                            style: Theme.of(context)
                                                                .textTheme
                                                                .bodySmall
                                                                ?.copyWith(
                                                                  color:
                                                                      AppColors
                                                                          .teal,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w800,
                                                                  fontSize:
                                                                      12.5,
                                                                  height: 1.35,
                                                                  decoration:
                                                                      TextDecoration
                                                                          .underline,
                                                                  decorationColor:
                                                                      AppColors
                                                                          .teal,
                                                                ),
                                                          ),
                                                        ),
                                                        Text(
                                                          ' and ',
                                                          style: Theme.of(context)
                                                              .textTheme
                                                              .bodySmall
                                                              ?.copyWith(
                                                                color: AppColors
                                                                    .muted,
                                                                fontSize: 12.5,
                                                                height: 1.35,
                                                              ),
                                                        ),
                                                        GestureDetector(
                                                          onTap: () {},
                                                          child: Text(
                                                            'Privacy Policy',
                                                            style: Theme.of(context)
                                                                .textTheme
                                                                .bodySmall
                                                                ?.copyWith(
                                                                  color:
                                                                      AppColors
                                                                          .teal,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w800,
                                                                  fontSize:
                                                                      12.5,
                                                                  height: 1.35,
                                                                  decoration:
                                                                      TextDecoration
                                                                          .underline,
                                                                  decorationColor:
                                                                      AppColors
                                                                          .teal,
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
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: 18),
                              AuthPrimaryButton(
                                label: _submitting
                                    ? 'Creating account…'
                                    : 'Create Account',
                                onPressed: (_agreed && !_submitting)
                                    ? _register
                                    : null,
                                height: 52,
                                fontSize: 15.5,
                                cornerRadius: 15,
                                iconSize: 19,
                              ),
                              const SizedBox(height: 12),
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
                                        text: 'Already have an account? ',
                                      ),
                                      WidgetSpan(
                                        alignment:
                                            PlaceholderAlignment.baseline,
                                        baseline: TextBaseline.alphabetic,
                                        child: GestureDetector(
                                          onTap: () {
                                            Navigator.of(
                                              context,
                                            ).pushReplacement(
                                              MaterialPageRoute<void>(
                                                builder: (_) =>
                                                    const LoginScreen(),
                                              ),
                                            );
                                          },
                                          child: Text(
                                            'Log In',
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium
                                                ?.copyWith(
                                                  color: AppColors.teal,
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 14,
                                                  decoration:
                                                      TextDecoration.underline,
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

class _PasswordRules extends StatelessWidget {
  const _PasswordRules({this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    const rules = ['At least 8 characters', '1 uppercase', '1 number'];
    if (compact) {
      return Text(
        rules.join(' · '),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: AppColors.teal,
          fontWeight: FontWeight.w700,
          fontSize: 12.5,
          height: 1.35,
          letterSpacing: 0.02,
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final r in rules)
          Padding(
            padding: const EdgeInsets.only(bottom: 5),
            child: Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  margin: const EdgeInsets.only(right: 10, top: 1),
                  decoration: const BoxDecoration(
                    color: AppColors.teal,
                    shape: BoxShape.circle,
                  ),
                ),
                Expanded(
                  child: Text(
                    r,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.teal,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      height: 1.2,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
