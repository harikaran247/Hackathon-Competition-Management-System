import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../models/models.dart';
import '../../services/firestore_service.dart';
import '../../services/prefs_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/widgets.dart';

class ManageEventsScreen extends StatefulWidget {
  const ManageEventsScreen({super.key});

  @override
  State<ManageEventsScreen> createState() => _ManageEventsScreenState();
}

class _ManageEventsScreenState extends State<ManageEventsScreen> {
  String _search = '';
  List<EventModel> _events = [];
  StreamSubscription<List<EventModel>>? _sub;

  @override
  void initState() {
    super.initState();
    _sub = FirestoreService.streamEvents().listen((events) {
      if (mounted) setState(() => _events = events);
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> _delete(EventModel event) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.bgCard,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Event',
            style: TextStyle(color: AppTheme.textPrimary)),
        content: Text(
          'Delete "${event.title}"? This cannot be undone.',
          style: const TextStyle(color: AppTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel',
                style: TextStyle(color: AppTheme.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete',
                style: TextStyle(color: AppTheme.error)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await FirestoreService.deleteEvent(event.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Event deleted'),
              backgroundColor: AppTheme.error),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _events
        .where((e) =>
            e.title.toLowerCase().contains(_search.toLowerCase()))
        .toList();

    return GradientScaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Manage Events',
                              style: TextStyle(
                                color: AppTheme.textPrimary,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${_events.length} total events',
                              style: const TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      GradientButton(
                        label: 'New Event',
                        icon: Icons.add_rounded,
                        width: 120,
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  const EventFormScreen()),
                        ),
                      ),
                    ],
                  ).animate().fadeIn(),
                  const SizedBox(height: 14),
                  Container(
                    decoration: BoxDecoration(
                      color: AppTheme.bgCard,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: AppTheme.primaryPurple
                              .withValues(alpha: 0.2)),
                    ),
                    child: TextField(
                      onChanged: (v) => setState(() => _search = v),
                      style: const TextStyle(
                          color: AppTheme.textPrimary, fontSize: 14),
                      decoration: const InputDecoration(
                        hintText: 'Search events...',
                        hintStyle:
                            TextStyle(color: AppTheme.textSecondary),
                        prefixIcon: Icon(Icons.search_rounded,
                            color: AppTheme.textSecondary, size: 20),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                      ),
                    ),
                  ).animate().fadeIn(delay: 100.ms),
                  const SizedBox(height: 6),
                ],
              ),
            ),
            Expanded(
              child: filtered.isEmpty
                  ? const EmptyStateWidget(
                      message: 'No events yet.\nTap "New Event" to create one.',
                      icon: Icons.event_busy_rounded,
                    )
                  : ListView.builder(
                      padding:
                          const EdgeInsets.fromLTRB(20, 12, 20, 20),
                      itemCount: filtered.length,
                      itemBuilder: (_, i) {
                        final event = filtered[i];
                        return _EventTile(
                          event: event,
                          onEdit: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  EventFormScreen(event: event),
                            ),
                          ),
                          onDelete: () => _delete(event),
                        ).animate().fadeIn(
                            delay: Duration(milliseconds: i * 70));
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Event Tile ────────────────────────────────────────────────────────────────
class _EventTile extends StatelessWidget {
  final EventModel event;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _EventTile(
      {required this.event,
      required this.onEdit,
      required this.onDelete});

  Color get _statusColor {
    switch (event.status) {
      case 'active':
        return AppTheme.success;
      case 'upcoming':
        return AppTheme.warning;
      default:
        return AppTheme.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: AppTheme.primaryPurple.withValues(alpha: 0.15)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.rocket_launch_rounded,
                      color: Colors.white, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.title,
                        style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 3),
                      if (event.venue.isNotEmpty)
                        Row(
                          children: [
                            const Icon(Icons.location_on_rounded,
                                size: 11,
                                color: AppTheme.textSecondary),
                            const SizedBox(width: 3),
                            Expanded(
                              child: Text(
                                event.venue,
                                style: const TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 11),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      if (event.date.isNotEmpty)
                        Row(
                          children: [
                            const Icon(Icons.calendar_today_rounded,
                                size: 11,
                                color: AppTheme.textSecondary),
                            const SizedBox(width: 3),
                            Text(
                              event.date,
                              style: const TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 11),
                            ),
                          ],
                        ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: _statusColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              event.statusLabel.toUpperCase(),
                              style: TextStyle(
                                  color: _statusColor,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Max ${event.maxTeamSize} per team',
                            style: const TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 11),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: AppTheme.bgCard2,
              borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(16)),
            ),
            child: Row(
              children: [
                _actionBtn(
                    Icons.edit_rounded, 'Edit', AppTheme.primaryPurple,
                    onEdit),
                _divider(),
                _actionBtn(Icons.delete_rounded, 'Delete',
                    AppTheme.error, onDelete),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionBtn(
      IconData icon, String label, Color color, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 11),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 15),
              const SizedBox(width: 5),
              Text(label, style: TextStyle(color: color, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _divider() {
    return Container(
        width: 1,
        height: 30,
        color: AppTheme.primaryPurple.withValues(alpha: 0.1));
  }
}

// ── Event Form Screen (public) ───────────────────────────────────────────────
class EventFormScreen extends StatefulWidget {
  final EventModel? event;
  const EventFormScreen({super.key, this.event});

  @override
  State<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends State<EventFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _venueCtrl = TextEditingController();
  final _dateCtrl = TextEditingController();
  final _deadlineCtrl = TextEditingController();
  final _maxTeamCtrl = TextEditingController();
  String _type = 'hackathon';
  bool _isLoading = false;

  bool get _isEdit => widget.event != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      final e = widget.event!;
      _titleCtrl.text = e.title;
      _descCtrl.text = e.description;
      _venueCtrl.text = e.venue;
      _dateCtrl.text = e.date;
      _deadlineCtrl.text = e.registrationDeadline;
      _maxTeamCtrl.text = e.maxTeamSize.toString();
      _type = e.type;
    } else {
      _maxTeamCtrl.text = '4';
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _venueCtrl.dispose();
    _dateCtrl.dispose();
    _deadlineCtrl.dispose();
    _maxTeamCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final computedStatus = EventModel.computeStatus(
        _dateCtrl.text.trim(),
        _deadlineCtrl.text.trim(),
      );

      if (_isEdit) {
        await FirestoreService.updateEvent(widget.event!.id, {
          'title': _titleCtrl.text.trim(),
          'description': _descCtrl.text.trim(),
          'venue': _venueCtrl.text.trim(),
          'date': _dateCtrl.text.trim(),
          'startDate': _dateCtrl.text.trim(),
          'registrationDeadline': _deadlineCtrl.text.trim(),
          'endDate': _deadlineCtrl.text.trim(),
          'maxTeamSize': int.tryParse(_maxTeamCtrl.text) ?? 4,
          'status': computedStatus,
          'type': _type,
        });
      } else {
        final event = EventModel(
          id: '',
          title: _titleCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          venue: _venueCtrl.text.trim(),
          date: _dateCtrl.text.trim(),
          registrationDeadline: _deadlineCtrl.text.trim(),
          maxTeamSize: int.tryParse(_maxTeamCtrl.text) ?? 4,
          status: computedStatus,
          type: _type,
          createdBy: PrefsService.uid,
          createdAt: DateTime.now(),
        );
        await FirestoreService.createEvent(event);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                _isEdit ? 'Event updated!' : 'Event created successfully!'),
            backgroundColor: AppTheme.success,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Error: $e'),
              backgroundColor: AppTheme.error),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _pickDate(TextEditingController ctrl) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
      builder: (_, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(
              primary: AppTheme.primaryPurple),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      ctrl.text =
          '${picked.day} ${_month(picked.month)} ${picked.year}';
    }
  }

  String _month(int m) => const [
        '',
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec'
      ][m];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding:
                    const EdgeInsets.fromLTRB(8, 12, 20, 0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_ios_new,
                          color: AppTheme.textPrimary),
                    ),
                    Text(
                      _isEdit ? 'Edit Event' : 'Create Event',
                      style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomTextField(
                          label: 'Event Title',
                          controller: _titleCtrl,
                          prefixIcon: Icons.title_rounded,
                          validator: (v) =>
                              v!.isEmpty ? 'Enter event title' : null,
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _descCtrl,
                          maxLines: 3,
                          style: const TextStyle(
                              color: AppTheme.textPrimary),
                          validator: (v) => v!.isEmpty
                              ? 'Enter description'
                              : null,
                          decoration: const InputDecoration(
                            labelText: 'Description',
                            alignLabelWithHint: true,
                          ),
                        ),
                        const SizedBox(height: 14),
                        CustomTextField(
                          label: 'Venue',
                          controller: _venueCtrl,
                          prefixIcon: Icons.location_on_rounded,
                          validator: (v) =>
                              v!.isEmpty ? 'Enter venue' : null,
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () => _pickDate(_dateCtrl),
                                child: AbsorbPointer(
                                  child: CustomTextField(
                                    label: 'Event Date',
                                    controller: _dateCtrl,
                                    prefixIcon:
                                        Icons.calendar_today_rounded,
                                    validator: (v) => v!.isEmpty
                                        ? 'Pick date'
                                        : null,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: GestureDetector(
                                onTap: () =>
                                    _pickDate(_deadlineCtrl),
                                child: AbsorbPointer(
                                  child: CustomTextField(
                                    label: 'Reg. Deadline',
                                    controller: _deadlineCtrl,
                                    prefixIcon:
                                        Icons.event_busy_rounded,
                                    validator: (v) => v!.isEmpty
                                        ? 'Pick deadline'
                                        : null,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        CustomTextField(
                          label: 'Max Team Size',
                          controller: _maxTeamCtrl,
                          prefixIcon: Icons.group_rounded,
                          keyboardType: TextInputType.number,
                          validator: (v) =>
                              v!.isEmpty ? 'Enter max team size' : null,
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Event Type',
                          style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 13),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: ['hackathon', 'competition']
                              .map((type) {
                            final selected = _type == type;
                            final color = type == 'hackathon'
                                ? AppTheme.primaryPurple
                                : AppTheme.primaryBlue;
                            return Expanded(
                              child: GestureDetector(
                                onTap: () => setState(() => _type = type),
                                child: Container(
                                  margin: const EdgeInsets.only(right: 8),
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 12),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? color.withValues(alpha: 0.18)
                                        : AppTheme.bgCard,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: selected
                                          ? color
                                          : AppTheme.primaryPurple
                                              .withValues(alpha: 0.12),
                                    ),
                                  ),
                                  child: Text(
                                    type.toUpperCase(),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: selected
                                          ? color
                                          : AppTheme.textSecondary,
                                      fontWeight: selected
                                          ? FontWeight.w700
                                          : FontWeight.normal,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Status is calculated automatically from the event dates.',
                          style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 13),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: AppTheme.bgCard,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            widget.event != null
                                ? EventModel.computeStatus(
                                    _dateCtrl.text.trim(),
                                    _deadlineCtrl.text.trim()).toUpperCase()
                                : 'UPCOMING',
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),
                        GradientButton(
                          label: _isEdit ? 'Update Event' : 'Create Event',
                          icon: _isEdit
                              ? Icons.save_rounded
                              : Icons.add_circle_rounded,
                          isLoading: _isLoading,
                          onPressed: _save,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
