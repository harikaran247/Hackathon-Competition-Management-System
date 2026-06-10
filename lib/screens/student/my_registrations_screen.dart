import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../services/firestore_service.dart';
import '../../services/prefs_service.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/widgets.dart';

class MyRegistrationsScreen extends StatefulWidget {
  const MyRegistrationsScreen({super.key});

  @override
  State<MyRegistrationsScreen> createState() => _MyRegistrationsScreenState();
}

class _MyRegistrationsScreenState extends State<MyRegistrationsScreen> {
  List<RegistrationModel> _registrations = [];
  bool _loading = true;
  StreamSubscription<List<RegistrationModel>>? _regSub;

  @override
  void initState() {
    super.initState();
    final uid = PrefsService.uid;
    _regSub = FirestoreService.streamMyRegistrations(uid).listen((regs) {
      if (mounted) {
        setState(() {
          _registrations = regs;
          _loading = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _regSub?.cancel();
    super.dispose();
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
                      'My Registrations',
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
                    : _registrations.isEmpty
                        ? const EmptyStateWidget(
                            message: 'You have not registered for any events yet.',
                            icon: Icons.how_to_reg_rounded,
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            itemCount: _registrations.length,
                            itemBuilder: (context, i) {
                              final reg = _registrations[i];
                              final isConfirmed = reg.status == 'confirmed';
                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: AppTheme.bgCard,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: (isConfirmed
                                            ? AppTheme.success
                                            : AppTheme.warning)
                                        .withValues(alpha: 0.2),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            reg.eventName,
                                            style: const TextStyle(
                                                color: AppTheme.textPrimary,
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 10, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: (isConfirmed
                                                    ? AppTheme.success
                                                    : AppTheme.warning)
                                                .withValues(alpha: 0.15),
                                            borderRadius:
                                                BorderRadius.circular(20),
                                          ),
                                          child: Text(
                                            reg.status.toUpperCase(),
                                            style: TextStyle(
                                              color: isConfirmed
                                                  ? AppTheme.success
                                                  : AppTheme.warning,
                                              fontSize: 10,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    if (reg.teamName != null && reg.teamName!.isNotEmpty) ...[
                                      Row(
                                        children: [
                                          const Icon(Icons.group_rounded,
                                              color: AppTheme.primaryPurple,
                                              size: 16),
                                          const SizedBox(width: 8),
                                          Text(
                                            'Team: ${reg.teamName}',
                                            style: const TextStyle(
                                                color: AppTheme.textSecondary,
                                                fontSize: 13),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                    ] else ...[
                                      Row(
                                        children: [
                                          const Icon(Icons.person_rounded,
                                              color: AppTheme.primaryPurple,
                                              size: 16),
                                          const SizedBox(width: 8),
                                          Text(
                                            'Participant: ${reg.userName}${reg.rollNumber.isNotEmpty ? ' • ${reg.rollNumber}' : ''}',
                                            style: const TextStyle(
                                                color: AppTheme.textSecondary,
                                                fontSize: 13),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                    ],
                                    Row(
                                      children: [
                                        const Icon(
                                            Icons.calendar_today_rounded,
                                            color: AppTheme.textSecondary,
                                            size: 16),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Registered on: ${DateFormat('MMM dd, yyyy').format(reg.registeredAt)}',
                                          style: const TextStyle(
                                              color: AppTheme.textSecondary,
                                              fontSize: 13),
                                        ),
                                      ],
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
