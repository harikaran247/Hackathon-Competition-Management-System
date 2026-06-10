import 'dart:math';
import 'package:flutter/material.dart';
import '../../services/firestore_service.dart';
import '../../services/prefs_service.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/widgets.dart';

class CreateTeamScreen extends StatefulWidget {
  const CreateTeamScreen({super.key});

  @override
  State<CreateTeamScreen> createState() => _CreateTeamScreenState();
}

class _CreateTeamScreenState extends State<CreateTeamScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  List<EventModel> _events = [];
  EventModel? _selectedEvent;
  int _maxSize = 4;
  bool _loadingEvents = true;
  bool _submitting = false;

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
          // Filter out ended events and single-member competitions
          _events = events
              .where((e) =>
                  e.status != 'ended' &&
                  e.maxTeamSize > 1) // Only show team-based events
              .toList();
          if (_events.isNotEmpty) {
            _selectedEvent = _events.first;
            _maxSize = _selectedEvent!.maxTeamSize;
          }
          _loadingEvents = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _loadingEvents = false);
      }
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  String _generateJoinCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final rnd = Random();
    return List.generate(6, (i) => chars[rnd.nextInt(chars.length)]).join();
  }

  Future<void> _createTeam() async {
    if (!_formKey.currentState!.validate() || _selectedEvent == null) return;

    setState(() => _submitting = true);

    final uid = PrefsService.uid;
    final userName = PrefsService.name;
    final rollNumber = PrefsService.rollNumber;
    final dept = PrefsService.dept;
    final joinCode = _generateJoinCode();

    final team = TeamModel(
      id: '',
      name: _nameCtrl.text.trim(),
      eventId: _selectedEvent!.id,
      eventName: _selectedEvent!.title,
      leaderId: uid,
      leaderName: userName,
      memberIds: [uid],
      memberNames: [userName],
      pendingMemberIds: [],
      pendingMemberNames: [],
      maxSize: _maxSize,
      status: 'active',
      joinCode: joinCode,
    );

    try {
      final teamId = await FirestoreService.createTeam(team);
      // Automatically register the user for the event as well
      final reg = RegistrationModel(
        id: '',
        userId: uid,
        userName: userName,
        rollNumber: rollNumber,
        department: dept,
        eventId: _selectedEvent!.id,
        eventName: _selectedEvent!.title,
        teamId: teamId,
        teamName: team.name,
        registeredAt: DateTime.now(),
        status: 'confirmed',
      );
      await FirestoreService.registerForEvent(reg);

      // Create confirmation notification
      final notification = NotificationModel(
        id: '',
        title: 'Team Created',
        message:
            'You successfully created the team "${team.name}" for ${_selectedEvent!.title}. Join code: $joinCode',
        type: 'success',
        createdAt: DateTime.now(),
        isRead: false,
        targetUid: uid,
      );
      await FirestoreService.sendNotification(notification);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Team "${team.name}" created! Join Code: $joinCode'),
            backgroundColor: AppTheme.success,
            duration: const Duration(seconds: 5),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to create team: $e'),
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
          child: _loadingEvents
              ? const Center(child: LoadingWidget())
              : SingleChildScrollView(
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
                              'Create Team',
                              style: TextStyle(
                                color: AppTheme.textPrimary,
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        if (_events.isEmpty) ...[
                          const Center(
                            child: EmptyStateWidget(
                              message: 'No events available to register for.',
                              icon: Icons.event_busy_rounded,
                            ),
                          ),
                        ] else ...[
                          CustomTextField(
                            label: 'Team Name',
                            controller: _nameCtrl,
                            prefixIcon: Icons.group_rounded,
                            validator: (v) =>
                                v!.isEmpty ? 'Enter a team name' : null,
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'Select Event',
                            style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: AppTheme.bgCard2,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppTheme.primaryPurple.withValues(
                                  alpha: 0.3,
                                ),
                              ),
                            ),
                            child: DropdownButton<EventModel>(
                              value: _selectedEvent,
                              isExpanded: true,
                              dropdownColor: AppTheme.bgCard2,
                              style: const TextStyle(
                                color: AppTheme.textPrimary,
                              ),
                              underline: const SizedBox(),
                              items: _events
                                  .map(
                                    (e) => DropdownMenuItem(
                                      value: e,
                                      child: Text(e.title),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) {
                                  setState(() {
                                    _selectedEvent = v;
                                    _maxSize = v.maxTeamSize;
                                  });
                                }
                              },
                            ),
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Max Team Size',
                                  style: TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              Row(
                                children: [
                                  IconButton(
                                    onPressed: () {
                                      if (_maxSize > 2) {
                                        setState(() => _maxSize--);
                                      }
                                    },
                                    icon: const Icon(
                                      Icons.remove_circle_outline,
                                      color: AppTheme.primaryPurple,
                                    ),
                                  ),
                                  Text(
                                    '$_maxSize',
                                    style: const TextStyle(
                                      color: AppTheme.textPrimary,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () {
                                      if (_selectedEvent != null &&
                                          _maxSize <
                                              _selectedEvent!.maxTeamSize) {
                                        setState(() => _maxSize++);
                                      }
                                    },
                                    icon: const Icon(
                                      Icons.add_circle_outline,
                                      color: AppTheme.primaryPurple,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 32),
                          GradientButton(
                            label: 'Create Team',
                            icon: Icons.group_add_rounded,
                            isLoading: _submitting,
                            onPressed: _createTeam,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}
