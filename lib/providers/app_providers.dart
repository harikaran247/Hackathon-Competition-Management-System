import 'dart:async';
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/firestore_service.dart';

// ── TeamsProvider ─────────────────────────────────────────────────────────────
class TeamsProvider extends ChangeNotifier {
  List<TeamModel> _teams = [];
  StreamSubscription<List<TeamModel>>? _sub;

  TeamsProvider() {
    _sub = FirestoreService.streamTeams().listen((teams) {
      _teams = teams;
      notifyListeners();
    });
  }

  List<TeamModel> get teams => _teams;

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

// ── SubmissionsProvider ───────────────────────────────────────────────────────
class SubmissionsProvider extends ChangeNotifier {
  List<SubmissionModel> _submissions = [];
  StreamSubscription<List<SubmissionModel>>? _sub;

  SubmissionsProvider() {
    _sub = FirestoreService.streamAllSubmissions().listen((subs) {
      _submissions = subs;
      notifyListeners();
    });
  }

  List<SubmissionModel> get submissions => _submissions;

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

// ── NotificationsProvider ─────────────────────────────────────────────────────
class NotificationsProvider extends ChangeNotifier {
  List<NotificationModel> _notifications = [];
  StreamSubscription<List<NotificationModel>>? _sub;

  NotificationsProvider() {
    // Admin-level: stream all broadcast notifications (targetUid == null)
    _sub = FirestoreService.streamNotifications('').listen((notifs) {
      _notifications = notifs;
      notifyListeners();
    });
  }

  List<NotificationModel> get notifications => _notifications;
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

// ── LeaderboardProvider ───────────────────────────────────────────────────────
class LeaderboardProvider extends ChangeNotifier {
  final List<LeaderboardEntry> _entries = [];

  List<LeaderboardEntry> get entries => _entries;
}
