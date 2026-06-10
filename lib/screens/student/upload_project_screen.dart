import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import '../../services/firestore_service.dart';
import '../../services/prefs_service.dart';
import '../../models/models.dart';

// ── Dark palette ──────────────────────────────────────────────────────────────
const _bg      = Color(0xFF0F172A);
const _surface = Color(0xFF1E293B);
const _border  = Color(0xFF334155);
const _purple  = Color(0xFF8B5CF6);
const _blue    = Color(0xFF3B82F6);
const _green   = Color(0xFF10B981);
const _red     = Color(0xFFEF4444);
const _amber   = Color(0xFFF59E0B);
const _t1      = Color(0xFFF1F5F9);
const _t2      = Color(0xFF94A3B8);
const _t3      = Color(0xFF475569);
const _grad    = LinearGradient(
  colors: [Color(0xFF8B5CF6), Color(0xFF3B82F6)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

class UploadProjectScreen extends StatefulWidget {
  final EventModel? event;
  const UploadProjectScreen({super.key, this.event});

  @override
  State<UploadProjectScreen> createState() => _UploadProjectScreenState();
}

class _UploadProjectScreenState extends State<UploadProjectScreen> {
  final _formKey      = GlobalKey<FormState>();
  final _titleCtrl    = TextEditingController();
  final _descCtrl     = TextEditingController();
  final _githubCtrl   = TextEditingController();
  final _driveCtrl    = TextEditingController();
  final _videoCtrl    = TextEditingController();

  // Data
  List<EventModel> _allEvents  = [];
  List<TeamModel>  _myTeams    = [];
  EventModel?      _selectedEvent;
  TeamModel?       _selectedTeam;

  // State
  bool _loadingData   = true;
  bool _submitting    = false;
  String _submitStatus = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final uid = PrefsService.uid;

    // Fetch ALL events — same source as dashboard & events page
    final allRaw = await FirestoreService.getEvents();

    // ── Debug logs ────────────────────────────────────────────────────────
    debugPrint('=== UploadProjectScreen._loadData ===');
    debugPrint('Total events from Firestore: ${allRaw.length}');
    for (final e in allRaw) {
      debugPrint('  Event: "${e.title}" | id: ${e.id} | status: "${e.status}" | type: "${e.type}"');
    }

    // Accept active + upcoming (case-insensitive) — same logic as dashboard
    final events = allRaw.where((e) {
      final s = e.status.trim().toLowerCase();
      return s == 'active' || s == 'upcoming';
    }).toList();

    debugPrint('Events after status filter (active/upcoming): ${events.length}');
    // ─────────────────────────────────────────────────────────────────────

    final teams = await FirestoreService.streamMyTeams(uid).first;

    if (!mounted) return;
    setState(() {
      _allEvents = events;

      if (widget.event != null) {
        _selectedEvent = allRaw.firstWhere(
          (e) => e.id == widget.event!.id,
          orElse: () => widget.event!,
        );
        _myTeams = teams
            .where((t) => t.eventId == widget.event!.id && t.leaderId == uid)
            .toList();
        if (_myTeams.isNotEmpty) _selectedTeam = _myTeams.first;
      } else {
        _myTeams = [];
        _selectedTeam = null;
        // Auto-select first event if only one available
        if (_allEvents.length == 1) _selectedEvent = _allEvents.first;
      }

      _loadingData = false;
    });
  }

  void _onEventChanged(EventModel? ev) {
    if (ev == null) return;
    setState(() {
      _selectedEvent = ev;
      _myTeams = [];
      _selectedTeam = null;
    });
    FirestoreService.streamMyTeams(PrefsService.uid).first.then((teams) {
      if (!mounted) return;
      setState(() {
        // Only teams where current user is the leader
        _myTeams = teams
            .where((t) => t.eventId == ev.id && t.leaderId == PrefsService.uid)
            .toList();
        _selectedTeam = _myTeams.isNotEmpty ? _myTeams.first : null;
      });
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedTeam == null) {
      _showSnack('Please select a team first.', isError: true); return;
    }
    if (_selectedEvent == null) {
      _showSnack('Please select an event first.', isError: true); return;
    }
    if (_githubCtrl.text.trim().isEmpty &&
        _driveCtrl.text.trim().isEmpty &&
        _videoCtrl.text.trim().isEmpty) {
      _showSnack('Provide at least one submission link: GitHub, Drive, or Demo.', isError: true);
      return;
    }

    setState(() { _submitting = true; _submitStatus = 'Saving submission...'; });

    try {
      final uid   = PrefsService.uid;
      final team  = _selectedTeam!;
      final event = _selectedEvent!;

      final submission = SubmissionModel(
        id: '',
        teamId:       team.id,
        teamName:     team.name,
        leaderId:     team.leaderId,
        leaderName:   team.leaderName,
        memberNames:  team.memberNames,
        eventId:      event.id,
        eventName:    event.title,
        eventType:    event.type,
        projectTitle: _titleCtrl.text.trim(),
        description:  _descCtrl.text.trim(),
        githubLink:   _githubCtrl.text.trim().isEmpty ? null : _githubCtrl.text.trim(),
        driveLink:    _driveCtrl.text.trim().isEmpty ? null : _driveCtrl.text.trim(),
        demoLink:     _videoCtrl.text.trim().isEmpty ? null : _videoCtrl.text.trim(),
        uploaderName: PrefsService.name,
        uploaderUid:  uid,
        submittedAt:  DateTime.now(),
        status:       'pending',
      );

      await FirestoreService.submitProject(submission);
      setState(() { _submitStatus = 'Sending notification...'; });

      // ── 3. Notification ───────────────────────────────────────────────
      await FirestoreService.sendNotification(NotificationModel(
        id: '',
        title: 'Project Submitted ✅',
        message: '"${_titleCtrl.text.trim()}" submitted for ${event.title}.',
        type: 'success',
        createdAt: DateTime.now(),
        isRead: false,
        targetUid: uid,
      ));

      setState(() { _submitStatus = 'Done!'; });

      if (mounted) {
        _showSnack('Project submitted successfully! 🎉');
        await Future.delayed(const Duration(milliseconds: 600));
        if (mounted) Navigator.pop(context);
      }
    } on FirebaseException catch (e) {
      String errorMessage = 'Submission failed (${e.code}): ${e.message}';
      if (e.code == 'unauthenticated') {
        errorMessage = 'Authentication required. Please log in and try again.';
      }
      _showSnack(errorMessage, isError: true);
    } catch (e) {
      _showSnack('$e', isError: true);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isError ? _red : _green,
      behavior: SnackBarBehavior.floating,
      duration: Duration(seconds: isError ? 5 : 3),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: _loadingData ? _buildSkeleton() : _buildContent(),
      ),
    );
  }

  Widget _buildSkeleton() {
    return Column(
      children: [
        _appBar(),
        const Expanded(
          child: Center(
            child: CircularProgressIndicator(color: _purple),
          ),
        ),
      ],
    );
  }

  Widget _buildContent() {
    // If opened for a specific event and user is not a leader → block
    if (widget.event != null && _myTeams.isEmpty) {
      return Column(
        children: [_appBar(), Expanded(child: _buildNotLeader())],
      );
    }
    // Otherwise always show the form (event dropdown lets them pick)
    return Column(
      children: [_appBar(), Expanded(child: _buildForm())],
    );
  }

  Widget _appBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(4, 8, 20, 8),
      decoration: BoxDecoration(
        color: _surface,
        border: Border(bottom: BorderSide(color: _border)),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back_ios_new, color: _t1, size: 18),
          ),
          const SizedBox(width: 4),
          const Expanded(
            child: Text('Submit Project',
              style: TextStyle(color: _t1, fontSize: 18, fontWeight: FontWeight.w700)),
          ),
          // Step badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              gradient: _grad, borderRadius: BorderRadius.circular(20)),
            child: const Text('New Submission',
              style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _buildNotLeader() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: _red.withOpacity(0.1), shape: BoxShape.circle),
              child: const Icon(Icons.lock_rounded, color: _red, size: 48),
            ),
            const SizedBox(height: 20),
            const Text('Leaders Only',
              style: TextStyle(color: _t1, fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            const Text(
              'Only the team leader can submit a project.\n\nYou are not the leader of any team in an active event.',
              textAlign: TextAlign.center,
              style: TextStyle(color: _t2, fontSize: 13, height: 1.6),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: _amber.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _amber.withOpacity(0.3))),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.info_outline_rounded, color: _amber, size: 14),
                  SizedBox(width: 6),
                  Text('Ask your team leader to submit.',
                    style: TextStyle(color: _amber, fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  gradient: _grad, borderRadius: BorderRadius.circular(12)),
                child: const Text('Go Back',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ── Event selector ────────────────────────────────────────────
            if (widget.event == null) ...[
              _label('Select Event *'),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () async {
                  if (_allEvents.isEmpty) {
                    _showSnack(
                      'No events found. Check debug logs — events may have a different status value in Firestore.',
                      isError: true,
                    );
                    return;
                  }
                  final picked = await showModalBottomSheet<EventModel>(
                    context: context,
                    backgroundColor: _surface,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
                    builder: (_) => _EventPickerSheet(events: _allEvents),
                  );
                  if (picked != null) _onEventChanged(picked);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  decoration: BoxDecoration(
                    color: _surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: _selectedEvent != null ? _purple : _border),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.event_rounded,
                        color: _selectedEvent != null ? _purple : _t3, size: 18),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _selectedEvent != null
                              ? '${_selectedEvent!.title} (${_selectedEvent!.type})'
                              : 'Tap to choose an active event',
                          style: TextStyle(
                            color: _selectedEvent != null ? _t1 : _t3,
                            fontSize: 14),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const Icon(Icons.keyboard_arrow_down_rounded,
                        color: _t2, size: 20),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ] else ...[
              _InfoBanner(
                icon: Icons.event_rounded,
                label: 'Event',
                value: widget.event!.title,
                badge: widget.event!.type,
              ),
              const SizedBox(height: 16),
            ],

            // ── Team selector ─────────────────────────────────────────────
            _label('Your Team *'),
            const SizedBox(height: 8),
            if (_selectedEvent == null && widget.event == null)
              _EmptyTeamHint(eventName: '')
            else if (_myTeams.isEmpty)
              _EmptyTeamHint(eventName: _selectedEvent?.title ?? widget.event?.title ?? '')
            else
              GestureDetector(
                onTap: () async {
                  final picked = await showModalBottomSheet<TeamModel>(
                    context: context,
                    backgroundColor: _surface,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
                    builder: (_) => _TeamPickerSheet(teams: _myTeams),
                  );
                  if (picked != null) setState(() => _selectedTeam = picked);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  decoration: BoxDecoration(
                    color: _surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: _selectedTeam != null ? _blue : _border),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.group_rounded,
                        color: _selectedTeam != null ? _blue : _t3, size: 18),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _selectedTeam?.name ?? 'Tap to choose your team',
                          style: TextStyle(
                            color: _selectedTeam != null ? _t1 : _t3,
                            fontSize: 14),
                        ),
                      ),
                      const Icon(Icons.keyboard_arrow_down_rounded,
                        color: _t2, size: 20),
                    ],
                  ),
                ),
              ),

            // Team member preview
            if (_selectedTeam != null) ...[
              const SizedBox(height: 10),
              _TeamPreviewCard(team: _selectedTeam!),
            ],

            const SizedBox(height: 20),

            // ── Project title ─────────────────────────────────────────────
            _label('Project Title *'),
            const SizedBox(height: 8),
            _DarkTextField(
              controller: _titleCtrl,
              hint: 'e.g. AI-Powered Traffic Management',
              icon: Icons.rocket_launch_rounded,
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'Enter a project title' : null,
            ),

            const SizedBox(height: 16),

            // ── Description ───────────────────────────────────────────────
            _label('Project Description *'),
            const SizedBox(height: 8),
            _DarkTextField(
              controller: _descCtrl,
              hint: 'Describe your project, tech stack, problem it solves...',
              icon: Icons.description_rounded,
              maxLines: 5,
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'Enter a project description' : null,
            ),

            const SizedBox(height: 24),

            // ── Submission links ───────────────────────────────────────────
            _label('Submission Links *'),
            const SizedBox(height: 8),
            _DarkTextField(
              controller: _githubCtrl,
              hint: 'GitHub repository URL',
              icon: Icons.code_rounded,
            ),
            const SizedBox(height: 12),
            _DarkTextField(
              controller: _driveCtrl,
              hint: 'Google Drive share link',
              icon: Icons.cloud_rounded,
            ),
            const SizedBox(height: 12),
            _DarkTextField(
              controller: _videoCtrl,
              hint: 'Demo video URL',
              icon: Icons.ondemand_video_rounded,
            ),

            const SizedBox(height: 32),

            if (_submitting) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _border),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(
                      width: 18, height: 18,
                      child: CircularProgressIndicator(color: _purple, strokeWidth: 2),
                    ),
                    const SizedBox(width: 12),
                    Text(_submitStatus,
                      style: const TextStyle(color: _t2, fontSize: 14)),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],

            // ── Submit button ─────────────────────────────────────────────
            GestureDetector(
              onTap: _submitting ? null : _submit,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: double.infinity,
                height: 54,
                decoration: BoxDecoration(
                  gradient: _submitting ? null : _grad,
                  color: _submitting ? _surface : null,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: _submitting ? [] : [
                    BoxShadow(color: _purple.withOpacity(0.35),
                      blurRadius: 16, offset: const Offset(0, 6)),
                  ],
                ),
                child: Center(
                  child: _submitting
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(
                              width: 18, height: 18,
                              child: CircularProgressIndicator(
                                color: _purple, strokeWidth: 2),
                            ),
                            const SizedBox(width: 12),
                            Text(_submitStatus,
                              style: const TextStyle(color: _t2, fontSize: 14)),
                          ],
                        )
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.send_rounded, color: Colors.white, size: 18),
                            SizedBox(width: 8),
                            Text('Submit Project',
                              style: TextStyle(color: Colors.white, fontSize: 16,
                                fontWeight: FontWeight.w700)),
                          ],
                        ),
                ),
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Text(text,
    style: const TextStyle(color: _t2, fontSize: 13, fontWeight: FontWeight.w600));
}

