import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../services/firestore_service.dart';
import '../../services/prefs_service.dart';
import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';
import 'edit_profile_screen.dart';
import 'my_registrations_screen.dart';
import 'upload_project_screen.dart';
import 'leaderboard_screen.dart';
import 'results_screen.dart';
import 'settings_screen.dart';

class StudentProfileScreen extends StatefulWidget {
  const StudentProfileScreen({super.key});

  @override
  State<StudentProfileScreen> createState() => _StudentProfileScreenState();
}

class _StudentProfileScreenState extends State<StudentProfileScreen> {
  String _name = '';
  String _email = '';
  String _dept = '';
  String _year = '';
  String _roll = '';
  String? _photoUrl;
  int _regCount = 0, _teamCount = 0, _subCount = 0;
  bool _loadingStats = true;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
    _loadStats();
  }

  void _loadProfileData() {
    setState(() {
      _name = PrefsService.name;
      _email = PrefsService.email;
      _dept = PrefsService.dept;
      _year = PrefsService.year;
      _roll = PrefsService.rollNumber;
      _photoUrl = PrefsService.photo.isNotEmpty ? PrefsService.photo : null;
    });
  }

  Future<void> _loadStats() async {
    try {
      final uid = PrefsService.uid;
      final regs = await FirestoreService.streamMyRegistrations(uid).first;
      final teams = await FirestoreService.streamMyTeams(uid).first;
      final subs = await FirestoreService.streamUserSubmissions(uid).first;
      if (mounted) {
        setState(() {
          _regCount = regs.length;
          _teamCount = teams.length;
          _subCount = subs.length;
          _loadingStats = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingStats = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgLight,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            children: [
              _profileCard().animate().fadeIn().slideY(begin: -0.1),
              const SizedBox(height: 14),
              _statsRow().animate().fadeIn(delay: 150.ms),
              const SizedBox(height: 16),
              _infoCard().animate().fadeIn(delay: 200.ms),
              const SizedBox(height: 16),
              _skillsSection().animate().fadeIn(delay: 250.ms),
              const SizedBox(height: 16),
              _menuSection(context).animate().fadeIn(delay: 300.ms),
            ],
          ),
        ),
      ),
    );
  }

  Widget _profileCard() {
    return Container(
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
          Stack(
            children: [
              CircleAvatar(
                radius: 36,
                backgroundColor: Colors.white.withValues(alpha: 0.25),
                backgroundImage:
                    _photoUrl != null ? NetworkImage(_photoUrl!) : null,
                child: _photoUrl == null
                    ? Text(
                        _name.isNotEmpty ? _name[0].toUpperCase() : '?',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 30,
                            fontWeight: FontWeight.bold),
                      )
                    : null,
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: AppTheme.success,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Icon(Icons.check, color: Colors.white, size: 10),
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _email,
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 12),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    if (_dept.isNotEmpty) _whiteChip(Icons.school_rounded, _dept),
                    if (_year.isNotEmpty)
                      _whiteChip(Icons.calendar_today_rounded, _year),
                  ],
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () async {
              final result = await Navigator.push(context,
                  MaterialPageRoute(
                      builder: (_) => const EditProfileScreen()));
              if (result == true) { _loadProfileData(); _loadStats(); }
            },
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.edit_rounded,
                  color: Colors.white, size: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _whiteChip(IconData icon, String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 10, color: Colors.white.withValues(alpha: 0.9)),
            const SizedBox(width: 4),
            Text(text,
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 10,
                    fontWeight: FontWeight.w500)),
          ],
        ),
      );

  Widget _statsRow() {
    final stats = [
      ('$_regCount', 'Registrations', AppTheme.primaryPurple),
      ('$_teamCount', 'Teams', AppTheme.info),
      ('$_subCount', 'Submissions', AppTheme.success),
    ];
    return Row(
      children: stats.map((s) {
        return Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.divider),
              boxShadow: [
                BoxShadow(
                  color: s.$3.withValues(alpha: 0.08),
                  blurRadius: 8,
                ),
              ],
            ),
            child: Column(
              children: [
                Text(
                  _loadingStats ? '–' : s.$1,
                  style: TextStyle(
                    color: s.$3,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  s.$2,
                  style: const TextStyle(
                      color: AppTheme.textSecondary, fontSize: 10),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _infoCard() {
    final fields = [
      (Icons.badge_outlined, 'Roll Number', _roll.isNotEmpty ? _roll : '—'),
      (Icons.school_outlined, 'Department', _dept.isNotEmpty ? _dept : '—'),
      (Icons.calendar_today_outlined, 'Year', _year.isNotEmpty ? _year : '—'),
    ];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.person_rounded,
                  color: AppTheme.primaryPurple, size: 18),
              SizedBox(width: 8),
              Text('Student Info',
                  style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 14),
          ...fields.map((f) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child:
                          Icon(f.$1, color: AppTheme.primaryPurple, size: 14),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(f.$2,
                            style: const TextStyle(
                                color: AppTheme.textSecondary, fontSize: 11)),
                        Text(f.$3,
                            style: const TextStyle(
                                color: AppTheme.textPrimary,
                                fontSize: 13,
                                fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _skillsSection() {
    final skills = ['Flutter', 'Dart', 'Firebase', 'UI/UX', 'Git'];
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.code_rounded,
                  color: AppTheme.primaryPurple, size: 18),
              SizedBox(width: 8),
              Text('Skills & Interests',
                  style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: skills
                .map(
                  (s) => Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: AppTheme.primaryPurple
                              .withValues(alpha: 0.25)),
                    ),
                    child: Text(
                      s,
                      style: const TextStyle(
                          color: AppTheme.primaryPurple,
                          fontSize: 12,
                          fontWeight: FontWeight.w500),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _menuSection(BuildContext context) {
    final groups = [
      {
        'title': 'MY ACTIVITY',
        'items': [
          _MI(Icons.how_to_reg_rounded, 'My Registrations',
              AppTheme.primaryPurple,
              () => Navigator.push(context,
                  MaterialPageRoute(
                      builder: (_) => const MyRegistrationsScreen()))),
          _MI(Icons.upload_file_rounded, 'Upload Project', AppTheme.info,
              () => Navigator.push(context,
                  MaterialPageRoute(
                      builder: (_) => const UploadProjectScreen()))),
          _MI(Icons.leaderboard_rounded, 'Leaderboards', AppTheme.warning,
              () => Navigator.push(context,
                  MaterialPageRoute(
                      builder: (_) => const LeaderboardScreen()))),
          _MI(Icons.emoji_events_rounded, 'Winners & Certificates',
              AppTheme.success,
              () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const ResultsScreen()))),
        ],
      },
      {
        'title': 'SETTINGS',
        'items': [
          _MI(Icons.settings_rounded, 'App Settings', AppTheme.textSecondary,
              () => Navigator.push(context,
                  MaterialPageRoute(
                      builder: (_) => const SettingsScreen()))),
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
                              height: 1, indent: 56, color: AppColors.divider),
                      ],
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),
            ],
          );
        }),

        // Logout
        GestureDetector(
          onTap: () async {
            await AuthService.logout();
            if (context.mounted) {
              Navigator.pushNamedAndRemoveUntil(
                  context, '/login', (route) => false);
            }
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: AppTheme.error.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.error.withValues(alpha: 0.25)),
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
