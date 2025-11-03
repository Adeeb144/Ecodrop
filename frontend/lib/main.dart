import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'utils/app_theme.dart';
import 'services/credit_service.dart';
import 'services/achievement_service.dart';
import 'services/theme_service.dart';
import 'services/transaction_service.dart';
import 'services/auto_refresh_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SharedPreferences.getInstance();
  await CreditService.init();
  await AchievementService.init();
  await ThemeService.init();
  await TransactionService.init();
  runApp(const EcoDropApp());
}

class EcoDropApp extends StatefulWidget {
  const EcoDropApp({super.key});

  @override
  State<EcoDropApp> createState() => _EcoDropAppState();
}

class _EcoDropAppState extends State<EcoDropApp> {
  final ThemeService _themeService = ThemeService();
  final AutoRefreshService _autoRefreshService = AutoRefreshService();

  @override
  void initState() {
    super.initState();
    _themeService.loadTheme();
    _autoRefreshService.startAutoRefresh();
  }

  @override
  void dispose() {
    _autoRefreshService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _themeService,
      builder: (context, child) {
        return MaterialApp(
          title: 'EcoDrop',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: _themeService.themeMode,
          home: TransactionService.isLoggedIn()
              ? const SplashScreen()
              : const LoginScreen(),
        );
      },
    );
  }
}