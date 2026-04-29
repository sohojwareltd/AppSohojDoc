import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_fonts/google_fonts.dart';

import 'api/auth_repository.dart';
import 'main_shell.dart';
import 'splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  Widget home = const SplashScreen();
  try {
    if (await AuthRepository.instance.validateSession()) {
      final u = await AuthRepository.instance.me();
      final name = u['name'] as String? ?? 'Patient';
      home = MainShell(userName: name);
    }
  } catch (_) {
    // stay on splash
  }
  runApp(MyApp(home: home));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.home});

  final Widget home;

  @override
  Widget build(BuildContext context) {
    final banglaTextTheme = GoogleFonts.hindSiliguriTextTheme();
    return MaterialApp(
      title: 'MediCare',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00B5A8)),
        scaffoldBackgroundColor: Colors.white,
        textTheme: banglaTextTheme,
        primaryTextTheme: banglaTextTheme,
        useMaterial3: true,
      ),
      home: home,
    );
  }
}
