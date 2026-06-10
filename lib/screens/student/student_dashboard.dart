import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../services/firestore_service.dart';
import '../../services/prefs_service.dart';
import '../../models/models.dart';
import 'event_details_screen.dart';
import 'create_team_screen.dart';
import 'join_team_screen.dart';
import 'leaderboard_screen.dart';
import 'upload_project_screen.dart';
import 'notifications_screen.dart';

// ── Dark palette ─────────────────────────────────────────────────────────────
class _D {
  static const bg       = Color(0xFF0F172A);
  static const surface  = Color(0xFF1E293B);
  static const border   = Color(0xFF334155);
  static const purple   = Color(0xFF8B5CF6);
  static const blue     = Color(0xFF3B82F6);
  static const pink     = Color(0xFFEC4899);
  static const cyan     = Color(0xFF06B6D4);
  static const green    = Color(0xFF10B981);
  static const amber    = Color(0xFFF59E0B);
  static const red      = Color(0xFFEF4444);
  static const t1       = Color(0xFFF1F5F9);
  static const t2       = Color(0xFF94A3B8);
  static const t3       = Color(0xFF475569);

  static const grad = LinearGradient(
    colors: [Color(0xFF8B5CF6), Color(0xFF3B82F6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const gradPink = LinearGradient(
    colors: [Color(0xFFEC4899), Color(0xFF8B5CF6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const gradGreen = LinearGradient(
    colors: [Color(0xFF10B981), Color(0xFF06B6D4)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const gradAmber = LinearGradient(
    colors: [Color(0xFFF59E0B), Color(0xFFEF4444)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

// ── Main Widget ───────────────────────────────────────────────────────────────
class StudentDashboard extends StatefulWidget {
  const StudentDashboard({super.key});

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  String _studentName = 'Student';
  String _dept = '';
  List<EventModel> _allEvents = [];
  List<TeamModel> _myTeams = [];
  List<SubmissionModel> _mySubmissions = [];
  List<NotificationModel> _notifications = [];
  bool _loading = true;
  final _searchController = TextEditingController();

  StreamSubscription<List<EventModel>>? _eventsSub;
  StreamSubscription<List<TeamModel>>? _teamsSub;
  StreamSubscription<List<SubmissionModel>>? _subsSub;
  StreamSubscription<List<NotificationModel>>? _notifSub;

  @override
  void initState() {
    super.initState();
    _studentName = PrefsService.name.isNotEmpty ? PrefsService.name : 'Student';
    _dept = PrefsService.dept;
    _listenToStreams();
  }

  void _listenToStreams() {
    final uid = PrefsService.uid;
    _eventsSub = FirestoreService.streamEvents().listen((events) {
      if (mounted) setState(() { _allEvents = events; _loading = false; });
    });
    _teamsSub = FirestoreService.streamMyTeams(uid).listen((teams) {
      if (mounted) setState(() => _myTeams = teams);
    });
    _subsSub = FirestoreService.streamUserSubmissions(uid).listen((subs) {
      if (mounted) setState(() => _mySubmissions = subs);
    });
    _notifSub = FirestoreService.streamNotifications(uid).listen((notifs) {
      if (mounted) setState(() => _notifications = notifs);
    });
  }

  @override
  void dispose() {
    _eventsSub?.cancel();
    _teamsSub?.cancel();
    _subsSub?.cancel();
    _notifSub?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeEvents   = _allEvents.where((e) => e.status == 'active').toList();
    final upcomingEvents = _allEvents.where((e) => e.status == 'upcoming').toList();
    final unread         = _notifications.where((n) => !n.isRead).length;
    final firstName      = _studentName.split(' ').first;

    if (_loading) return const _LoadingSkeleton();

    return Scaffold(
      backgroundColor: _D.bg,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // ── Top Bar ───────────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: _TopBar(
                  name: _studentName,
                  dept: _dept,
                  unread: unread,
                  searchController: _searchController,
                  onSearch: (_) {},
                  onNotifTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const NotificationsScreen())),
                ),
              ).animate().fadeIn(duration: 400.ms),
            ),

            // ── Welcome Card ──────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: _WelcomeCard(
                  firstName: firstName,
                  activeCount: activeEvents.length,
                  teamCount: _myTeams.length,
                  submissionCount: _mySubmissions.length,
                ),
              ).animate().fadeIn(delay: 80.ms, duration: 400.ms).slideY(begin: 0.05),
            ),

            // ── Stats Row ─────────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: _StatsRow(
                  activeEvents: activeEvents.length,
                  myTeams: _myTeams.length,
                  submitted: _mySubmissions.length,
                  upcoming: upcomingEvents.length,
                ),
              ).animate().fadeIn(delay: 140.ms, duration: 400.ms),
            ),

            // ── Quick Actions ─────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                child: _QuickActions(context: context),
              ).animate().fadeIn(delay: 180.ms, duration: 400.ms),
            ),