// ── Helper Widgets ────────────────────────────────────────────────────────────

class _InfoBanner extends StatelessWidget {
  final IconData icon;
  final String label, value, badge;
  const _InfoBanner({required this.icon, required this.label,
    required this.value, required this.badge});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _purple.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _purple.withOpacity(0.25)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _purple.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: _purple, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: _t3, fontSize: 11)),
                Text(value, style: const TextStyle(color: _t1, fontSize: 14,
                  fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: _blue.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _blue.withOpacity(0.3))),
            child: Text(badge.toUpperCase(),
              style: const TextStyle(color: _blue, fontSize: 10,
                fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

class _EventPickerSheet extends StatelessWidget {
  final List<EventModel> events;
  const _EventPickerSheet({required this.events});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 12),
        Container(
          width: 40, height: 4,
          decoration: BoxDecoration(
            color: _border, borderRadius: BorderRadius.circular(2))),
        const SizedBox(height: 16),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text('Select Event',
              style: TextStyle(color: _t1, fontSize: 16,
                fontWeight: FontWeight.w700)),
          ),
        ),
        const SizedBox(height: 12),
        ...events.map((e) => ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _purple.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10)),
            child: Icon(
              e.type == 'hackathon'
                  ? Icons.rocket_launch_rounded
                  : Icons.emoji_events_rounded,
              color: _purple, size: 18),
          ),
          title: Text(e.title,
            style: const TextStyle(color: _t1, fontSize: 14,
              fontWeight: FontWeight.w600)),
          subtitle: Text(e.type.toUpperCase(),
            style: const TextStyle(color: _t3, fontSize: 11)),
          trailing: const Icon(Icons.chevron_right_rounded, color: _t3),
          onTap: () => Navigator.pop(context, e),
        )),
        const SizedBox(height: 16),
      ],
    );
  }
}

