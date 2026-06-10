import 'dart:async';
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/firestore_service.dart';

class EventsProvider extends ChangeNotifier {
  List<EventModel> _events = [];
  StreamSubscription<List<EventModel>>? _sub;

  EventsProvider() {
    _sub = FirestoreService.streamEvents().listen((events) {
      _events = events;
      notifyListeners();
    });
  }

  List<EventModel> get events => _events;
  List<EventModel> get hackathons =>
      _events.where((e) => e.type == 'hackathon').toList();
  List<EventModel> get competitions =>
      _events.where((e) => e.type == 'competition').toList();
  List<EventModel> get activeEvents =>
      _events.where((e) => e.status == 'active').toList();

  EventModel? getById(String id) {
    for (var e in _events) {
      if (e.id == id) return e;
    }
    return null;
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