            // ── Ongoing Hackathons ─────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
                child: _SectionHeader(
                  title: 'Ongoing Hackathons',
                  count: activeEvents.length,
                  onSeeAll: () {},
                ),
              ).animate().fadeIn(delay: 220.ms),
            ),
            if (activeEvents.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: _EmptyState(
                    icon: Icons.rocket_launch_rounded,
                    message: 'No active hackathons right now.\nCheck back soon!',
                  ),
                ),
              )
            else
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, i) => Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    child: _HackathonCard(
                      event: activeEvents[i],
                      index: i,
                      onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => EventDetailsScreen(event: activeEvents[i]))),
                    ).animate().fadeIn(delay: Duration(milliseconds: 240 + i * 60)).slideY(begin: 0.08),
                  ),
                  childCount: activeEvents.take(3).length,
                ),
              ),

            // ── Upcoming Events Timeline ──────────────────────────────────
            if (upcomingEvents.isNotEmpty) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
                  child: _SectionHeader(
                    title: 'Upcoming Events',
                    count: upcomingEvents.length,
                    onSeeAll: () {},
                  ),
                ).animate().fadeIn(delay: 340.ms),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: SizedBox(
                    height: 148,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: upcomingEvents.take(6).length,
                      itemBuilder: (_, i) => _UpcomingCard(
                        event: upcomingEvents[i],
                      ).animate().fadeIn(delay: Duration(milliseconds: 360 + i * 50)),
                    ),
                  ),
                ),
              ),
            ],

            // ── Leaderboard Preview ───────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
                child: _LeaderboardPreview(
                  teams: _myTeams,
                  onViewAll: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const LeaderboardScreen())),
                ),
              ).animate().fadeIn(delay: 400.ms),
            ),

            // ── Recent Notifications ──────────────────────────────────────
            if (_notifications.isNotEmpty) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
                  child: _SectionHeader(
                    title: 'Recent Alerts',
                    count: unread,
                    onSeeAll: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const NotificationsScreen())),
                  ),
                ).animate().fadeIn(delay: 440.ms),
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, i) => Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                    child: _NotifTile(notif: _notifications[i])
                      .animate().fadeIn(delay: Duration(milliseconds: 460 + i * 40)),
                  ),
                  childCount: _notifications.take(3).length,
                ),
              ),
            ],

            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        ),
      ),
    );
  }
}

// ── Top Bar ───────────────────────────────────────────────────────────────────
class _TopBar extends StatelessWidget {
  final String name, dept;
  final int unread;
  final TextEditingController searchController;
  final ValueChanged<String> onSearch;
  final VoidCallback onNotifTap;

