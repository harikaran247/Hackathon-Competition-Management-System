import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../services/firestore_service.dart';
import '../../services/prefs_service.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/widgets.dart';
import 'create_team_screen.dart';
import 'join_team_screen.dart';
import 'upload_project_screen.dart';

class EventDetailsScreen extends StatefulWidget {
  final EventModel event;

  const EventDetailsScreen({super.key, required this.event});

  @override
  State<EventDetailsScreen> createState() => _EventDetailsScreenState();
}

class _EventDetailsScreenState extends State<EventDetailsScreen> {
  bool _loading = true;
  bool _isRegistered = false;
  bool _registering = false;
  RegistrationModel? _userRegistration;

  @override
  void initState() {
    super.initState();
    _checkRegistration();
  }

  Future<void> _checkRegistration() async {
    final uid = PrefsService.uid;
    try {
      final regs = await FirestoreService.streamMyRegistrations(uid).first;
      final match = regs.where((r) => r.eventId == widget.event.id).toList();
      if (mounted) {
        setState(() {
          _isRegistered = match.isNotEmpty;
          if (_isRegistered) {
            _userRegistration = match.first;
          }
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Color get _statusColor {
    switch (widget.event.status) {
      case 'active':
        return AppTheme.success;
      case 'upcoming':
        return AppTheme.warning;
      default:
        return AppTheme.textSecondary;
    }
  }

  Future<void> _registerSolo() async {
    setState(() => _registering = true);
    final uid = PrefsService.uid;
    final name = PrefsService.name;
    final rollNumber = PrefsService.rollNumber;
    final dept = PrefsService.dept;

    final reg = RegistrationModel(
      id: '',
      userId: uid,
      userName: name,
      rollNumber: rollNumber,
      department: dept,
      eventId: widget.event.id,
      eventName: widget.event.title,
      registeredAt: DateTime.now(),
      status: 'confirmed',
    );

    try {
      await FirestoreService.registerForEvent(reg);
      final notification = NotificationModel(
        id: '',
        title: 'Registration Confirmed',
        message: 'You have successfully registered for the event "${widget.event.title}".',
        type: 'success',
        createdAt: DateTime.now(),
        isRead: false,
        targetUid: uid,
      );
      await FirestoreService.sendNotification(notification);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Registered successfully!'),
            backgroundColor: AppTheme.success,
          ),
        );
        _checkRegistration();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Registration failed: $e'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _registering = false);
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
                  children: [
                    // Header
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: const BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.vertical(
                            bottom: Radius.circular(24)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.arrow_back_ios_new,
                                color: Colors.white),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  widget.event.type.toUpperCase(),
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: _statusColor.withValues(alpha: 0.3),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  widget.event.statusLabel.toUpperCase(),
                                  style: TextStyle(
                                      color: _statusColor,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            widget.event.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'by ${widget.event.organizer}',
                            style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.8),
                                fontSize: 13),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(),

                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Stats Row
                            Row(
                              children: [
                                _statCard(
                                    Icons.emoji_events_rounded, widget.event.prize, 'Prize'),
                                const SizedBox(width: 12),
                                _statCard(Icons.people_rounded,
                                    '${widget.event.registrations}', 'Registered'),
                                const SizedBox(width: 12),
                                _statCard(Icons.group_rounded,
                                    '${widget.event.maxTeamSize}', 'Max Size'),
                              ],
                            ).animate().fadeIn(delay: 100.ms),
                            const SizedBox(height: 24),

                            _section('About Event', widget.event.description)
                                .animate()
                                .fadeIn(delay: 200.ms),
                            const SizedBox(height: 20),

                            _sectionHeader('Timeline'),
                            const SizedBox(height: 10),
                            _timelineItem(Icons.play_circle_rounded, 'Start Date',
                                widget.event.startDate, AppTheme.success),
                            _timelineItem(Icons.stop_circle_rounded, 'End Date',
                                widget.event.endDate, AppTheme.error),

                            const SizedBox(height: 20),
                            _sectionHeader('Tags'),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: widget.event.tags
                                  .map((t) => Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 14, vertical: 6),
                                        decoration: BoxDecoration(
                                          gradient: AppTheme.primaryGradient,
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        child: Text(t,
                                            style: const TextStyle(
                                                color: Colors.white, fontSize: 12)),
                                      ))
                                  .toList(),
                            ).animate().fadeIn(delay: 300.ms),
                            const SizedBox(height: 32),

                            // Dynamic Actions depending on registration state
                            _buildActionSection().animate().fadeIn(delay: 350.ms),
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

  Widget _buildActionSection() {
    if (widget.event.status == 'ended') {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.textSecondary.withValues(alpha: 0.2)),
        ),
        child: const Center(
          child: Text(
            'This event has ended.',
            style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 14,
                fontWeight: FontWeight.w500),
          ),
        ),
      );
    }

    if (_isRegistered) {
      return Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: AppTheme.success.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.success.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.check_circle_rounded, color: AppTheme.success),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    (_userRegistration?.teamName?.isNotEmpty ?? false)
                        ? 'Registered as part of Team "${_userRegistration!.teamName}"'
                        : 'Registered as ${_userRegistration?.userName ?? 'you'}${(_userRegistration?.rollNumber ?? '').isNotEmpty ? ' (${_userRegistration!.rollNumber})' : ''}',
                    style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),
          if (widget.event.status == 'active')
            GradientButton(
              label: 'Submit Project',
              icon: Icons.upload_file_rounded,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => UploadProjectScreen(event: widget.event),
                  ),
                );
              },
            ),
        ],
      );
    }

    // Not registered yet
    if (widget.event.maxTeamSize == 1) {
      // Direct solo registration
      return GradientButton(
        label: 'Register Solo',
        icon: Icons.how_to_reg_rounded,
        isLoading: _registering,
        onPressed: _registerSolo,
      );
    } else {
      // Team registration
      return Column(
        children: [
          GradientButton(
            label: 'Register by Creating Team',
            icon: Icons.group_add_rounded,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CreateTeamScreen()),
              ).then((_) => _checkRegistration());
            },
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 52),
              side: const BorderSide(color: AppTheme.primaryPurple),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const JoinTeamScreen()),
              ).then((_) => _checkRegistration());
            },
            icon: const Icon(Icons.group_rounded, color: AppTheme.primaryPurple),
            label: const Text(
              'Join Existing Team via Code',
              style: TextStyle(color: AppTheme.primaryPurple, fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      );
    }
  }

  Widget _statCard(IconData icon, String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.primaryPurple.withValues(alpha: 0.1)),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppTheme.primaryPurple, size: 22),
            const SizedBox(height: 6),
            Text(value,
                style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 14)),
            Text(label,
                style: const TextStyle(
                    color: AppTheme.textSecondary, fontSize: 11)),
          ],
        ),
      ),
    );
  }

  Widget _section(String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader(title),
        const SizedBox(height: 8),
        Text(content,
            style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 14,
                height: 1.6)),
      ],
    );
  }

  Widget _sectionHeader(String title) {
    return Text(title,
        style: const TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 15,
            fontWeight: FontWeight.bold));
  }

  Widget _timelineItem(
      IconData icon, String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(
                      color: AppTheme.textSecondary, fontSize: 11)),
              Text(value,
                  style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.w500)),
            ],
          ),
        ],
      ),
    );
  }
}
