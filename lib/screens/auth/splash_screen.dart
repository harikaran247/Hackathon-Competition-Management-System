import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../../services/prefs_service.dart';
import '../../screens/no_internet_screen.dart';
import '../../theme/app_theme.dart';
import '../../routes/app_routes.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    await PrefsService.init();

    final connectivityResult = await Connectivity().checkConnectivity();
    final hasConnection = !connectivityResult.contains(ConnectivityResult.none);

    if (!hasConnection) {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(onRetry: _initializeApp),
          ),
        );
      }
      return;
    }

    await Future.delayed(const Duration(milliseconds: 1800));

    if (mounted) {
      if (PrefsService.isLoggedIn) {
        final role = PrefsService.role;
        if (role == 'admin') {
          Navigator.pushReplacementNamed(context, AppRoutes.adminDashboard);
        } else {
          Navigator.pushReplacementNamed(context, AppRoutes.studentDashboard);
        }
      } else {
        Navigator.pushReplacementNamed(context, AppRoutes.login);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primaryLight,
                      Colors.white,
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.primaryPurple.withValues(alpha: 0.35),
                            blurRadius: 30,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.code_rounded,
                          color: Colors.white, size: 52),
                    )
                        .animate()
                        .fadeIn(duration: 600.ms)
                        .scale(begin: const Offset(0.5, 0.5)),
                    const SizedBox(height: 32),
                    const Text(
                      'HackHub',
                      style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 38,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0,
                      ),
                    ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.3),
                    const SizedBox(height: 8),
                    const Text(
                      'Hackathon & Competition Platform',
                      style: TextStyle(
                          color: AppTheme.textSecondary, fontSize: 15),
                    ).animate().fadeIn(delay: 500.ms),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Column(
                children: [
                  // Illustration area
                  Expanded(
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _featureChip(Icons.rocket_launch_rounded,
                              'Hackathons', AppTheme.primaryPurple),
                          const SizedBox(width: 12),
                          _featureChip(Icons.emoji_events_rounded,
                              'Compete', AppTheme.warning),
                          const SizedBox(width: 12),
                          _featureChip(
                              Icons.group_rounded, 'Teams', AppTheme.info),
                        ],
                      ).animate().fadeIn(delay: 700.ms).slideY(begin: 0.2),
                    ),
                  ),
                  const SizedBox(
                    width: 36,
                    height: 36,
                    child: CircularProgressIndicator(
                      color: AppTheme.primaryPurple,
                      strokeWidth: 2.5,
                    ),
                  ).animate().fadeIn(delay: 1000.ms),
                  const SizedBox(height: 12),
                  const Text(
                    'Getting things ready...',
                    style:
                        TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                  ).animate().fadeIn(delay: 1100.ms),
                  const SizedBox(height: 36),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _featureChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 4),
          Text(label,
              style: TextStyle(
                  color: color, fontSize: 11, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
