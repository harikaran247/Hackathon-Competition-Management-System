import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/app_utils.dart';

// ── UserModel ─────────────────────────────────────────────────────────────────
class UserModel {
  final String uid;
  final String name;
  final String email;
  final String department;
  final String year;
  final String rollNumber;
  final String role; // 'student' | 'admin'
  final String? photoUrl;
  final DateTime createdAt;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.department,
    required this.year,
    this.rollNumber = '',
    this.role = 'student',
    this.photoUrl,
    required this.createdAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> m, String uid) => UserModel(
        uid: uid,
        name: m['name'] ?? '',
        email: m['email'] ?? '',
        department: m['department'] ?? '',
        year: m['year'] ?? '',
        rollNumber: m['rollNumber'] ?? '',
        role: m['role'] ?? 'student',
        photoUrl: m['photoUrl'],
        createdAt: (m['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      );

  Map<String, dynamic> toMap() => {
        'name': name,
        'email': email,
        'department': department,
        'year': year,
        'rollNumber': rollNumber,
        'role': role,
        'photoUrl': photoUrl,
        'createdAt': Timestamp.fromDate(createdAt),
      };
}

// ── EventModel ────────────────────────────────────────────────────────────────
class EventModel {
  final String id;
  final String title;
  final String description;
  final String venue;
  final String date;
  final String registrationDeadline;
  final int maxTeamSize;
  final String status; // 'active' | 'upcoming' | 'ended'
  final String createdBy;
  final DateTime createdAt;
  // Legacy / compat fields
  final String type;
  final int registrations;
  final String prize;
  final String organizer;
  final List<String> tags;

  EventModel({
    required this.id,
    required this.title,
    required this.description,
    required this.venue,
    required this.date,
    required this.registrationDeadline,
    required this.maxTeamSize,
    required this.status,
    required this.createdBy,
    required this.createdAt,
    this.type = 'hackathon',
    this.registrations = 0,
    this.prize = '',
    this.organizer = '',
    this.tags = const [],
  });

  // Convenience getters used by existing UI code
  String get startDate => date;
  String get endDate => registrationDeadline;

  String get statusLabel {
    switch (status) {
      case 'active':
        return 'Ongoing';
      case 'ended':
        return 'Completed';
      default:
        return 'Upcoming';
    }
  }

  static DateTime? _parseDate(String value) {
    if (value.isEmpty) return null;
    final parts = value.trim().split(' ');
    if (parts.length != 3) return null;
    final day = int.tryParse(parts[0]);
    final month = _monthMap[parts[1]];
    final year = int.tryParse(parts[2]);
    if (day == null || month == null || year == null) return null;
    return DateTime(year, month, day);
  }

  static const Map<String, int> _monthMap = {
    'Jan': 1,
    'Feb': 2,
    'Mar': 3,
    'Apr': 4,
    'May': 5,
    'Jun': 6,
    'Jul': 7,
    'Aug': 8,
    'Sep': 9,
    'Oct': 10,
    'Nov': 11,
    'Dec': 12,
  };

  static String computeStatus(String startDate, String endDate) {
    final start = _parseDate(startDate);
    final end = _parseDate(endDate) ?? start;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (start == null) return 'upcoming';

    if (today.isBefore(start)) {
      return 'upcoming';
    }
    if (end != null && (today.isAtSameMomentAs(end) || today.isBefore(end))) {
      return 'active';
    }
    return 'ended';
  }

  factory EventModel.fromDoc(DocumentSnapshot doc) {
    final m = doc.data() as Map<String, dynamic>;
    final dateValue = m['date'] ?? m['startDate'] ?? '';
    final deadlineValue = m['registrationDeadline'] ?? m['endDate'] ?? '';
    return EventModel(
      id: doc.id,
      title: m['title'] ?? '',
      description: m['description'] ?? '',
      venue: m['venue'] ?? '',
      date: dateValue,
      registrationDeadline: deadlineValue,
      maxTeamSize: m['maxTeamSize'] ?? 4,
      status: computeStatus(dateValue, deadlineValue),
      createdBy: m['createdBy'] ?? '',
      createdAt:
          (m['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      type: m['type'] ?? 'hackathon',
      registrations: m['registrations'] ?? 0,
      prize: m['prize'] ?? '',
      organizer: m['organizer'] ?? '',
      tags: List<String>.from(m['tags'] ?? []),
    );
  }

  Map<String, dynamic> toMap() => {
        'title': title,
        'description': description,
        'venue': venue,
        'date': date,
        'registrationDeadline': registrationDeadline,
        'maxTeamSize': maxTeamSize,
        'status': computeStatus(date, registrationDeadline),
        'createdBy': createdBy,
        'createdAt': Timestamp.fromDate(createdAt),
        'type': type,
        'registrations': registrations,
        'prize': prize,
        'organizer': organizer,
        'tags': tags,
        // legacy keys so old UI code still resolves
        'startDate': date,
        'endDate': registrationDeadline,
      };
}

// ── TeamModel ─────────────────────────────────────────────────────────────────
class TeamModel {
  final String id;
  final String name;
  final String eventId;
  final String eventName;
  final String leaderId;
  final String leaderName;
  final List<String> memberIds;
  final List<String> memberNames;
  final List<String> pendingMemberIds;
  final List<String> pendingMemberNames;
  final int maxSize;
  final String status;
  final String joinCode;

  TeamModel({
    required this.id,
    required this.name,
    required this.eventId,
    required this.eventName,
    required this.leaderId,
    required this.leaderName,
    required this.memberIds,
    required this.memberNames,
    required this.pendingMemberIds,
    required this.pendingMemberNames,
    required this.maxSize,
    required this.status,
    required this.joinCode,
  });

  factory TeamModel.fromDoc(DocumentSnapshot doc) {
    final m = doc.data() as Map<String, dynamic>;
    return TeamModel(
      id: doc.id,
      name: m['name'] ?? '',
      eventId: m['eventId'] ?? '',
      eventName: m['eventName'] ?? '',
      leaderId: m['leaderId'] ?? '',
      leaderName: m['leaderName'] ?? '',
      memberIds: List<String>.from(m['memberIds'] ?? []),
      memberNames: List<String>.from(m['memberNames'] ?? []),
      pendingMemberIds: List<String>.from(m['pendingMemberIds'] ?? []),
      pendingMemberNames: List<String>.from(m['pendingMemberNames'] ?? []),
      maxSize: m['maxSize'] ?? 4,
      status: m['status'] ?? 'active',
      joinCode: m['joinCode'] ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'eventId': eventId,
        'eventName': eventName,
        'leaderId': leaderId,
        'leaderName': leaderName,
        'memberIds': memberIds,
        'memberNames': memberNames,
        'pendingMemberIds': pendingMemberIds,
        'pendingMemberNames': pendingMemberNames,
        'maxSize': maxSize,
        'status': status,
        'joinCode': joinCode,
      };
}

// ── SubmissionModel ───────────────────────────────────────────────────────────
class SubmissionModel {
  final String id;
  // Team info
  final String teamId;
  final String teamName;
  final String leaderId;
  final String leaderName;
  final List<String> memberNames;
  // Event info
  final String eventId;
  final String eventName;
  final String eventType; // 'hackathon' | 'competition'
  // Project info
  final String projectTitle;
  final String description;
  final String? githubLink;
  final String? driveLink;
  final String? demoLink;
  // Uploader info
  final String uploaderName;
  final String uploaderUid;
  // Meta
  final DateTime submittedAt;
  final String status; // 'pending' | 'reviewed'
  final double? score;
  final String? feedback;

  SubmissionModel({
    required this.id,
    required this.teamId,
    required this.teamName,
    this.leaderId = '',
    this.leaderName = '',
    this.memberNames = const [],
    required this.eventId,
    required this.eventName,
    this.eventType = 'hackathon',
    required this.projectTitle,
    required this.description,
    this.githubLink,
    this.driveLink,
    this.demoLink,
    required this.uploaderName,
    required this.uploaderUid,
    required this.submittedAt,
    required this.status,
    this.score,
    this.feedback,
  });

  factory SubmissionModel.fromDoc(DocumentSnapshot doc) {
    final m = doc.data() as Map<String, dynamic>;
    return SubmissionModel(
      id: doc.id,
      teamId: m['teamId'] ?? '',
      teamName: m['teamName'] ?? '',
      leaderId: m['leaderId'] ?? '',
      leaderName: m['leaderName'] ?? '',
      memberNames: List<String>.from(m['memberNames'] ?? []),
      eventId: m['eventId'] ?? '',
      eventName: m['eventName'] ?? '',
      eventType: m['eventType'] ?? 'hackathon',
      projectTitle: m['projectTitle'] ?? '',
      description: m['description'] ?? '',
      githubLink: m['githubLink'],
      driveLink: m['driveLink'],
      demoLink: m['demoLink'],
      uploaderName: m['uploaderName'] ?? m['submittedBy'] ?? '',
      uploaderUid: m['uploaderUid'] ?? m['submittedBy'] ?? '',
      submittedAt:
          (m['submittedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: m['status'] ?? 'pending',
      score: (m['score'] as num?)?.toDouble(),
      feedback: m['feedback'],
    );
  }

  Map<String, dynamic> toMap() => {
        'teamId': teamId,
        'teamName': teamName,
        'leaderId': leaderId,
        'leaderName': leaderName,
        'memberNames': memberNames,
        'eventId': eventId,
        'eventName': eventName,
        'eventType': eventType,
        'projectTitle': projectTitle,
        'description': description,
        'githubLink': githubLink,
        'driveLink': driveLink,
        'demoLink': demoLink,
        'uploaderName': uploaderName,
        'uploaderUid': uploaderUid,
        'submittedAt': Timestamp.fromDate(submittedAt),
        'status': status,
        'score': score,
        'feedback': feedback,
      };
}

// ── NotificationModel ─────────────────────────────────────────────────────────
class NotificationModel {
  final String id;
  final String title;
  final String message;
  final String type; // 'info' | 'success' | 'warning'
  final DateTime createdAt;
  final bool isRead;
  final String? targetUid; // null = broadcast

  NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.createdAt,
    required this.isRead,
    this.targetUid,
  });

  factory NotificationModel.fromDoc(DocumentSnapshot doc) {
    final m = doc.data() as Map<String, dynamic>;
    return NotificationModel(
      id: doc.id,
      title: m['title'] ?? '',
      message: m['message'] ?? '',
      type: m['type'] ?? 'info',
      createdAt:
          (m['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isRead: m['isRead'] ?? false,
      targetUid: m['targetUid'],
    );
  }

  Map<String, dynamic> toMap() => {
        'title': title,
        'message': message,
        'type': type,
        'createdAt': Timestamp.fromDate(createdAt),
        'isRead': isRead,
        'targetUid': targetUid,
      };

  String get time => AppUtils.timeAgo(createdAt);
}

// ── RegistrationModel ─────────────────────────────────────────────────────────
class RegistrationModel {
  final String id;
  final String userId;
  final String userName;
  final String rollNumber;
  final String department;
  final String eventId;
  final String eventName;
  final String? teamId;
  final String? teamName;
  final DateTime registeredAt;
  final String status; // 'confirmed' | 'pending'

  RegistrationModel({
    required this.id,
    required this.userId,
    required this.userName,
    this.rollNumber = '',
    this.department = '',
    required this.eventId,
    required this.eventName,
    this.teamId,
    this.teamName,
    required this.registeredAt,
    required this.status,
  });

  factory RegistrationModel.fromDoc(DocumentSnapshot doc) {
    final m = doc.data() as Map<String, dynamic>;
    return RegistrationModel(
      id: doc.id,
      userId: m['userId'] ?? '',
      userName: m['userName'] ?? '',
      rollNumber: m['rollNumber'] ?? '',
      department: m['department'] ?? '',
      eventId: m['eventId'] ?? '',
      eventName: m['eventName'] ?? '',
      teamId: m['teamId'],
      teamName: m['teamName'],
      registeredAt:
          (m['registeredAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: m['status'] ?? 'confirmed',
    );
  }

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'userName': userName,
        'rollNumber': rollNumber,
        'department': department,
        'eventId': eventId,
        'eventName': eventName,
        'teamId': teamId,
        'teamName': teamName,
        'registeredAt': Timestamp.fromDate(registeredAt),
        'status': status,
      };
}

// ── LeaderboardEntry ──────────────────────────────────────────────────────────
class LeaderboardEntry {
  final int rank;
  final String teamName;
  final String eventName;
  final double score;
  final List<String> members;

  const LeaderboardEntry({
    required this.rank,
    required this.teamName,
    required this.eventName,
    required this.score,
    required this.members,
  });
}
