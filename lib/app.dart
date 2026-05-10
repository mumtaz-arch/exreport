import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/scan_screen.dart';
import 'screens/export_screen.dart';
import 'screens/settings_screen.dart';

class ExReportApp extends StatelessWidget {
  const ExReportApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ExReport',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: '/',
      routes: {
        '/': (_) => const LoginScreen(),
        '/home': (_) => const HomeScreen(),
        '/scan': (_) => const ScanScreen(),
        '/export': (_) => const ExportScreen(),
        '/settings': (_) => const SettingsScreen(),
      },
    );
  }
}