  const _TopBar({
    required this.name,
    required this.dept,
    required this.unread,
    required this.searchController,
    required this.onSearch,
    required this.onNotifTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            // Avatar
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: _D.grad,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [BoxShadow(color: _D.purple.withOpacity(0.4), blurRadius: 12, offset: const Offset(0, 4))],
              ),
              child: Center(
                child: Text(
                  name.isNotEmpty ? name[0].toUpperCase() : 'S',
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hi, ${name.split(' ').first} 👋',
                    style: const TextStyle(color: _D.t1, fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    dept.isNotEmpty ? dept : 'Ready to hack? 🚀',
                    style: const TextStyle(color: _D.t2, fontSize: 12),
                  ),
                ],
              ),
            ),
            // Notification bell
            GestureDetector(
              onTap: onNotifTap,
              child: Stack(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: _D.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: _D.border),
                    ),
                    child: const Icon(Icons.notifications_outlined, color: _D.t2, size: 20),
                  ),
                  if (unread > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        width: 14, height: 14,
                        decoration: const BoxDecoration(color: _D.red, shape: BoxShape.circle),
                        child: Center(
                          child: Text('$unread',
                            style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // Search bar
        Container(
          height: 46,
          decoration: BoxDecoration(
            color: _D.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _D.border),
          ),
          child: TextField(
            controller: searchController,
            onChanged: onSearch,
            style: const TextStyle(color: _D.t1, fontSize: 14),
            decoration: const InputDecoration(
              hintText: 'Search hackathons, events...',
              hintStyle: TextStyle(color: _D.t3, fontSize: 13),
              prefixIcon: Icon(Icons.search_rounded, color: _D.t3, size: 20),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 13),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Welcome Card ──────────────────────────────────────────────────────────────
class _WelcomeCard extends StatelessWidget {
  final String firstName;
  final int activeCount, teamCount, submissionCount;

  const _WelcomeCard({
    required this.firstName,
    required this.activeCount,
    required this.teamCount,
    required this.submissionCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF312E81), Color(0xFF1E3A5F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _D.purple.withOpacity(0.3)),
        boxShadow: [BoxShadow(color: _D.purple.withOpacity(0.25), blurRadius: 24, offset: const Offset(0, 8))],
      ),
      child: Stack(
        children: [
          // Decorative circles
          Positioned(
            right: -20, top: -20,
            child: Container(
              width: 100, height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _D.purple.withOpacity(0.15),
              ),
            ),
          ),
          Positioned(
            right: 20, bottom: -30,
            child: Container(
              width: 70, height: 70,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _D.blue.withOpacity(0.1),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _D.purple.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: _D.purple.withOpacity(0.4)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(width: 6, height: 6,
                          decoration: const BoxDecoration(color: _D.green, shape: BoxShape.circle)),
                        const SizedBox(width: 6),
                        const Text('Active Member', style: TextStyle(color: _D.t1, fontSize: 11, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                'Welcome back,\n$firstName! 🚀',
                style: const TextStyle(color: _D.t1, fontSize: 22, fontWeight: FontWeight.w800, height: 1.3),
              ),
              const SizedBox(height: 6),
              Text(
                '$activeCount active event${activeCount != 1 ? 's' : ''} waiting for you',
                style: TextStyle(color: _D.t1.withOpacity(0.7), fontSize: 13),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  _MiniStat(label: 'Active', value: '$activeCount', color: _D.green),
                  const SizedBox(width: 12),
                  _MiniStat(label: 'Teams', value: '$teamCount', color: _D.cyan),
                  const SizedBox(width: 12),
                  _MiniStat(label: 'Projects', value: '$submissionCount', color: _D.amber),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      gradient: _D.grad,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [BoxShadow(color: _D.purple.withOpacity(0.4), blurRadius: 10, offset: const Offset(0, 4))],
                    ),
                    child: const Text('Explore →',
                      style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label, value;
  final Color color;
  const _MiniStat({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.w800)),
        Text(label, style: const TextStyle(color: _D.t2, fontSize: 11)),
      ],
    );
  }
}

// ── Stats Row ─────────────────────────────────────────────────────────────────
class _StatsRow extends StatelessWidget {
  final int activeEvents, myTeams, submitted, upcoming;
  const _StatsRow({required this.activeEvents, required this.myTeams,
    required this.submitted, required this.upcoming});

  @override
  Widget build(BuildContext context) {
    final stats = [
      (label: 'Hackathons', value: '$activeEvents', grad: _D.grad,
        icon: Icons.rocket_launch_rounded),
      (label: 'My Teams', value: '$myTeams', grad: _D.gradGreen,
        icon: Icons.group_rounded),
      (label: 'Submitted', value: '$submitted', grad: _D.gradPink,
        icon: Icons.upload_file_rounded),
      (label: 'Upcoming', value: '$upcoming', grad: _D.gradAmber,
        icon: Icons.calendar_today_rounded),
    ];

    return Row(
      children: stats.asMap().entries.map((entry) {
        final s = entry.value;
        return Expanded(
          child: Container(
            margin: EdgeInsets.only(right: entry.key < 3 ? 10 : 0),
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
            decoration: BoxDecoration(
              color: _D.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _D.border),
            ),
            child: Column(
              children: [
                ShaderMask(
                  shaderCallback: (r) => s.grad.createShader(r),
                  child: Icon(s.icon, color: Colors.white, size: 22),
                ),
                const SizedBox(height: 8),
                ShaderMask(
                  shaderCallback: (r) => s.grad.createShader(r),
                  child: Text(s.value,
                    style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                ),
                const SizedBox(height: 2),
                Text(s.label, style: const TextStyle(color: _D.t2, fontSize: 9, fontWeight: FontWeight.w500),
                  textAlign: TextAlign.center),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ── Quick Actions ─────────────────────────────────────────────────────────────
class _QuickActions extends StatelessWidget {
  final BuildContext context;
  const _QuickActions({required this.context});

  @override
  Widget build(BuildContext context) {
    final actions = [
      (icon: Icons.group_add_rounded, label: 'Create\nTeam', color: _D.blue,
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateTeamScreen()))),
      (icon: Icons.login_rounded, label: 'Join\nTeam', color: _D.green,
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const JoinTeamScreen()))),
      (icon: Icons.upload_file_rounded, label: 'Submit\nProject', color: _D.pink,
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const UploadProjectScreen()))),
      (icon: Icons.leaderboard_rounded, label: 'Leader\nboard', color: _D.amber,
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LeaderboardScreen()))),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Quick Actions',
          style: TextStyle(color: _D.t1, fontSize: 16, fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        Row(
          children: actions.map((a) => Expanded(
            child: GestureDetector(
              onTap: a.onTap,
              child: Container(
                margin: EdgeInsets.only(right: actions.indexOf(a) < 3 ? 10 : 0),
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: a.color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: a.color.withOpacity(0.25)),
                ),
                child: Column(
                  children: [
                    Icon(a.icon, color: a.color, size: 22),
                    const SizedBox(height: 8),
                    Text(a.label, textAlign: TextAlign.center,
                      style: TextStyle(color: a.color, fontSize: 10, fontWeight: FontWeight.w600, height: 1.3)),
                  ],
                ),
              ),
            ),
          )).toList(),
        ),
      ],
    );
  }
}

// ── Section Header ────────────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final String title;
  final int count;
  final VoidCallback? onSeeAll;

  const _SectionHeader({required this.title, this.count = 0, this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(title, style: const TextStyle(color: _D.t1, fontSize: 16, fontWeight: FontWeight.w700)),
        if (count > 0) ...[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              gradient: _D.grad,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text('$count', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
          ),
        ],
        const Spacer(),
        if (onSeeAll != null)
          GestureDetector(
            onTap: onSeeAll,
            child: const Text('See all →',
              style: TextStyle(color: _D.purple, fontSize: 12, fontWeight: FontWeight.w600)),
          ),
      ],
    );
  }
}

// ── Hackathon Card ────────────────────────────────────────────────────────────
class _HackathonCard extends StatelessWidget {
  final EventModel event;
  final int index;
  final VoidCallback onTap;

  const _HackathonCard({required this.event, required this.index, required this.onTap});

  static const _gradients = [_D.grad, _D.gradPink, _D.gradGreen];

  @override
  Widget build(BuildContext context) {
    final grad = _gradients[index % _gradients.length];
    final daysLeft = _daysLeft(event.registrationDeadline);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: _D.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _D.border),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 16, offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner
            Container(
              height: 110,
              decoration: BoxDecoration(
                gradient: grad,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Stack(
                children: [
                  // Pattern
                  Positioned(
                    right: -20, top: -20,
                    child: Container(
                      width: 120, height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.08),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 40, bottom: -30,
                    child: Container(
                      width: 80, height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.06),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            event.type == 'hackathon'
                              ? Icons.rocket_launch_rounded
                              : Icons.emoji_events_rounded,
                            color: Colors.white, size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(event.title,
                                style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800),
                                maxLines: 2, overflow: TextOverflow.ellipsis),
                              if (event.organizer.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text('by ${event.organizer}',
                                  style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 11)),
                              ],
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white.withOpacity(0.3)),
                          ),
                          child: const Text('ACTIVE',
                            style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Body
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(event.description,
                    style: const TextStyle(color: _D.t2, fontSize: 12, height: 1.5),
                    maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _InfoChip(icon: Icons.location_on_rounded, text: event.venue.isNotEmpty ? event.venue : 'Online'),
                      const SizedBox(width: 8),
                      _InfoChip(icon: Icons.people_rounded, text: '${event.registrations} joined'),
                      if (event.prize.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        _InfoChip(icon: Icons.emoji_events_rounded, text: event.prize, highlight: true),
                      ],
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      // Deadline badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: daysLeft <= 3 ? _D.red.withOpacity(0.15) : _D.amber.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: daysLeft <= 3 ? _D.red.withOpacity(0.3) : _D.amber.withOpacity(0.25)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.timer_outlined,
                              size: 12, color: daysLeft <= 3 ? _D.red : _D.amber),
                            const SizedBox(width: 4),
                            Text(
                              daysLeft > 0 ? '$daysLeft days left' : 'Deadline today!',
                              style: TextStyle(
                                color: daysLeft <= 3 ? _D.red : _D.amber,
                                fontSize: 11, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      // Join button
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                        decoration: BoxDecoration(
                          gradient: grad,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [BoxShadow(color: _D.purple.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 3))],
                        ),
                        child: const Text('View Details',
                          style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                  if (event.tags.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: event.tags.take(3).map((tag) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: _D.purple.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: _D.purple.withOpacity(0.2)),
                        ),
                        child: Text(tag,
                          style: const TextStyle(color: _D.purple, fontSize: 10, fontWeight: FontWeight.w500)),
                      )).toList(),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  int _daysLeft(String deadline) {
    if (deadline.isEmpty) return 30;
    try {
      final parts = deadline.split('-');
      if (parts.length >= 3) {
        final d = DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
        return d.difference(DateTime.now()).inDays.clamp(0, 999);
      }
    } catch (_) {}
    return 30;
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool highlight;
  const _InfoChip({required this.icon, required this.text, this.highlight = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: highlight ? _D.amber : _D.t3),
        const SizedBox(width: 3),
        Text(text, style: TextStyle(color: highlight ? _D.amber : _D.t2, fontSize: 11)),
      ],
    );
  }
}

// ── Upcoming Card ─────────────────────────────────────────────────────────────
class _UpcomingCard extends StatelessWidget {
  final EventModel event;
  const _UpcomingCard({required this.event});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _D.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _D.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _D.amber.withOpacity(0.12),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: _D.amber.withOpacity(0.25)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 5, height: 5,
                  decoration: const BoxDecoration(color: _D.amber, shape: BoxShape.circle)),
                const SizedBox(width: 5),
                const Text('UPCOMING',
                  style: TextStyle(color: _D.amber, fontSize: 9, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(event.title,
            maxLines: 2, overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: _D.t1, fontSize: 13, fontWeight: FontWeight.w700, height: 1.3)),
          const Spacer(),
          Row(
            children: [
              const Icon(Icons.calendar_today_rounded, size: 11, color: _D.t3),
              const SizedBox(width: 4),
              Expanded(
                child: Text(event.startDate,
                  style: const TextStyle(color: _D.t2, fontSize: 11),
                  overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Leaderboard Preview ───────────────────────────────────────────────────────
class _LeaderboardPreview extends StatelessWidget {
  final List<TeamModel> teams;
  final VoidCallback onViewAll;
  const _LeaderboardPreview({required this.teams, required this.onViewAll});

  @override
  Widget build(BuildContext context) {
    final medal = ['🥇', '🥈', '🥉'];
    final colors = [_D.amber, const Color(0xFFC0C0C0), const Color(0xFFCD7F32)];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _D.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _D.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.leaderboard_rounded, color: _D.amber, size: 20),
              const SizedBox(width: 8),
              const Text('Leaderboard',
                style: TextStyle(color: _D.t1, fontSize: 16, fontWeight: FontWeight.w700)),
              const Spacer(),
              GestureDetector(
                onTap: onViewAll,
                child: const Text('View All →',
                  style: TextStyle(color: _D.purple, fontSize: 12, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (teams.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Column(
                children: [
                  const Text('🏆', style: TextStyle(fontSize: 36)),
                  const SizedBox(height: 8),
                  Text('Join a hackathon to appear\non the leaderboard!',
                    style: const TextStyle(color: _D.t2, fontSize: 12),
                    textAlign: TextAlign.center),
                ],
              ),
            )
          else
            ...teams.take(3).toList().asMap().entries.map((entry) {
              final i = entry.key;
              final team = entry.value;
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: i == 0 ? _D.amber.withOpacity(0.08) : _D.bg.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: i == 0 ? _D.amber.withOpacity(0.25) : _D.border),
                ),
                child: Row(
                  children: [
                    Text(i < 3 ? medal[i] : '${i + 1}',
                      style: const TextStyle(fontSize: 20)),
                    const SizedBox(width: 12),
                    Container(
                      width: 32, height: 32,
                      decoration: BoxDecoration(
                        gradient: _D.grad,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Text(team.name.isNotEmpty ? team.name[0].toUpperCase() : '?',
                          style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(team.name,
                            style: const TextStyle(color: _D.t1, fontSize: 13, fontWeight: FontWeight.w600)),
                          Text(team.eventName,
                            style: const TextStyle(color: _D.t2, fontSize: 11),
                            overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: (i < 3 ? colors[i] : _D.t3).withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text('${team.memberIds.length} members',
                        style: TextStyle(
                          color: i < 3 ? colors[i] : _D.t2,
                          fontSize: 10, fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}

// ── Notification Tile ─────────────────────────────────────────────────────────
class _NotifTile extends StatelessWidget {
  final NotificationModel notif;
  const _NotifTile({required this.notif});

  Color get _color {
    switch (notif.type) {
      case 'success': return _D.green;
      case 'warning': return _D.amber;
      default: return _D.blue;
    }
  }

  IconData get _icon {
    switch (notif.type) {
      case 'success': return Icons.check_circle_rounded;
      case 'warning': return Icons.warning_rounded;
      default: return Icons.info_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: notif.isRead ? _D.surface : _color.withOpacity(0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: notif.isRead ? _D.border : _color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(_icon, color: _color, size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(notif.title,
                  style: TextStyle(
                    color: _D.t1, fontSize: 13,
                    fontWeight: notif.isRead ? FontWeight.w500 : FontWeight.w700)),
                const SizedBox(height: 2),
                Text(notif.message,
                  style: const TextStyle(color: _D.t2, fontSize: 11),
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(notif.time, style: const TextStyle(color: _D.t3, fontSize: 10)),
              if (!notif.isRead) ...[
                const SizedBox(height: 4),
                Container(
                  width: 8, height: 8,
                  decoration: BoxDecoration(color: _color, shape: BoxShape.circle),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

// ── Empty State ───────────────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  const _EmptyState({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32),
      decoration: BoxDecoration(
        color: _D.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _D.border),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _D.purple.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: _D.purple, size: 30),
          ),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center,
            style: const TextStyle(color: _D.t2, fontSize: 13, height: 1.5)),
        ],
      ),
    );
  }
}

// ── Loading Skeleton ──────────────────────────────────────────────────────────
class _LoadingSkeleton extends StatefulWidget {
  const _LoadingSkeleton();

  @override
  State<_LoadingSkeleton> createState() => _LoadingSkeletonState();
}

class _LoadingSkeletonState extends State<_LoadingSkeleton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))
      ..repeat(reverse: true);
    _anim = Tween<double>(begin: 0.3, end: 0.7).animate(_ctrl);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _D.bg,
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _anim,
          builder: (_, __) => SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Top bar skeleton
                Row(
                  children: [
                    _Bone(w: 44, h: 44, r: 14),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [_Bone(w: 120, h: 16, r: 8), const SizedBox(height: 6), _Bone(w: 80, h: 12, r: 6)],
                      ),
                    ),
                    _Bone(w: 44, h: 44, r: 14),
                  ],
                ),
                const SizedBox(height: 16),
                _Bone(w: double.infinity, h: 46, r: 14),
                const SizedBox(height: 20),
                _Bone(w: double.infinity, h: 160, r: 24),
                const SizedBox(height: 20),
                Row(children: [
                  Expanded(child: _Bone(w: double.infinity, h: 80, r: 16)),
                  const SizedBox(width: 10),
                  Expanded(child: _Bone(w: double.infinity, h: 80, r: 16)),
                  const SizedBox(width: 10),
                  Expanded(child: _Bone(w: double.infinity, h: 80, r: 16)),
                  const SizedBox(width: 10),
                  Expanded(child: _Bone(w: double.infinity, h: 80, r: 16)),
                ]),
                const SizedBox(height: 20),
                _Bone(w: double.infinity, h: 240, r: 20),
                const SizedBox(height: 20),
                _Bone(w: double.infinity, h: 200, r: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Bone extends StatelessWidget {
  final double w, h, r;
  const _Bone({required this.w, required this.h, required this.r});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: w == double.infinity ? null : w,
      height: h,
      decoration: BoxDecoration(
        color: _D.surface,
        borderRadius: BorderRadius.circular(r),
      ),
    );
  }
}
