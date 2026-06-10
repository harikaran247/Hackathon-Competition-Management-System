import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../services/firestore_service.dart';
import '../../services/prefs_service.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/widgets.dart';
import 'upload_project_screen.dart';

class SubmissionsScreen extends StatefulWidget {
  const SubmissionsScreen({super.key});

  @override
  State<SubmissionsScreen> createState() => _SubmissionsScreenState();
}

class _SubmissionsScreenState extends State<SubmissionsScreen> {
  List<SubmissionModel> _submissions = [];
  bool _loading = true;
  StreamSubscription<List<SubmissionModel>>? _subsSub;

  @override
  void initState() {
    super.initState();
    final uid = PrefsService.uid;
    _subsSub = FirestoreService.streamUserSubmissions(uid).listen((subs) {
      if (mounted) setState(() { _submissions = subs; _loading = false; });
    });
  }

  @override
  void dispose() {
    _subsSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgLight,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(4, 12, 20, 16),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.bgSurface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.divider),
                      ),
                      child: const Icon(Icons.arrow_back_ios_new,
                          color: AppTheme.textPrimary, size: 16),
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'My Submissions',
                      style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const UploadProjectScreen()),
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.upload_rounded,
                              color: Colors.white, size: 16),
                          SizedBox(width: 6),
                          Text('New Submit',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(child: LoadingWidget())
                  : _submissions.isEmpty
                      ? const EmptyStateWidget(
                          message: 'No submissions yet.\nStart building!',
                          icon: Icons.upload_file_rounded,
                        )
                      : ListView.builder(
                          padding:
                              const EdgeInsets.fromLTRB(20, 12, 20, 20),
                          itemCount: _submissions.length,
                          itemBuilder: (_, i) =>
                              _submissionCard(_submissions[i])
                                  .animate()
                                  .fadeIn(
                                      delay:
                                          Duration(milliseconds: i * 80)),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _submissionCard(SubmissionModel s) {
    final isReviewed = s.status == 'reviewed';
    final statusColor = isReviewed ? AppTheme.success : AppTheme.warning;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
        boxShadow: [
          BoxShadow(
            color: statusColor.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  s.projectTitle,
                  style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w600),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  s.status.toUpperCase(),
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(s.eventName,
              style: const TextStyle(
                  color: AppTheme.textSecondary, fontSize: 12)),
          const SizedBox(height: 10),
          Text(
            s.description,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
                color: AppTheme.textSecondary, fontSize: 13, height: 1.4),
          ),
          const SizedBox(height: 12),
          if (s.githubLink != null && s.githubLink!.isNotEmpty) ...[
            _linkRow(Icons.code_rounded, s.githubLink!, AppTheme.primaryPurple),
            const SizedBox(height: 6),
          ],
          if (s.driveLink != null && s.driveLink!.isNotEmpty) ...[
            _linkRow(Icons.cloud_rounded, s.driveLink!, AppTheme.primaryBlue),
            const SizedBox(height: 6),
          ],
          if (s.demoLink != null && s.demoLink!.isNotEmpty) ...[
            _linkRow(Icons.ondemand_video_rounded, s.demoLink!, AppTheme.success),
            const SizedBox(height: 6),
          ],
          Row(
            children: [
              const Icon(Icons.access_time_rounded,
                  size: 13, color: AppTheme.textSecondary),
              const SizedBox(width: 5),
              Text(
                'Submitted ${DateFormat('MMM dd, yyyy').format(s.submittedAt)}',
                style: const TextStyle(
                    color: AppTheme.textSecondary, fontSize: 11),
              ),
            ],
          ),
          if (s.score != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.warning.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                    color: AppTheme.warning.withValues(alpha: 0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.star_rounded,
                          color: AppTheme.warning, size: 16),
                      const SizedBox(width: 6),
                      Text(
                        'Score: ${s.score}/100',
                        style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontWeight: FontWeight.bold,
                            fontSize: 14),
                      ),
                    ],
                  ),
                  if (s.feedback != null && s.feedback!.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      'Feedback: ${s.feedback}',
                      style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 12,
                          fontStyle: FontStyle.italic),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _linkRow(IconData icon, String text, Color color) {
    return Row(
      children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: color, fontSize: 12),
          ),
        ),
      ],
    );
  }
}
