import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';

class FirestoreService {
  static final _db = FirebaseFirestore.instance;

  // ── Users ──────────────────────────────────────────────────────────────────
  static Future<void> saveUser(UserModel user) async {
    await _db.collection('users').doc(user.uid).set(user.toMap());
  }

  static Future<UserModel?> getUser(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromMap(doc.data()!, doc.id);
  }

  static Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    await _db.collection('users').doc(uid).update(data);
  }

  static Stream<List<UserModel>> streamStudents() {
    return _db
        .collection('users')
        .where('role', isEqualTo: 'student')
        .snapshots()
        .map(
          (s) => s.docs.map((d) => UserModel.fromMap(d.data(), d.id)).toList(),
        );
  }

  static Future<int> getStudentCount() async {
    final snap = await _db
        .collection('users')
        .where('role', isEqualTo: 'student')
        .count()
        .get();
    return snap.count ?? 0;
  }

  // ── Events ─────────────────────────────────────────────────────────────────
  static Future<String> createEvent(EventModel event) async {
    final ref = await _db.collection('events').add(event.toMap());
    return ref.id;
  }

  static Future<void> updateEvent(String id, Map<String, dynamic> data) async {
    await _db.collection('events').doc(id).update(data);
  }

  static Future<void> deleteEvent(String id) async {
    await _db.collection('events').doc(id).delete();
  }

  static Stream<List<EventModel>> streamEvents() {
    return _db
        .collection('events')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map((d) => EventModel.fromDoc(d)).toList());
  }

  static Future<List<EventModel>> getEvents() async {
    final snap = await _db
        .collection('events')
        .orderBy('createdAt', descending: true)
        .get();
    return snap.docs.map((d) => EventModel.fromDoc(d)).toList();
  }

  static Future<int> getEventCount() async {
    final snap = await _db.collection('events').count().get();
    return snap.count ?? 0;
  }

  // ── Teams ──────────────────────────────────────────────────────────────────
  static Future<String> createTeam(TeamModel team) async {
    final ref = await _db.collection('teams').add(team.toMap());
    return ref.id;
  }

  static Future<void> updateTeam(String id, Map<String, dynamic> data) async {
    await _db.collection('teams').doc(id).update(data);
  }

  static Future<void> deleteTeam(String id) async {
    await _db.collection('teams').doc(id).delete();
  }

  static Stream<List<TeamModel>> streamTeams() {
    return _db
        .collection('teams')
        .snapshots()
        .map((s) => s.docs.map((d) => TeamModel.fromDoc(d)).toList());
  }

  static Stream<List<TeamModel>> streamMyTeams(String userId) {
    return _db
        .collection('teams')
        .where('memberIds', arrayContains: userId)
        .snapshots()
        .map((s) => s.docs.map((d) => TeamModel.fromDoc(d)).toList());
  }

  static Future<TeamModel?> getTeamByCode(String code) async {
    final q = await _db
        .collection('teams')
        .where('joinCode', isEqualTo: code)
        .limit(1)
        .get();
    if (q.docs.isEmpty) return null;
    return TeamModel.fromDoc(q.docs.first);
  }

  static Future<void> joinTeam(
    String teamId,
    String userId,
    String userName,
  ) async {
    await _db.collection('teams').doc(teamId).update({
      'memberIds': FieldValue.arrayUnion([userId]),
      'memberNames': FieldValue.arrayUnion([userName]),
    });
  }

  static Future<void> requestToJoinTeam(
    String teamId,
    String userId,
    String userName,
  ) async {
    await _db.collection('teams').doc(teamId).update({
      'pendingMemberIds': FieldValue.arrayUnion([userId]),
      'pendingMemberNames': FieldValue.arrayUnion([userName]),
    });
  }

  static Future<void> approveTeamMember(
    String teamId,
    String userId,
    String userName,
  ) async {
    await _db.collection('teams').doc(teamId).update({
      'pendingMemberIds': FieldValue.arrayRemove([userId]),
      'pendingMemberNames': FieldValue.arrayRemove([userName]),
      'memberIds': FieldValue.arrayUnion([userId]),
      'memberNames': FieldValue.arrayUnion([userName]),
    });
  }

  static Future<void> rejectTeamMember(
    String teamId,
    String userId,
    String userName,
  ) async {
    await _db.collection('teams').doc(teamId).update({
      'pendingMemberIds': FieldValue.arrayRemove([userId]),
      'pendingMemberNames': FieldValue.arrayRemove([userName]),
    });
  }

  static Future<int> getTeamCount() async {
    final snap = await _db.collection('teams').count().get();
    return snap.count ?? 0;
  }

  // ── Registrations ──────────────────────────────────────────────────────────
  static Future<void> registerForEvent(RegistrationModel reg) async {
    await _db.collection('registrations').add(reg.toMap());
    await _db.collection('events').doc(reg.eventId).update({
      'registrations': FieldValue.increment(1),
    });
  }

  static Stream<List<RegistrationModel>> streamMyRegistrations(String userId) {
    return _db
        .collection('registrations')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((s) => s.docs.map((d) => RegistrationModel.fromDoc(d)).toList());
  }

  static Stream<List<RegistrationModel>> streamAllRegistrations() {
    return _db
        .collection('registrations')
        .snapshots()
        .map((s) => s.docs.map((d) => RegistrationModel.fromDoc(d)).toList());
  }

  static Future<int> getRegistrationCount() async {
    final snap = await _db.collection('registrations').count().get();
    return snap.count ?? 0;
  }

  // ── Submissions ────────────────────────────────────────────────────────────
  static Future<void> submitProject(SubmissionModel sub) async {
    await _db.collection('submissions').add(sub.toMap());
  }

  static Stream<List<SubmissionModel>> streamMySubmissions(String teamId) {
    return _db
        .collection('submissions')
        .where('teamId', isEqualTo: teamId)
        .snapshots()
        .map((s) => s.docs.map((d) => SubmissionModel.fromDoc(d)).toList());
  }

  static Stream<List<SubmissionModel>> streamUserSubmissions(String userId) {
    return _db
        .collection('submissions')
        .where('uploaderUid', isEqualTo: userId)
        .snapshots()
        .map((s) => s.docs.map((d) => SubmissionModel.fromDoc(d)).toList());
  }

  static Stream<List<SubmissionModel>> streamAllSubmissions() {
    return _db
        .collection('submissions')
        .snapshots()
        .map((s) => s.docs.map((d) => SubmissionModel.fromDoc(d)).toList());
  }

  static Future<void> reviewSubmission(
    String id,
    double score,
    String feedback,
  ) async {
    final submissionRef = _db.collection('submissions').doc(id);
    final submissionSnap = await submissionRef.get();
    if (!submissionSnap.exists) return;

    final submission = SubmissionModel.fromDoc(submissionSnap);
    await submissionRef.update({
      'score': score,
      'feedback': feedback,
      'status': 'reviewed',
    });

    await updateLeaderboardScore(
      submission.eventId,
      submission.eventName,
      submission.teamId,
      submission.teamName,
      submission.memberNames,
      score,
    );

    // Notify every team member, including the leader/uploader if present.
    final teamSnap = await _db.collection('teams').doc(submission.teamId).get();
    if (teamSnap.exists) {
      final team = TeamModel.fromDoc(teamSnap);
      final memberIds = <String>{...team.memberIds, submission.uploaderUid};
      final message = feedback.isNotEmpty
          ? 'Your team "${submission.teamName}" received ${score.toStringAsFixed(0)}/100. $feedback'
          : 'Your team "${submission.teamName}" received ${score.toStringAsFixed(0)}/100.';

      for (final uid in memberIds) {
        await sendNotification(
          NotificationModel(
            id: '',
            title: 'Project Reviewed',
            message: message,
            type: 'success',
            createdAt: DateTime.now(),
            isRead: false,
            targetUid: uid,
          ),
        );
      }
    }
  }

  static Future<int> getSubmissionCount() async {
    final snap = await _db.collection('submissions').count().get();
    return snap.count ?? 0;
  }

  // ── Leaderboard ────────────────────────────────────────────────────────────
  static Stream<List<Map<String, dynamic>>> streamLeaderboard(String eventId) {
    return _db
        .collection('leaderboard')
        .where('eventId', isEqualTo: eventId)
        .orderBy('score', descending: true)
        .snapshots()
        .map(
          (s) => s.docs.map((d) {
            final data = d.data();
            data['id'] = d.id;
            return data;
          }).toList(),
        );
  }

  static Future<void> updateLeaderboardScore(
    String eventId,
    String eventName,
    String teamId,
    String teamName,
    List<String> members,
    double score,
  ) async {
    final query = await _db
        .collection('leaderboard')
        .where('eventId', isEqualTo: eventId)
        .where('teamId', isEqualTo: teamId)
        .limit(1)
        .get();

    if (query.docs.isNotEmpty) {
      await query.docs.first.reference.update({
        'score': score,
        'teamName': teamName,
        'members': members,
      });
    } else {
      await _db.collection('leaderboard').add({
        'eventId': eventId,
        'eventName': eventName,
        'teamId': teamId,
        'teamName': teamName,
        'members': members,
        'score': score,
      });
    }
  }

  // ── Notifications ──────────────────────────────────────────────────────────
  static Stream<List<NotificationModel>> streamNotifications(String userId) {
    return _db
        .collection('notifications')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (s) => s.docs
              .map((d) => NotificationModel.fromDoc(d))
              .where((n) => n.targetUid == null || n.targetUid == userId)
              .toList(),
        );
  }

  static Future<void> sendNotification(NotificationModel notification) async {
    await _db.collection('notifications').add(notification.toMap());
  }

  static Future<void> markNotificationAsRead(String id) async {
    await _db.collection('notifications').doc(id).update({'isRead': true});
  }
}
