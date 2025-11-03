import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../utils/app_theme.dart';
import 'main_navigation.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Auto navigate after 3 seconds if user doesn't tap the button
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) {
        _navigateToMain();
      }
    });
  }

  void _navigateToMain() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const MainNavigation(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 600),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme
        .of(context)
        .brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.offWhite,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              const Spacer(flex: 2),

              // Logo and Icon
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: AppColors.primaryGreen,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryGreen.withAlpha(76),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.recycling,
                  size: 60,
                  color: AppColors.white,
                ),
              )
                  .animate()
                  .scale(delay: 200.ms, duration: 800.ms)
                  .shimmer(delay: 1000.ms, duration: 1000.ms),

              const SizedBox(height: 32),

              // App Name
              Text(
                'EcoDrop',
                style: Theme
                    .of(context)
                    .textTheme
                    .displayLarge
                    ?.copyWith(
                  color: AppColors.primaryGreen,
                  fontWeight: FontWeight.bold,
                ),
              )
                  .animate()
                  .fadeIn(delay: 400.ms, duration: 800.ms)
                  .slideY(begin: 0.3, end: 0),

              const SizedBox(height: 16),

              // Tagline
              Text(
                'Turn e-waste into eco-credits',
                style: Theme
                    .of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(
                  color: Theme
                      .of(context)
                      .textTheme
                      .bodyLarge
                      ?.color
                          ?.withAlpha(178),
                      fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              )
                  .animate()
                  .fadeIn(delay: 600.ms, duration: 800.ms)
                  .slideY(begin: 0.3, end: 0),

              const SizedBox(height: 24),

              // Secondary tagline
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.lightMint.withAlpha(isDark ? 25 : 76),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  'Recycle Smart. Earn Green.\nEcoDrop makes every device count.',
                  style: Theme
                      .of(context)
                      .textTheme
                      .bodyLarge
                      ?.copyWith(
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
              )
                  .animate()
                  .fadeIn(delay: 800.ms, duration: 800.ms)
                  .slideY(begin: 0.3, end: 0),

              const Spacer(flex: 2),

              // Start Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _navigateToMain,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.play_arrow, size: 24),
                      const SizedBox(width: 8),
                      Text(
                        'Start Recycling',
                        style: Theme
                            .of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(
                          color: AppColors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              )
                  .animate()
                  .fadeIn(delay: 1000.ms, duration: 800.ms)
                  .slideY(begin: 0.5, end: 0),

              const SizedBox(height: 32),

              // Features row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildFeatureItem(
                    icon: Icons.smartphone,
                    text: 'Scan Devices',
                    isDark: isDark,
                  ),
                  _buildFeatureItem(
                    icon: Icons.eco,
                    text: 'Earn Credits',
                    isDark: isDark,
                  ),
                  _buildFeatureItem(
                    icon: Icons.shopping_bag,
                    text: 'Redeem Rewards',
                    isDark: isDark,
                  ),
                ],
              )
                  .animate()
                  .fadeIn(delay: 1200.ms, duration: 800.ms)
                  .slideY(begin: 0.3, end: 0),

              const SizedBox(height: 24),

              // Developer Credits
              Column(
                children: [
                  Text(
                    'Developed by',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: isDark
                              ? AppColors.lightGrey.withAlpha(153)
                              : AppColors.darkGrey.withAlpha(153),
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'MOHAMMED ABDUL ADEEB & SHAIK CEZAN',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryGreen,
                          letterSpacing: 0.3,
                        ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ).animate().fadeIn(delay: 1400.ms, duration: 800.ms),

              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureItem({
    required IconData icon,
    required String text,
    required bool isDark,
  }) {
    return Column(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.primaryGreen.withAlpha(51)
                : AppColors.lightMint,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: AppColors.primaryGreen,
            size: 24,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          text,
          style: Theme
              .of(context)
              .textTheme
              .bodySmall
              ?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}