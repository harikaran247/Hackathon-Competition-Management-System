import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../services/auth_service.dart';
import '../../services/prefs_service.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_theme.dart';

class AdminProfileScreen extends StatelessWidget {
  const AdminProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final name = PrefsService.name.isNotEmpty ? PrefsService.name : 'Admin';
    final email =
        PrefsService.email.isNotEmpty ? PrefsService.email : 'admin@hack.in';

    return Scaffold(
      backgroundColor: AppColors.bgLight,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            children: [
              // ── Profile card ────────────────────────────────────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryPurple.withValues(alpha: 0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 36,
                      backgroundColor: Colors.white.withValues(alpha: 0.25),
                      child: Text(
                        name.isNotEmpty ? name[0].toUpperCase() : 'A',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 30,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold)),
                          const SizedBox(height: 2),
                          Text(email,
                              style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  fontSize: 12)),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.shield_rounded,
                                    color: Colors.white, size: 12),
                                SizedBox(width: 4),
                                Text('Administrator',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn().slideY(begin: -0.1),

              const SizedBox(height: 16),

              // ── Stats row ────────────────────────────────────────────────
              Row(
                children: [
                  _stat('5', 'Events\nManaged', AppTheme.primaryPurple),
                  const SizedBox(width: 10),
                  _stat('248', 'Students\nTotal', AppTheme.info),
                  const SizedBox(width: 10),
                  _stat('4', 'Teams\nActive', AppTheme.success),
                  const SizedBox(width: 10),
                  _stat('2', 'Pending\nReviews', AppTheme.warning),
                ],
              ).animate().fadeIn(delay: 150.ms),

              const SizedBox(height: 20),

              // ── Admin Controls menu ──────────────────────────────────────
              _adminMenu(context).animate().fadeIn(delay: 250.ms),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stat(String value, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.divider),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.07),
              blurRadius: 8,
            ),
          ],
        ),
        child: Column(
          children: [
            Text(value,
                style: TextStyle(
                    color: color,
                    fontSize: 20,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 2),
            Text(label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: AppTheme.textSecondary, fontSize: 10)),
          ],
        ),
      ),
    );
  }

  Widget _adminMenu(BuildContext context) {
    final groups = [
      {
        'title': 'ADMIN CONTROLS',
        'items': [
          _MI(Icons.event_rounded, 'Manage Events', AppTheme.primaryPurple, () {}),
          _MI(Icons.people_rounded, 'Manage Students', AppTheme.info, () {}),
          _MI(Icons.group_rounded, 'Manage Teams', AppTheme.success, () {}),
          _MI(Icons.upload_file_rounded, 'Review Submissions', AppTheme.warning, () {}),
          _MI(Icons.leaderboard_rounded, 'Leaderboard Management', AppTheme.primaryBlue, () {}),
          _MI(Icons.notifications_active_rounded, 'Send Notification', const Color(0xFF9B59B6), () {}),
          _MI(Icons.bar_chart_rounded, 'Analytics', AppTheme.error, () {}),
        ],
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...groups.map((group) {
          final items = group['items'] as List<_MI>;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                group['title'] as String,
                style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 11,
                    letterSpacing: 0.8,
                    fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Column(
                  children: items.map((item) {
                    return Column(
                      children: [
                        ListTile(
                          dense: true,
                          leading: Container(
                            padding: const EdgeInsets.all(7),
                            decoration: BoxDecoration(
                              color: item.color.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: Icon(item.icon, color: item.color, size: 16),
                          ),
                          title: Text(item.label,
                              style: const TextStyle(
                                  color: AppTheme.textPrimary, fontSize: 14)),
                          trailing: const Icon(Icons.chevron_right_rounded,
                              color: AppTheme.textSecondary, size: 18),
                          onTap: item.onTap,
                        ),
                        if (item != items.last)
                          const Divider(
                              height: 1,
                              indent: 56,
                              color: AppColors.divider),
                      ],
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),
            ],
          );
        }),

        // Logout button
        GestureDetector(
          onTap: () async {
            await AuthService.logout();
            if (context.mounted) {
              Navigator.pushReplacementNamed(context, AppRoutes.login);
            }
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: AppTheme.error.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(16),
              border:
                  Border.all(color: AppTheme.error.withValues(alpha: 0.25)),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.logout_rounded, color: AppTheme.error, size: 18),
                SizedBox(width: 10),
                Text(
                  'Logout',
                  style: TextStyle(
                    color: AppTheme.error,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MI {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  _MI(this.icon, this.label, this.color, this.onTap);
}
