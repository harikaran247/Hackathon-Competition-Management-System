import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../models/models.dart';
import '../../services/firestore_service.dart';
import '../../utils/app_utils.dart';

// ── Admin palette (light base kept) ─────────────────────────────────────────
const _bg      = Color(0xFFF8F7FF);
const _white   = Colors.white;
const _border  = Color(0xFFE5E7EB);
const _purple  = Color(0xFF6C63FF);
const _blue    = Color(0xFF3B82F6);
const _green   = Color(0xFF10B981);
const _red     = Color(0xFFEF4444);
const _amber   = Color(0xFFF59E0B);
const _t1      = Color(0xFF1A1640);
const _t2      = Color(0xFF6B7280);
const _t3      = Color(0xFFADB5BD);
const _grad    = LinearGradient(
  colors: [Color(0xFF6C63FF), Color(0xFF3B82F6)],
  begin: Alignment.topLeft, end: Alignment.bottomRight,
);

class AdminSubmissionsScreen extends StatefulWidget {
  const AdminSubmissionsScreen({super.key});

  @override
  State<AdminSubmissionsScreen> createState() => _AdminSubmissionsScreenState();
}

class _AdminSubmissionsScreenState extends State<AdminSubmissionsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  StreamSubscription<List<SubmissionModel>>? _sub;
  List<SubmissionModel> _all = [];
  bool _loading = true;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this); // All / Hackathon / Competition
    _sub = FirestoreService.streamAllSubmissions().listen((subs) {
      if (mounted) setState(() { _all = subs; _loading = false; });
    });
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _sub?.cancel();
    super.dispose();
  }

  List<SubmissionModel> _filter(String type) {
    final q = _search.toLowerCase();
    return _all.where((s) {
      final matchType = type == 'all' || s.eventType == type;
      final matchSearch = q.isEmpty ||
          s.projectTitle.toLowerCase().contains(q) ||
          s.teamName.toLowerCase().contains(q) ||
          s.eventName.toLowerCase().contains(q) ||
          s.leaderName.toLowerCase().contains(q);
      return matchType && matchSearch;
    }).toList()
      ..sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ────────────────────────────────────────────────────
            Container(
              color: _white,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Project Submissions',
                              style: TextStyle(color: _t1, fontSize: 22,
                                fontWeight: FontWeight.bold)),
                            Text('Real-time submissions from all teams',
                              style: TextStyle(color: _t2, fontSize: 12)),
                          ],
                        ),
                      ),
                      // Total count badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          gradient: _grad,
                          borderRadius: BorderRadius.circular(20)),
                        child: Text('${_all.length} total',
                          style: const TextStyle(color: _white, fontSize: 12,
                            fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ).animate().fadeIn(),
                  const SizedBox(height: 14),

                  // Search
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4F3FF),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _border),
                    ),
                    child: TextField(
                      onChanged: (v) => setState(() => _search = v),
                      style: const TextStyle(color: _t1, fontSize: 14),
                      decoration: const InputDecoration(
                        hintText: 'Search project, team, event...',
                        hintStyle: TextStyle(color: _t3),
                        prefixIcon: Icon(Icons.search_rounded,
                          color: _purple, size: 20),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 13),
                      ),
                    ),
                  ).animate().fadeIn(delay: 80.ms),
                  const SizedBox(height: 14),

                  // Tabs
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4F3FF),
                      borderRadius: BorderRadius.circular(12)),
                    child: TabBar(
                      controller: _tabCtrl,
                      labelColor: _white,
                      unselectedLabelColor: _t2,
                      indicator: BoxDecoration(
                        gradient: _grad,
                        borderRadius: BorderRadius.circular(10)),
                      indicatorSize: TabBarIndicatorSize.tab,
                      dividerColor: Colors.transparent,
                      padding: const EdgeInsets.all(4),
                      labelStyle: const TextStyle(fontSize: 12,
                        fontWeight: FontWeight.w600),
                      tabs: [
                        _CountTab(label: 'All',
                          count: _filter('all').length),
                        _CountTab(label: 'Hackathons',
                          count: _filter('hackathon').length),
                        _CountTab(label: 'Competitions',
                          count: _filter('competition').length),
                      ],
                    ),
                  ).animate().fadeIn(delay: 120.ms),
                  const SizedBox(height: 4),
                ],
              ),
            ),

            // ── List ──────────────────────────────────────────────────────
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator(color: _purple))
                  : TabBarView(
                      controller: _tabCtrl,
                      children: [
                        _SubList(subs: _filter('all'), onScore: _showScoreDialog),
                        _SubList(subs: _filter('hackathon'), onScore: _showScoreDialog),
                        _SubList(subs: _filter('competition'), onScore: _showScoreDialog),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _showScoreDialog(SubmissionModel sub) {
    final ctrl = TextEditingController(
      text: sub.score != null ? sub.score!.toStringAsFixed(0) : '');
    final fbCtrl = TextEditingController(text: sub.feedback ?? '');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: _white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Review Submission',
              style: TextStyle(color: _t1, fontSize: 16, fontWeight: FontWeight.w700)),
            Text(sub.projectTitle,
              style: const TextStyle(color: _purple, fontSize: 13)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: ctrl,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: const TextStyle(color: _t1),
              decoration: InputDecoration(
                labelText: 'Score (0 – 100)',
                suffixText: '/ 100',
                filled: true,
                fillColor: const Color(0xFFF4F3FF),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: fbCtrl,
              maxLines: 3,
              style: const TextStyle(color: _t1),
              decoration: InputDecoration(
                labelText: 'Feedback (optional)',
                filled: true,
                fillColor: const Color(0xFFF4F3FF),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: _t2)),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: _grad, borderRadius: BorderRadius.circular(10)),
            child: TextButton(
              onPressed: () async {
                final score = double.tryParse(ctrl.text.trim());
                if (score == null || score < 0 || score > 100) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Enter a score between 0 and 100'),
                      backgroundColor: _red));
                  return;
                }
                Navigator.pop(context);
                await FirestoreService.reviewSubmission(
                  sub.id, score, fbCtrl.text.trim());
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Score saved successfully!'),
                      backgroundColor: _green));
                }
              },
              child: const Text('Save Score',
                style: TextStyle(color: _white, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Tab with count badge ──────────────────────────────────────────────────────
class _CountTab extends StatelessWidget {
  final String label;
  final int count;
  const _CountTab({required this.label, required this.count});

  @override
  Widget build(BuildContext context) {
    return Tab(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label),
          if (count > 0) ...[
            const SizedBox(width: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.25),
                borderRadius: BorderRadius.circular(10)),
              child: Text('$count',
                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700)),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Submissions list ──────────────────────────────────────────────────────────
class _SubList extends StatelessWidget {
  final List<SubmissionModel> subs;
  final ValueChanged<SubmissionModel> onScore;

  const _SubList({required this.subs, required this.onScore});

  @override
  Widget build(BuildContext context) {
    if (subs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: _purple.withOpacity(0.08), shape: BoxShape.circle),
              child: const Icon(Icons.inbox_rounded, color: _purple, size: 40),
            ),
            const SizedBox(height: 16),
            const Text('No submissions found',
              style: TextStyle(color: _t2, fontSize: 15)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      itemCount: subs.length,
      itemBuilder: (_, i) => _SubCard(sub: subs[i], onScore: onScore)
          .animate().fadeIn(delay: Duration(milliseconds: i * 60))
          .slideY(begin: 0.05),
    );
  }
}

// ── Submission card ───────────────────────────────────────────────────────────
class _SubCard extends StatefulWidget {
  final SubmissionModel sub;
  final ValueChanged<SubmissionModel> onScore;
  const _SubCard({required this.sub, required this.onScore});

  @override
  State<_SubCard> createState() => _SubCardState();
}

class _SubCardState extends State<_SubCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final s = widget.sub;
    final isReviewed = s.status == 'reviewed';
    final typeColor = s.eventType == 'hackathon' ? _purple : _blue;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: _white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _border),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04),
          blurRadius: 12, offset: const Offset(0, 3))],
      ),
      child: Column(
        children: [
          // ── Header ──────────────────────────────────────────────────────
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // Event type badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: typeColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: typeColor.withOpacity(0.25))),
                        child: Text(s.eventType.toUpperCase(),
                          style: TextStyle(color: typeColor, fontSize: 9,
                            fontWeight: FontWeight.w700)),
                      ),
                      const SizedBox(width: 8),
                      // Status badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: (isReviewed ? _green : _amber).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6)),
                        child: Text(isReviewed ? 'REVIEWED' : 'PENDING',
                          style: TextStyle(
                            color: isReviewed ? _green : _amber,
                            fontSize: 9, fontWeight: FontWeight.w700)),
                      ),
                      const Spacer(),
                      Text(AppUtils.timeAgo(s.submittedAt),
                        style: const TextStyle(color: _t3, fontSize: 11)),
                      const SizedBox(width: 6),
                      Icon(_expanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                        color: _t3, size: 18),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(s.projectTitle,
                    style: const TextStyle(color: _t1, fontSize: 15,
                      fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.event_rounded, size: 12, color: _t3),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(s.eventName,
                          style: const TextStyle(color: _t2, fontSize: 12),
                          overflow: TextOverflow.ellipsis),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.group_rounded, size: 12, color: _t3),
                      const SizedBox(width: 4),
                      Text(s.teamName,
                        style: const TextStyle(color: _t2, fontSize: 12)),
                      const SizedBox(width: 8),
                      const Text('·', style: TextStyle(color: _t3)),
                      const SizedBox(width: 8),
                      const Icon(Icons.person_rounded, size: 12, color: _t3),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(s.leaderName,
                          style: const TextStyle(color: _t2, fontSize: 12),
                          overflow: TextOverflow.ellipsis),
                      ),
                    ],
                  ),

                  // Score bar if reviewed
                  if (isReviewed && s.score != null) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(Icons.star_rounded, color: _amber, size: 14),
                        const SizedBox(width: 4),
                        Text('${s.score!.toStringAsFixed(0)} / 100',
                          style: const TextStyle(color: _t1, fontSize: 12,
                            fontWeight: FontWeight.w600)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: s.score! / 100,
                              backgroundColor: const Color(0xFFF0EEFF),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                s.score! >= 70 ? _green : s.score! >= 40 ? _amber : _red),
                              minHeight: 5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),

          // ── Expanded details ─────────────────────────────────────────────
          if (_expanded) ...[
            Container(height: 1, color: _border),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Description
                  const Text('Description',
                    style: TextStyle(color: _t2, fontSize: 11,
                      fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  Text(s.description.isNotEmpty ? s.description : '—',
                    style: const TextStyle(color: _t1, fontSize: 13, height: 1.5)),

                  const SizedBox(height: 14),
                  const Divider(color: _border, height: 1),
                  const SizedBox(height: 14),

                  // Team members
                  const Text('Team Members',
                    style: TextStyle(color: _t2, fontSize: 11,
                      fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  if (s.memberNames.isEmpty)
                    const Text('—',
                      style: TextStyle(color: _t2, fontSize: 13))
                  else
                    Wrap(
                      spacing: 6, runSpacing: 6,
                      children: s.memberNames.map((m) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0EEFF),
                          borderRadius: BorderRadius.circular(20)),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.person_rounded,
                              size: 12, color: _purple),
                            const SizedBox(width: 4),
                            Text(m, style: const TextStyle(color: _purple,
                              fontSize: 11, fontWeight: FontWeight.w500)),
                          ],
                        ),
                      )).toList(),
                    ),

                  const SizedBox(height: 14),

                  // Submission meta row
                  Row(
                    children: [
                      _MetaChip(
                        icon: Icons.calendar_today_rounded,
                        text: _formatDate(s.submittedAt)),
                      const SizedBox(width: 8),
                      _MetaChip(
                        icon: Icons.rocket_launch_rounded,
                        text: s.eventType),
                    ],
                  ),

                  if (s.feedback != null && s.feedback!.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _green.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: _green.withOpacity(0.2))),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.rate_review_rounded,
                            color: _green, size: 14),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(s.feedback!,
                              style: const TextStyle(color: _t1,
                                fontSize: 12, height: 1.4)),
                          ),
                        ],
                      ),
                    ),
                  ],

                  if (s.githubLink != null || s.driveLink != null || s.demoLink != null) ...[
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        if (s.githubLink != null)
                          Expanded(
                            child: _ActionBtn(
                              icon: Icons.code_rounded,
                              label: 'GitHub',
                              color: _purple,
                              onTap: () => _openFile(context, s.githubLink!),
                            ),
                          ),
                        if (s.githubLink != null && (s.driveLink != null || s.demoLink != null))
                          const SizedBox(width: 10),
                        if (s.driveLink != null)
                          Expanded(
                            child: _ActionBtn(
                              icon: Icons.cloud_rounded,
                              label: 'Drive',
                              color: _blue,
                              onTap: () => _openFile(context, s.driveLink!),
                            ),
                          ),
                        if (s.driveLink != null && s.demoLink != null)
                          const SizedBox(width: 10),
                        if (s.demoLink != null)
                          Expanded(
                            child: _ActionBtn(
                              icon: Icons.ondemand_video_rounded,
                              label: 'Demo',
                              color: _green,
                              onTap: () => _openFile(context, s.demoLink!),
                            ),
                          ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 16),

                  // Action buttons
                  Row(
                    children: [
                      Expanded(
                        child: _ActionBtn(
                          icon: isReviewed
                              ? Icons.edit_rounded
                              : Icons.rate_review_rounded,
                          label: isReviewed ? 'Edit Score' : 'Review & Score',
                          color: isReviewed ? _amber : _purple,
                          onTap: () => widget.onScore(s),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatDate(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year}  ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  void _openFile(BuildContext context, String url) {
    // Copy URL to clipboard since url_launcher is not in pubspec
    Clipboard.setData(ClipboardData(text: url));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('File URL copied to clipboard. Paste in browser to download.'),
        backgroundColor: _blue,
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  final IconData icon;
  final String text;
  const _MetaChip({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F3FF),
        borderRadius: BorderRadius.circular(8)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: _t2),
          const SizedBox(width: 4),
          Text(text, style: const TextStyle(color: _t2, fontSize: 11)),
        ],
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionBtn({required this.icon, required this.label,
    required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.09),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.25))),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 15),
            const SizedBox(width: 6),
            Flexible(
              child: Text(label,
                style: TextStyle(color: color, fontSize: 12,
                  fontWeight: FontWeight.w600),
                overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
      ),
    );
  }
}
