import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/models.dart';
import '../../services/firestore_service.dart';
import '../../services/prefs_service.dart';
import '../../theme/app_theme.dart';

class TeamDetailsScreen extends StatelessWidget {
  final TeamModel team;

  const TeamDetailsScreen({super.key, required this.team});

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
                      icon: const Icon(
                        Icons.arrow_back_ios_new,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const Text(
                      'Team Details',
                      style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    if (PrefsService.uid == team.leaderId ||
                        PrefsService.role == 'admin')
                      IconButton(
                        onPressed: () => _confirmDeleteTeam(context),
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.redAccent,
                        ),
                        tooltip: 'Delete Team',
                      ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Column(
                          children: [
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                gradient: AppTheme.primaryGradient,
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppTheme.primaryPurple.withValues(
                                      alpha: 0.3,
                                    ),
                                    blurRadius: 20,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.group_rounded,
                                color: Colors.white,
                                size: 40,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              team.name,
                              style: const TextStyle(
                                color: AppTheme.textPrimary,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              team.eventName,
                              style: const TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.bgCard,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppTheme.primaryPurple.withValues(
                              alpha: 0.15,
                            ),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _infoRow(
                              'Status',
                              team.status.toUpperCase(),
                              team.status == 'active'
                                  ? AppTheme.success
                                  : AppTheme.textSecondary,
                            ),
                            if (PrefsService.uid == team.leaderId) ...[
                              const Divider(height: 24),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Join Code',
                                    style: TextStyle(
                                      color: AppTheme.textSecondary,
                                      fontSize: 13,
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      Text(
                                        team.joinCode,
                                        style: const TextStyle(
                                          color: AppTheme.textPrimary,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 1.5,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      IconButton(
                                        constraints: const BoxConstraints(),
                                        padding: EdgeInsets.zero,
                                        icon: const Icon(
                                          Icons.copy_rounded,
                                          color: AppTheme.primaryPurple,
                                          size: 18,
                                        ),
                                        onPressed: () {
                                          Clipboard.setData(
                                            ClipboardData(text: team.joinCode),
                                          );
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'Join code copied to clipboard!',
                                              ),
                                              backgroundColor: AppTheme.success,
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                            const Divider(height: 24),
                            _infoRow(
                              'Capacity',
                              '${team.memberNames.length} / ${team.maxSize} Members',
                              AppTheme.textPrimary,
                            ),
                            if (PrefsService.uid == team.leaderId &&
                                team.pendingMemberIds.isNotEmpty) ...[
                              const Divider(height: 24),
                              const Text(
                                'Pending Requests',
                                style: TextStyle(
                                  color: AppTheme.textPrimary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Column(
                                children: List.generate(
                                  team.pendingMemberNames.length,
                                  (index) {
                                    final name = team.pendingMemberNames[index];
                                    final id = team.pendingMemberIds[index];
                                    return Container(
                                      margin: const EdgeInsets.only(bottom: 10),
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                        color: AppTheme.bgCard,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Row(
                                        children: [
                                          CircleAvatar(
                                            radius: 18,
                                            backgroundColor: AppTheme
                                                .primaryPurple
                                                .withValues(alpha: 0.15),
                                            child: Text(
                                              name.isNotEmpty
                                                  ? name[0].toUpperCase()
                                                  : '?',
                                              style: const TextStyle(
                                                color: AppTheme.primaryPurple,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Text(
                                              name,
                                              style: const TextStyle(
                                                color: AppTheme.textPrimary,
                                                fontSize: 14,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                          IconButton(
                                            onPressed: () => _rejectJoinRequest(
                                              context,
                                              id,
                                              name,
                                            ),
                                            icon: const Icon(
                                              Icons.close_rounded,
                                              color: Colors.redAccent,
                                            ),
                                            tooltip: 'Reject request',
                                          ),
                                          IconButton(
                                            onPressed: () =>
                                                _approveJoinRequest(
                                                  context,
                                                  id,
                                                  name,
                                                ),
                                            icon: const Icon(
                                              Icons.check_rounded,
                                              color: AppTheme.success,
                                            ),
                                            tooltip: 'Accept request',
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),
                      const Text(
                        'Team Members',
                        style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: team.memberNames.length,
                        itemBuilder: (context, index) {
                          final name = team.memberNames[index];
                          final id = team.memberIds[index];
                          final isLeader = id == team.leaderId;
                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppTheme.bgCard,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 18,
                                  backgroundColor: AppTheme.primaryPurple
                                      .withValues(alpha: 0.15),
                                  child: Text(
                                    name[0].toUpperCase(),
                                    style: const TextStyle(
                                      color: AppTheme.primaryPurple,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    name,
                                    style: const TextStyle(
                                      color: AppTheme.textPrimary,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                if (isLeader)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppTheme.warning.withValues(
                                        alpha: 0.15,
                                      ),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Text(
                                      'LEADER',
                                      style: TextStyle(
                                        color: AppTheme.warning,
                                        fontSize: 9,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDeleteTeam(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Team'),
        content: const Text(
          'Are you sure you want to delete this team? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await FirestoreService.deleteTeam(team.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Team deleted successfully.'),
            backgroundColor: AppTheme.success,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to delete team: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  Future<void> _approveJoinRequest(
    BuildContext context,
    String userId,
    String userName,
  ) async {
    if (team.memberIds.length >= team.maxSize) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cannot accept request. Team is already full.'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
      return;
    }

    try {
      await FirestoreService.approveTeamMember(team.id, userId, userName);
      
      // Fetch user details to get rollNumber and department
      String rollNumber = '';
      String department = '';
      try {
        final userDoc = await FirestoreService.getUser(userId);
        if (userDoc != null) {
          rollNumber = userDoc.rollNumber;
          department = userDoc.department;
        }
      } catch (_) {
        // Use defaults if fetch fails
      }
      
      final registration = RegistrationModel(
        id: '',
        userId: userId,
        userName: userName,
        rollNumber: rollNumber,
        department: department,
        eventId: team.eventId,
        eventName: team.eventName,
        teamId: team.id,
        teamName: team.name,
        registeredAt: DateTime.now(),
        status: 'confirmed',
      );
      await FirestoreService.registerForEvent(registration);
      await FirestoreService.sendNotification(
        NotificationModel(
          id: '',
          title: 'Request Accepted',
          message: 'Your request to join "${team.name}" has been accepted.',
          type: 'success',
          createdAt: DateTime.now(),
          isRead: false,
          targetUid: userId,
        ),
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Team member accepted successfully.'),
            backgroundColor: AppTheme.success,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to accept request: $e'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    }
  }

  Future<void> _rejectJoinRequest(
    BuildContext context,
    String userId,
    String userName,
  ) async {
    try {
      await FirestoreService.rejectTeamMember(team.id, userId, userName);
      await FirestoreService.sendNotification(
        NotificationModel(
          id: '',
          title: 'Request Rejected',
          message: 'Your request to join "${team.name}" has been rejected.',
          type: 'warning',
          createdAt: DateTime.now(),
          isRead: false,
          targetUid: userId,
        ),
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Join request rejected.'),
            backgroundColor: AppTheme.warning,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to reject request: $e'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    }
  }

  Widget _infoRow(String label, String value, Color valueColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
        ),
        Text(
          value,
          style: TextStyle(
            color: valueColor,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
