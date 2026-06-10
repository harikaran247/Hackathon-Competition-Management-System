import 'package:flutter/material.dart';
import '../../services/firestore_service.dart';
import '../../services/prefs_service.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/widgets.dart';

class JoinTeamScreen extends StatefulWidget {
  const JoinTeamScreen({super.key});

  @override
  State<JoinTeamScreen> createState() => _JoinTeamScreenState();
}

class _JoinTeamScreenState extends State<JoinTeamScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeCtrl = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }

  Future<void> _joinTeam() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);
    final code = _codeCtrl.text.trim().toUpperCase();
    final uid = PrefsService.uid;
    final userName = PrefsService.name;

    try {
      final team = await FirestoreService.getTeamByCode(code);
      if (team == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Invalid Team Code. No team found.'),
              backgroundColor: AppTheme.error,
            ),
          );
        }
        return;
      }

      if (team.memberIds.contains(uid)) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('You are already a member of this team.'),
              backgroundColor: AppTheme.warning,
            ),
          );
        }
        return;
      }

      if (team.pendingMemberIds.contains(uid)) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('You have already requested to join this team.'),
              backgroundColor: AppTheme.warning,
            ),
          );
        }
        return;
      }

      if (team.memberIds.length >= team.maxSize) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('This team has reached its maximum size.'),
              backgroundColor: AppTheme.error,
            ),
          );
        }
        return;
      }

      await FirestoreService.requestToJoinTeam(team.id, uid, userName);

      final notification = NotificationModel(
        id: '',
        title: 'Join Request',
        message:
            '$userName wants to join your team "${team.name}" for ${team.eventName}.',
        type: 'info',
        createdAt: DateTime.now(),
        isRead: false,
        targetUid: team.leaderId,
      );
      await FirestoreService.sendNotification(notification);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Join request sent to the team leader.'),
            backgroundColor: AppTheme.success,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to join team: $e'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(
                          Icons.arrow_back_ios_new,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const Text(
                        'Join Team',
                        style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  CustomTextField(
                    label: 'Enter Join Code',
                    controller: _codeCtrl,
                    prefixIcon: Icons.vpn_key_rounded,
                    hint: 'e.g. X8J9KL',
                    validator: (v) =>
                        v!.trim().isEmpty ? 'Enter a join code' : null,
                  ),
                  const SizedBox(height: 16),
                  GradientButton(
                    label: 'Join Team',
                    icon: Icons.login_rounded,
                    isLoading: _submitting,
                    onPressed: _joinTeam,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