class _TeamPickerSheet extends StatelessWidget {
  final List<TeamModel> teams;
  const _TeamPickerSheet({required this.teams});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 12),
        Container(
          width: 40, height: 4,
          decoration: BoxDecoration(
            color: _border, borderRadius: BorderRadius.circular(2))),
        const SizedBox(height: 16),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text('Select Team',
              style: TextStyle(color: _t1, fontSize: 16,
                fontWeight: FontWeight.w700)),
          ),
        ),
        const SizedBox(height: 12),
        ...teams.map((t) => ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
          leading: Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: _blue.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10)),
            child: Center(
              child: Text(t.name[0].toUpperCase(),
                style: const TextStyle(color: _blue, fontSize: 16,
                  fontWeight: FontWeight.w700)),
            ),
          ),
          title: Text(t.name,
            style: const TextStyle(color: _t1, fontSize: 14,
              fontWeight: FontWeight.w600)),
          subtitle: Text('${t.memberIds.length}/${t.maxSize} members',
            style: const TextStyle(color: _t3, fontSize: 11)),
          trailing: const Icon(Icons.chevron_right_rounded, color: _t3),
          onTap: () => Navigator.pop(context, t),
        )),
        const SizedBox(height: 16),
      ],
    );
  }
}

class _TeamPreviewCard extends StatelessWidget {
  final TeamModel team;
  const _TeamPreviewCard({required this.team});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _blue.withOpacity(0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _blue.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.group_rounded, color: _blue, size: 16),
              const SizedBox(width: 6),
              Text(team.name,
                style: const TextStyle(color: _t1, fontSize: 13,
                  fontWeight: FontWeight.w700)),
              const Spacer(),
              Text('${team.memberIds.length}/${team.maxSize} members',
                style: const TextStyle(color: _t2, fontSize: 11)),
            ],
          ),
          const SizedBox(height: 8),
          _row('Leader', team.leaderName),
          const SizedBox(height: 4),
          _row('Members', team.memberNames.join(', ')),
          const SizedBox(height: 4),
          _row('Event', team.eventName),
        ],
      ),
    );
  }

  Widget _row(String k, String v) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(width: 56,
        child: Text(k, style: const TextStyle(color: _t3, fontSize: 11))),
      const Text(': ', style: TextStyle(color: _t3, fontSize: 11)),
      Expanded(
        child: Text(v.isEmpty ? '—' : v,
          style: const TextStyle(color: _t2, fontSize: 11)),
      ),
    ],
  );
}

class _EmptyTeamHint extends StatelessWidget {
  final String eventName;
  const _EmptyTeamHint({required this.eventName});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _amber.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _amber.withOpacity(0.25)),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_rounded, color: _amber, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              eventName.isNotEmpty
                  ? 'You have no team for "$eventName". Join or create a team first.'
                  : 'Select an event to see your teams.',
              style: const TextStyle(color: _amber, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _DarkTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final int maxLines;
  final String? Function(String?)? validator;

  const _DarkTextField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.maxLines = 1,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      validator: validator,
      style: const TextStyle(color: _t1, fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: _t3, fontSize: 13),
        prefixIcon: maxLines == 1
            ? Icon(icon, color: _purple, size: 18)
            : null,
        filled: true,
        fillColor: _surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _purple, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _red),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: 16, vertical: maxLines > 1 ? 14 : 0),
      ),
    );
  }
}
