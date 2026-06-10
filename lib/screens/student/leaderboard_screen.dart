import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../services/firestore_service.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/widgets.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  List<EventModel> _events = [];
  EventModel? _selectedEvent;
  bool _loadingEvents = true;
  List<Map<String, dynamic>> _leaderboardEntries = [];
  StreamSubscription<List<Map<String, dynamic>>>? _leaderboardSub;

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  Future<void> _loadEvents() async {
    try {
      final events = await FirestoreService.getEvents();
      if (mounted) {
        setState(() {
          _events = events;
          if (_events.isNotEmpty) {
            _selectedEvent = _events.first;
            _subscribeToLeaderboard(_selectedEvent!.id);
          }
          _loadingEvents = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingEvents = false);
    }
  }

  void _subscribeToLeaderboard(String eventId) {
    _leaderboardSub?.cancel();
    _leaderboardSub =
        FirestoreService.streamLeaderboard(eventId).listen((entries) {
      if (mounted) setState(() => _leaderboardEntries = entries);
    });
  }

  @override
  void dispose() {
    _leaderboardSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgLight,
      body: SafeArea(
        child: _loadingEvents
            ? const Center(child: LoadingWidget())
            : Column(
                children: [
                  // Header
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.fromLTRB(4, 12, 20, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            IconButton(
                              onPressed: () => Navigator.pop(context),
                              icon: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.bgSurface,
                                  borderRadius: BorderRadius.circular(10),
                                  border:
                                      Border.all(color: AppColors.divider),
                                ),
                                child: const Icon(Icons.arrow_back_ios_new,
                                    color: AppTheme.textPrimary, size: 16),
                              ),
                            ),
                            const Text(
                              'Leaderboard',
                              style: TextStyle(
                                  color: AppTheme.textPrimary,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        if (_events.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: Container(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 14),
                              decoration: BoxDecoration(
                                color: AppColors.bgSurface,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.divider),
                              ),
                              child: DropdownButton<EventModel>(
                                value: _selectedEvent,
                                isExpanded: true,
                                dropdownColor: Colors.white,
                                style: const TextStyle(
                                    color: AppTheme.textPrimary,
                                    fontSize: 14),
                                underline: const SizedBox(),
                                items: _events
                                    .map((e) => DropdownMenuItem(
                                        value: e, child: Text(e.title)))
                                    .toList(),
                                onChanged: (v) {
                                  if (v != null) {
                                    setState(() {
                                      _selectedEvent = v;
                                      _subscribeToLeaderboard(v.id);
                                    });
                                  }
                                },
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  if (_events.isEmpty)
                    const Expanded(
                      child: EmptyStateWidget(
                        message: 'No events available for leaderboards.',
                        icon: Icons.leaderboard_rounded,
                      ),
                    )
                  else if (_leaderboardEntries.isEmpty)
                    const Expanded(
                      child: EmptyStateWidget(
                        message: 'No rankings computed yet.',
                        icon: Icons.hourglass_empty_rounded,
                      ),
                    )
                  else
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            // Podium
                            Container(
                              color: Colors.white,
                              padding: const EdgeInsets.fromLTRB(
                                  20, 16, 20, 24),
                              child: Column(
                                children: [
                                  const Row(
                                    children: [
                                      Icon(Icons.emoji_events_rounded,
                                          color: AppTheme.warning, size: 18),
                                      SizedBox(width: 6),
                                      Text('Top 3',
                                          style: TextStyle(
                                              color: AppTheme.textPrimary,
                                              fontSize: 15,
                                              fontWeight: FontWeight.w600)),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.end,
                                    mainAxisAlignment:
                                        MainAxisAlignment.center,
                                    children: [
                                      if (_leaderboardEntries.length > 1)
                                        _podium(
                                            _leaderboardEntries[1], 2, 80),
                                      const SizedBox(width: 12),
                                      if (_leaderboardEntries.isNotEmpty)
                                        _podium(
                                            _leaderboardEntries[0], 1, 100),
                                      const SizedBox(width: 12),
                                      if (_leaderboardEntries.length > 2)
                                        _podium(
                                            _leaderboardEntries[2], 3, 65),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            // Full ranking list
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  const Padding(
                                    padding:
                                        EdgeInsets.symmetric(vertical: 12),
                                    child: Text('All Rankings',
                                        style: TextStyle(
                                            color: AppTheme.textPrimary,
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600)),
                                  ),
                                  ...List.generate(
                                    _leaderboardEntries.length,
                                    (i) => _rankRow(
                                            _leaderboardEntries[i], i + 1)
                                        .animate()
                                        .fadeIn(
                                            delay: Duration(
                                                milliseconds: i * 60)),
                                  ),
                                  const SizedBox(height: 20),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }

  Widget _podium(Map<String, dynamic> entry, int rank, double height) {
    final podiumColors = [
      AppTheme.warning,
      AppTheme.textSecondary,
      AppTheme.info
    ];
    final c = podiumColors[rank - 1];
    final teamName = entry['teamName'] ?? '';
    final score = (entry['score'] as num?)?.toDouble() ?? 0.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            gradient: rank == 1
                ? AppTheme.primaryGradient
                : null,
            color: rank != 1 ? c.withValues(alpha: 0.1) : null,
            shape: BoxShape.circle,
            border: Border.all(color: c.withValues(alpha: 0.5), width: 2),
          ),
          child: Center(
            child: Text(
              teamName.isNotEmpty ? teamName[0].toUpperCase() : '?',
              style: TextStyle(
                color: rank == 1 ? Colors.white : c,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          width: 80,
          child: Text(
            teamName,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 11,
                fontWeight: FontWeight.w600),
          ),
        ),
        Text(
          '${score.toStringAsFixed(0)} pts',
          style: TextStyle(color: c, fontSize: 11, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 6),
        Container(
          width: 80,
          height: height,
          decoration: BoxDecoration(
            color: c.withValues(alpha: 0.1),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
            border: Border.all(color: c.withValues(alpha: 0.3)),
          ),
          child: Center(
            child: Text(
              '#$rank',
              style: TextStyle(
                  color: c,
                  fontSize: 20,
                  fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    ).animate().fadeIn(duration: 400.ms).scale(begin: const Offset(0.8, 0.8));
  }

  Widget _rankRow(Map<String, dynamic> entry, int rank) {
    final teamName = entry['teamName'] ?? '';
    final members = List<String>.from(entry['members'] ?? []);
    final score = (entry['score'] as num?)?.toDouble() ?? 0.0;
    final isTop3 = rank <= 3;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isTop3 ? AppColors.primaryLight : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: isTop3
                ? AppTheme.primaryPurple.withValues(alpha: 0.25)
                : AppColors.divider),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: isTop3 ? AppTheme.primaryPurple : AppColors.bgSurface,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                '#$rank',
                style: TextStyle(
                    color: isTop3 ? Colors.white : AppTheme.textSecondary,
                    fontWeight: FontWeight.bold,
                    fontSize: 12),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  teamName,
                  style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 14),
                ),
                if (members.isNotEmpty)
                  Text(
                    members.join(', '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: AppTheme.textSecondary, fontSize: 11),
                  ),
              ],
            ),
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppTheme.primaryPurple.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${score.toStringAsFixed(0)} pts',
              style: const TextStyle(
                  color: AppTheme.primaryPurple,
                  fontWeight: FontWeight.bold,
                  fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
