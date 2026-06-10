import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../models/models.dart';
import '../../services/firestore_service.dart';
import '../../services/prefs_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/widgets.dart';

class TeamRequestsScreen extends StatefulWidget {
  const TeamRequestsScreen({super.key});

  @override
  State<TeamRequestsScreen> createState() => _TeamRequestsScreenState();
}

class _TeamRequestsScreenState extends State<TeamRequestsScreen> {
  bool _loading = true;
  List<Map<String, dynamic>> _allRequests = [];

  @override
  void initState() {
    super.initState();
    _loadPendingRequests();
  }

  Future<void> _loadPendingRequests() async {
    setState(() => _loading = true);
    try {
      final uid = PrefsService.uid;
      
      // Get all teams where current user is leader
      final teams = await FirestoreService.streamMyTeams(uid).first;
      final leaderTeams = teams.where((t) => t.leaderId == uid).toList();

      _allRequests.clear();

      for (final team in leaderTeams) {
        if (team.pendingMemberIds.isEmpty) continue;

        // Fetch details for each pending member
        for (int i = 0; i < team.pendingMemberIds.length; i++) {
          final memberId = team.pendingMemberIds[i];
          final memberName = team.pendingMemberNames[i];

          try {
            final userDoc = await FirestoreService.getUser(memberId);
            _allRequests.add({
              'teamId': team.id,
              'teamName': team.name,
              'memberId': memberId,
              'memberName': memberName,
              'rollNumber': userDoc?.rollNumber ?? '',
              'department': userDoc?.department ?? '',
              'team': team,
            });
          } catch (_) {
            // Use available data
            _allRequests.add({
              'teamId': team.id,
              'teamName': team.name,
              'memberId': memberId,
              'memberName': memberName,
              'rollNumber': '',
              'department': '',
              'team': team,
            });
          }
        }
      }

      if (mounted) {
        setState(() => _loading = false);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load requests: $e'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    }
  }

  Future<void> _approveRequest(
    String teamId,
    String memberId,
    String memberName,
  ) async {
    try {
      // Get the team to check capacity
      final team = _allRequests
          .firstWhere((r) => r['teamId'] == teamId)['team'] as TeamModel;

      if (team.memberIds.length >= team.maxSize) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Cannot accept. Team is already full.'),
              backgroundColor: AppTheme.error,
            ),
          );
        }
        return;
      }

      await FirestoreService.approveTeamMember(teamId, memberId, memberName);

      // Fetch user details for registration
      String rollNumber = '';
      String department = '';
      try {
        final userDoc = await FirestoreService.getUser(memberId);
        if (userDoc != null) {
          rollNumber = userDoc.rollNumber;
          department = userDoc.department;
        }
      } catch (_) {
        // Continue with empty defaults
      }

      // Create registration
      final registration = RegistrationModel(
        id: '',
        userId: memberId,
        userName: memberName,
        rollNumber: rollNumber,
        department: department,
        eventId: team.eventId,
        eventName: team.eventName,
        teamId: teamId,
        teamName: team.name,
        registeredAt: DateTime.now(),
        status: 'confirmed',
      );
      await FirestoreService.registerForEvent(registration);

      // Send notification
      await FirestoreService.sendNotification(
        NotificationModel(
          id: '',
          title: 'Request Accepted',
          message: 'Your request to join "${team.name}" has been accepted.',
          type: 'success',
          createdAt: DateTime.now(),
          isRead: false,
          targetUid: memberId,
        ),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Request accepted!'),
            backgroundColor: AppTheme.success,
          ),
        );
        _loadPendingRequests();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to accept request: $e'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    }
  }

  Future<void> _rejectRequest(
    String teamId,
    String memberId,
    String memberName,
  ) async {
    try {
      final team = _allRequests
          .firstWhere((r) => r['teamId'] == teamId)['team'] as TeamModel;

      await FirestoreService.rejectTeamMember(teamId, memberId, memberName);

      // Send notification
      await FirestoreService.sendNotification(
        NotificationModel(
          id: '',
          title: 'Request Rejected',
          message: 'Your request to join "${team.name}" has been rejected.',
          type: 'error',
          createdAt: DateTime.now(),
          isRead: false,
          targetUid: memberId,
        ),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Request rejected!'),
            backgroundColor: AppTheme.warning,
          ),
        );
        _loadPendingRequests();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to reject request: $e'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
        child: SafeArea(
          child: _loading
              ? const Center(child: LoadingWidget())
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(
                              Icons.arrow_back_ios_new,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          const Expanded(
                            child: Text(
                              'Team Join Requests',
                              style: TextStyle(
                                color: AppTheme.textPrimary,
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (_allRequests.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryPurple.withValues(
                                  alpha: 0.2,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${_allRequests.length}',
                                style: const TextStyle(
                                  color: AppTheme.primaryPurple,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                    // Requests List
                    _allRequests.isEmpty
                        ? Expanded(
                            child: Center(
                              child: EmptyStateWidget(
                                message: 'No pending join requests',
                                icon: Icons.mail_outline,
                              ),
                            ),
                          )
                        : Expanded(
                            child: ListView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              itemCount: _allRequests.length,
                              itemBuilder: (context, index) {
                                final request = _allRequests[index];
                                return _RequestCard(
                                  teamName: request['teamName'],
                                  studentName: request['memberName'],
                                  rollNumber: request['rollNumber'],
                                  department: request['department'],
                                  onApprove: () => _approveRequest(
                                    request['teamId'],
                                    request['memberId'],
                                    request['memberName'],
                                  ),
                                  onReject: () => _rejectRequest(
                                    request['teamId'],
                                    request['memberId'],
                                    request['memberName'],
                                  ),
                                ).animate().fadeIn(
                                      delay: (index * 50).ms,
                                    );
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

class _RequestCard extends StatelessWidget {
  final String teamName;
  final String studentName;
  final String rollNumber;
  final String department;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  const _RequestCard({
    required this.teamName,
    required this.studentName,
    required this.rollNumber,
    required this.department,
    required this.onApprove,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.primaryPurple.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Team name
          Row(
            children: [
              Icon(
                Icons.group_rounded,
                color: AppTheme.primaryPurple,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Team: $teamName',
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Student info grid
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Student',
                      style: TextStyle(
                        color: AppTheme.textSecondary.withValues(alpha: 0.7),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      studentName,
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Roll No.',
                      style: TextStyle(
                        color: AppTheme.textSecondary.withValues(alpha: 0.7),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      rollNumber.isNotEmpty ? rollNumber : '—',
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Department',
                      style: TextStyle(
                        color: AppTheme.textSecondary.withValues(alpha: 0.7),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      department.isNotEmpty ? department : '—',
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Action buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onReject,
                  icon: const Icon(Icons.close, size: 16),
                  label: const Text('Reject'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.redAccent,
                    side: const BorderSide(color: Colors.redAccent),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onApprove,
                  icon: const Icon(Icons.check, size: 16),
                  label: const Text('Accept'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.success,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
