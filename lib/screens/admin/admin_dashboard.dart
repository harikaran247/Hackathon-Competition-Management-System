import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../models/models.dart';
import '../../services/firestore_service.dart';
import '../../services/prefs_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/widgets.dart';
import 'manage_events_screen.dart';
import 'admin_submissions_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _studentCount = 0;
  int _eventCount = 0;
  int _registrationCount = 0;
  int _teamCount = 0;
  int _submissionCount = 0;
  List<EventModel> _recentEvents = [];
  bool _loading = true;

  StreamSubscription<List<EventModel>>? _eventsSub;

  @override
  void initState() {
    super.initState();
    _loadCounts();
    _eventsSub = FirestoreService.streamEvents().listen((events) {
      if (mounted) {
        setState(() {
          _recentEvents = events.take(3).toList();
          _eventCount = events.length;
        });
      }
    });
  }

  Future<void> _loadCounts() async {
    final results = await Future.wait([
      FirestoreService.getStudentCount(),
      FirestoreService.getRegistrationCount(),
      FirestoreService.getTeamCount(),
      FirestoreService.getSubmissionCount(),
    ]);
    if (mounted) {
      setState(() {
        _studentCount = results[0];
        _registrationCount = results[1];
        _teamCount = results[2];
        _submissionCount = results[3];
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _eventsSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final adminName = PrefsService.name.split(' ').first.isNotEmpty
        ? PrefsService.name.split(' ').first
        : 'Admin';

    return Scaffold(
      backgroundColor: AppColors.bgLight,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ────────────────────────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hello, $adminName 🛡️',
                          style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Text(
                          'Admin Control Panel',
                          style: TextStyle(
                              color: AppTheme.textSecondary, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primaryPurple.withValues(alpha: 0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.admin_panel_settings_rounded,
                        color: Colors.white, size: 22),
                  ),
                ],
              ).animate().fadeIn().slideY(begin: -0.1),

              const SizedBox(height: 20),

              // ── Summary Banner ────────────────────────────────────────────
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
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _bannerStat('$_eventCount', 'Events', Icons.event_rounded),
                    _vDivider(),
                    _bannerStat('$_studentCount', 'Students',
                        Icons.school_rounded),
                    _vDivider(),
                    _bannerStat('$_teamCount', 'Teams', Icons.group_rounded),
                  ],
                ),
              ).animate().fadeIn(delay: 100.ms).scale(
                  begin: const Offset(0.97, 0.97)),

              const SizedBox(height: 24),

              // ── Analytics grid ────────────────────────────────────────────
              _sectionTitle('Analytics').animate().fadeIn(delay: 150.ms),
              const SizedBox(height: 12),

              if (_loading)
                const Center(
                    child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(
                      color: AppTheme.primaryPurple),
                ))
              else
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.5,
                  children: [
                    DashboardCard(
                      title: 'Total Students',
                      value: '$_studentCount',
                      icon: Icons.school_rounded,
                      color: AppTheme.primaryPurple,
                    ),
                    DashboardCard(
                      title: 'Total Events',
                      value: '$_eventCount',
                      icon: Icons.event_rounded,
                      color: AppTheme.primaryBlue,
                    ),
                    DashboardCard(
                      title: 'Registrations',
                      value: '$_registrationCount',
                      icon: Icons.how_to_reg_rounded,
                      color: AppTheme.success,
                    ),
                    DashboardCard(
                      title: 'Total Teams',
                      value: '$_teamCount',
                      icon: Icons.group_rounded,
                      color: AppTheme.warning,
                    ),
                    DashboardCard(
                      title: 'Submissions',
                      value: '$_submissionCount',
                      icon: Icons.upload_file_rounded,
                      color: AppTheme.error,
                    ),
                    DashboardCard(
                      title: 'Ongoing Events',
                      value:
                          '${_recentEvents.where((e) => e.status == 'active').length}',
                      icon: Icons.play_circle_rounded,
                      color: AppTheme.info,
                    ),
                  ],
                ).animate().fadeIn(delay: 200.ms),

              const SizedBox(height: 24),

              // ── Quick Actions ─────────────────────────────────────────────
              _sectionTitle('Quick Actions').animate().fadeIn(delay: 270.ms),
              const SizedBox(height: 12),
              Row(
                children: [
                  _AdminAction(
                    icon: Icons.add_circle_rounded,
                    label: 'Create\nEvent',
                    color: AppTheme.primaryPurple,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const EventFormScreen()),
                    ),
                  ),
                  const SizedBox(width: 10),
                  _AdminAction(
                    icon: Icons.people_alt_rounded,
                    label: 'View\nStudents',
                    color: AppTheme.primaryBlue,
                    onTap: () {},
                  ),
                  const SizedBox(width: 10),
                  _AdminAction(
                    icon: Icons.leaderboard_rounded,
                    label: 'Leader\nboard',
                    color: AppTheme.warning,
                    onTap: () {},
                  ),
                  const SizedBox(width: 10),
                  _AdminAction(
                    icon: Icons.rate_review_rounded,
                    label: 'Review\nSubs',
                    color: AppTheme.success,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const AdminSubmissionsScreen()),
                    ),
                  ),
                ],
              ).animate().fadeIn(delay: 300.ms),

              const SizedBox(height: 24),

              // ── Recent Events ─────────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _sectionTitle('Recent Events'),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text('See all →',
                        style: TextStyle(
                            color: AppTheme.primaryPurple,
                            fontSize: 12,
                            fontWeight: FontWeight.w500)),
                  ),
                ],
              ).animate().fadeIn(delay: 340.ms),
              const SizedBox(height: 12),

              if (_recentEvents.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: const Column(
                    children: [
                      Icon(Icons.event_busy_rounded,
                          color: AppTheme.textSecondary, size: 32),
                      SizedBox(height: 8),
                      Text('No events created yet',
                          style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 13)),
                    ],
                  ),
                )
              else
                ..._recentEvents.map((e) => EventCard(event: e)
                    .animate()
                    .fadeIn(delay: 380.ms)
                    .slideY(begin: 0.1)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) => Text(
        text,
        style: const TextStyle(
          color: AppTheme.textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      );

  Widget _bannerStat(String value, String label, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white.withValues(alpha: 0.9), size: 18),
        const SizedBox(height: 4),
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold)),
        Text(label,
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.85), fontSize: 11)),
      ],
    );
  }

  Widget _vDivider() => Container(
      width: 1,
      height: 50,
      color: Colors.white.withValues(alpha: 0.3));
}

class _AdminAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _AdminAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: color.withValues(alpha: 0.15)),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 9,
                  fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}
