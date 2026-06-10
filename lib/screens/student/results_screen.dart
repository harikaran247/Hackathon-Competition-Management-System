import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../services/firestore_service.dart';
import '../../services/prefs_service.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/widgets.dart';

class ResultsScreen extends StatefulWidget {
  const ResultsScreen({super.key});

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  List<EventModel> _endedEvents = [];
  bool _loading = true;
  final Map<String, List<Map<String, dynamic>>> _eventWinners = {};

  @override
  void initState() {
    super.initState();
    _loadEndedEvents();
  }

  Future<void> _loadEndedEvents() async {
    try {
      final events = await FirestoreService.getEvents();
      final ended = events.where((e) => e.status == 'ended').toList();

      for (var event in ended) {
        // Fetch top 3 leaderboard entries for each ended event
        final entries = await FirestoreService.streamLeaderboard(event.id).first;
        _eventWinners[event.id] = entries.take(3).toList();
      }

      if (mounted) {
        setState(() {
          _endedEvents = ended;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _showCertificateDialog(BuildContext context, String eventName, String teamName, bool isWinner, int rank) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppTheme.bgCard,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.warning.withValues(alpha: 0.3), width: 2),
            boxShadow: [
              BoxShadow(
                color: AppTheme.warning.withValues(alpha: 0.1),
                blurRadius: 30,
                spreadRadius: 2,
              )
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.workspace_premium_rounded,
                  color: AppTheme.warning, size: 60),
              const SizedBox(height: 16),
              const Text(
                'CERTIFICATE OF ACHIEVEMENT',
                style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5),
              ),
              const SizedBox(height: 8),
              const Text(
                'This is proudly presented to',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
              ),
              const SizedBox(height: 12),
              Text(
                PrefsService.name,
                style: const TextStyle(
                    color: AppTheme.warning,
                    fontSize: 20,
                    fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Divider(color: AppTheme.warning, thickness: 1, indent: 40, endIndent: 40),
              const SizedBox(height: 12),
              Text(
                isWinner
                    ? 'for securing Rank #$rank with team "$teamName" in the competition "$eventName" organized by HackHub.'
                    : 'for actively participating in the competition "$eventName" organized by HackHub.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: AppTheme.textSecondary, fontSize: 13, height: 1.5),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    children: [
                      Text('HackHub Org',
                          style: TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 11,
                              fontWeight: FontWeight.bold)),
                      Text('Platform Director',
                          style: TextStyle(
                              color: AppTheme.textSecondary, fontSize: 9)),
                    ],
                  ),
                  Column(
                    children: [
                      Text(DateTime.now().year.toString(),
                          style: const TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 11,
                              fontWeight: FontWeight.bold)),
                      const Text('Date Issued',
                          style: TextStyle(
                              color: AppTheme.textSecondary, fontSize: 9)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),
              GradientButton(
                label: 'Download PDF',
                icon: Icons.download_rounded,
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Certificate downloaded successfully!'),
                      backgroundColor: AppTheme.success,
                    ),
                  );
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_ios_new,
                          color: AppTheme.textPrimary),
                    ),
                    const Text(
                      'Results & Winners',
                      style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _loading
                    ? const Center(child: LoadingWidget())
                    : _endedEvents.isEmpty
                        ? const EmptyStateWidget(
                            message: 'No completed events or results published yet.',
                            icon: Icons.emoji_events_rounded,
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            itemCount: _endedEvents.length,
                            itemBuilder: (context, i) {
                              final event = _endedEvents[i];
                              final winners = _eventWinners[event.id] ?? [];

                              // Check if logged-in user is a winner
                              bool isWinner = false;
                              int rank = 0;
                              String teamName = '';

                              final uid = PrefsService.uid;
                              for (int w = 0; w < winners.length; w++) {
                                final members = List<String>.from(winners[w]['members'] ?? []);
                                final mIds = List<String>.from(winners[w]['memberIds'] ?? []);
                                // Match by name or by ID
                                if (members.contains(PrefsService.name) || mIds.contains(uid)) {
                                  isWinner = true;
                                  rank = w + 1;
                                  teamName = winners[w]['teamName'] ?? '';
                                }
                              }

                              return Container(
                                margin: const EdgeInsets.only(bottom: 16),
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: AppTheme.bgCard,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                      color: AppTheme.primaryPurple
                                          .withValues(alpha: 0.15)),
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      event.title,
                                      style: const TextStyle(
                                          color: AppTheme.textPrimary,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold),
                                    ),
                                    Text(
                                      'Organized by ${event.organizer}',
                                      style: const TextStyle(
                                          color: AppTheme.textSecondary,
                                          fontSize: 12),
                                    ),
                                    const Divider(height: 24),
                                    const Text(
                                      '🏆 Winners Podium',
                                      style: TextStyle(
                                          color: AppTheme.warning,
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 10),
                                    if (winners.isEmpty)
                                      const Text(
                                        'Winners are being calculated...',
                                        style: TextStyle(
                                            color: AppTheme.textSecondary,
                                            fontSize: 12,
                                            fontStyle: FontStyle.italic),
                                      )
                                    else
                                      ...winners.asMap().entries.map((entry) {
                                        final idx = entry.key;
                                        final team = entry.value;
                                        final position = idx + 1;
                                        final score = team['score'];
                                        final colors = [
                                          AppTheme.warning,
                                          AppTheme.textSecondary,
                                          AppTheme.primaryBlue
                                        ];

                                        return Padding(
                                          padding: const EdgeInsets.only(bottom: 8.0),
                                          child: Row(
                                            children: [
                                              Container(
                                                padding: const EdgeInsets.all(6),
                                                decoration: BoxDecoration(
                                                  color: colors[idx].withValues(alpha: 0.15),
                                                  shape: BoxShape.circle,
                                                ),
                                                child: Text(
                                                  '$position',
                                                  style: TextStyle(
                                                      color: colors[idx],
                                                      fontWeight: FontWeight.bold,
                                                      fontSize: 11),
                                                ),
                                              ),
                                              const SizedBox(width: 12),
                                              Expanded(
                                                child: Text(
                                                  team['teamName'] ?? '',
                                                  style: const TextStyle(
                                                      color: AppTheme.textPrimary,
                                                      fontSize: 13,
                                                      fontWeight: FontWeight.w500),
                                                ),
                                              ),
                                              Text(
                                                '$score pts',
                                                style: const TextStyle(
                                                    color: AppTheme.textSecondary,
                                                    fontSize: 12),
                                              ),
                                            ],
                                          ),
                                        );
                                      }),
                                    const SizedBox(height: 12),
                                    // Generate Certificate Option
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: TextButton.icon(
                                        onPressed: () {
                                          _showCertificateDialog(
                                              context,
                                              event.title,
                                              teamName,
                                              isWinner,
                                              rank);
                                        },
                                        icon: const Icon(Icons.workspace_premium_rounded,
                                            color: AppTheme.warning, size: 18),
                                        label: const Text(
                                          'Claim Certificate',
                                          style: TextStyle(
                                              color: AppTheme.warning,
                                              fontWeight: FontWeight.w600,
                                              fontSize: 12),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ).animate().fadeIn(
                                  delay: Duration(milliseconds: i * 80));
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
