import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'api/auth_repository.dart';
import 'app_colors.dart';
import 'auth_widgets.dart';
import 'forgot_password_screen.dart';
import 'main_shell.dart';
import 'register_screen.dart';
import 'responsive_layout.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const _loginHeroAsset = 'assets/loginscreen/login_screen_image.png';

  final _email = TextEditingController();
  final _password = TextEditingController();

  var _obscurePassword = true;
  var _submitting = false;

  Future<void> _login() async {
    if (_submitting) return;
    final username = _email.text.trim();
    final password = _password.text;
    if (username.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter your email or username and password.'),
        ),
      );
      return;
    }
    setState(() => _submitting = true);
    try {
      final user = await AuthRepository.instance.login(
        username: username,
        password: password,
      );
      if (!mounted) return;
      final name = user['name'] as String? ?? 'Patient';
      Navigator.of(context).pushAndRemoveUntil<void>(
        MaterialPageRoute<void>(builder: (_) => MainShell(userName: name)),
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
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  static const _fieldIconColor = AppColors.muted;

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
              // Hero fills the upper area; the form card overlaps upward by [overlap].
              final heroHeight = (h * 0.52)
                  .clamp(280.0, 480.0)
                  .clamp(0.0, h * 0.62);
              final overlap = (h * 0.056).clamp(40.0, 72.0);
              final textMaxWidth = (shellWidth * 0.62).clamp(0.0, 360.0);
              final bottomInset = MediaQuery.paddingOf(context).bottom;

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
                                  scale: 1.14,
                                  alignment: const Alignment(0.48, -0.1),
                                  child: Image.asset(
                                    _loginHeroAsset,
                                    fit: BoxFit.cover,
                                    alignment: const Alignment(0.28, -0.06),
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
                                        Colors.white.withValues(alpha: 0.92),
                                        Colors.white.withValues(alpha: 0.38),
                                        Colors.white.withValues(alpha: 0.0),
                                      ],
                                      stops: const [0.0, 0.38, 1.0],
                                    ),
                                  ),
                                ),
                              ),
                              Align(
                                alignment: Alignment.topLeft,
                                child: SingleChildScrollView(
                                  padding: EdgeInsets.fromLTRB(
                                    20,
                                    topInset + 6,
                                    12,
                                    14,
                                  ),
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(
                                      maxWidth: textMaxWidth,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const MediCareLogoRow(),
                                        const SizedBox(height: 68),
                                        Text.rich(
                                          TextSpan(
                                            children: [
                                              TextSpan(
                                                text: 'Welcome\n',
                                                style: TextStyle(
                                                  fontSize: 46,
                                                  height: 0.98,
                                                  letterSpacing: -2.0,
                                                  fontWeight: FontWeight.w900,
                                                  color: AppColors.navy,
                                                ),
                                              ),
                                              TextSpan(
                                                text: 'Back!',
                                                style: TextStyle(
                                                  fontSize: 46,
                                                  height: 0.98,
                                                  letterSpacing: -1.4,
                                                  fontWeight: FontWeight.w900,
                                                  color: AppColors.teal,
                                                  shadows: [
                                                    Shadow(
                                                      color: AppColors.teal
                                                          .withValues(
                                                            alpha: 0.28,
                                                          ),
                                                      blurRadius: 18,
                                                      offset: const Offset(
                                                        0,
                                                        2,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 14),
                                        Text.rich(
                                          TextSpan(
                                            style: TextStyle(
                                              fontSize: 15,
                                              height: 1.52,
                                              letterSpacing: 0.02,
                                              color: AppColors.muted.withValues(
                                                alpha: 0.92,
                                              ),
                                              fontWeight: FontWeight.w500,
                                            ),
                                            children: [
                                              const TextSpan(
                                                text: 'Jump back in — ',
                                              ),
                                              TextSpan(
                                                text: 'book visits',
                                                style: TextStyle(
                                                  color: AppColors.teal,
                                                  fontWeight: FontWeight.w800,
                                                  letterSpacing: -0.1,
                                                ),
                                              ),
                                              const TextSpan(
                                                text:
                                                    ', see your care team, and stay on top of ',
                                              ),
                                              TextSpan(
                                                text: 'your health',
                                                style: TextStyle(
                                                  color: AppColors.navy
                                                      .withValues(alpha: 0.72),
                                                  fontWeight: FontWeight.w800,
                                                  letterSpacing: -0.15,
                                                ),
                                              ),
                                              const TextSpan(text: '.'),
                                            ],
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
                            20 + overlap * 0.35,
                            24,
                            18 + bottomInset,
                          ),
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  'Log In',
                                  style: Theme.of(context).textTheme.titleLarge
                                      ?.copyWith(
                                        color: AppColors.navy,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 28,
                                        height: 1.05,
                                        letterSpacing: -0.6,
                                      ),
                                ),
                                const SizedBox(height: 20),
                                AuthTextField(
                                  large: true,
                                  label: 'Email / Phone / Username',
                                  controller: _email,
                                  hint: 'Enter your login identifier',
                                  icon: Icons.mail_outline_rounded,
                                  prefixIconColor: _fieldIconColor.withValues(
                                    alpha: 0.88,
                                  ),
                                  keyboardType: TextInputType.text,
                                ),
                                const SizedBox(height: 16),
                                AuthTextField(
                                  large: true,
                                  label: 'Password',
                                  controller: _password,
                                  hint: 'Enter your password',
                                  icon: Icons.lock_outline_rounded,
                                  prefixIconColor: _fieldIconColor.withValues(
                                    alpha: 0.88,
                                  ),
                                  obscureText: _obscurePassword,
                                  suffix: IconButton(
                                    onPressed: () => setState(
                                      () =>
                                          _obscurePassword = !_obscurePassword,
                                    ),
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                      color: _fieldIconColor,
                                      size: 24,
                                    ),
                                  ),
                                ),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton(
                                    onPressed: () {
                                      Navigator.of(context).push<void>(
                                        MaterialPageRoute<void>(
                                          builder: (_) =>
                                              const ForgotPasswordScreen(),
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
                                        horizontal: 4,
                                      ),
                                      minimumSize: Size.zero,
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    child: const Text('Forgot Password?'),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                AuthPrimaryButton(
                                  label: _submitting ? 'Signing in…' : 'Log In',
                                  onPressed: _submitting ? null : _login,
                                  height: 58,
                                  fontSize: 16.5,
                                  cornerRadius: 16,
                                  iconSize: 20,
                                ),
                                const SizedBox(height: 16),
                                Center(
                                  child: Text.rich(
                                    TextSpan(
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            color: AppColors.muted,
                                            fontSize: 14,
                                          ),
                                      children: [
                                        const TextSpan(
                                          text: "Don't have an account? ",
                                        ),
                                        WidgetSpan(
                                          alignment:
                                              PlaceholderAlignment.baseline,
                                          baseline: TextBaseline.alphabetic,
                                          child: GestureDetector(
                                            onTap: () {
                                              Navigator.of(context).push(
                                                MaterialPageRoute<void>(
                                                  builder: (_) =>
                                                      const RegisterScreen(),
                                                ),
                                              );
                                            },
                                            child: Text(
                                              'Create Account',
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
