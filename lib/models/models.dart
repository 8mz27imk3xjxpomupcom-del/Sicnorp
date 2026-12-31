import 'package:cloud_firestore/cloud_firestore.dart';

class DirectoryEntry {
  final String uid;
  final String displayName;
  final String identifierType;
  final String identifierMasked;

  const DirectoryEntry({
    required this.uid,
    required this.displayName,
    required this.identifierType,
    required this.identifierMasked,
  });

  factory DirectoryEntry.fromMap(Map<String, dynamic> map) {
    return DirectoryEntry(
      uid: map['uid'] as String,
      displayName: map['displayName'] as String,
      identifierType: map['identifierType'] as String? ?? 'email',
      identifierMasked: map['identifierMasked'] as String? ?? '',
    );
  }
}

class ContactItem {
  final String id;
  final String peerUid;
  final String displayName;
  final String identifier;
  final bool isFavorite;
  final String groupName;
  final DateTime createdAt;

  const ContactItem({
    required this.id,
    required this.peerUid,
    required this.displayName,
    required this.identifier,
    required this.isFavorite,
    required this.groupName,
    required this.createdAt,
  });

  factory ContactItem.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return ContactItem(
      id: doc.id,
      peerUid: d['peerUid'] as String? ?? '',
      displayName: d['displayName'] as String? ?? '',
      identifier: d['identifier'] as String? ?? '',
      isFavorite: d['isFavorite'] as bool? ?? false,
      groupName: d['groupName'] as String? ?? '',
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}

class CallLogItem {
  final String id;
  final String callId;
  final String peerUid;
  final String peerName;
  final String peerIdentifier;
  final String direction; // incoming | outgoing | missed
  final int durationSeconds;
  final bool isPaklonk;
  final bool isSicnorp;
  final int flipCount;
  final DateTime createdAt;

  const CallLogItem({
    required this.id,
    required this.callId,
    required this.peerUid,
    required this.peerName,
    required this.peerIdentifier,
    required this.direction,
    required this.durationSeconds,
    required this.isPaklonk,
    required this.isSicnorp,
    required this.flipCount,
    required this.createdAt,
  });

  factory CallLogItem.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return CallLogItem(
      id: doc.id,
      callId: d['callId'] as String? ?? '',
      peerUid: d['peerUid'] as String? ?? '',
      peerName: d['peerName'] as String? ?? '',
      peerIdentifier: d['peerIdentifier'] as String? ?? '',
      direction: d['direction'] as String? ?? 'missed',
      durationSeconds: (d['durationSeconds'] as num?)?.toInt() ?? 0,
      isPaklonk: d['isPaklonk'] as bool? ?? false,
      isSicnorp: d['isSicnorp'] as bool? ?? false,
      flipCount: (d['flipCount'] as num?)?.toInt() ?? 0,
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  String get formattedDuration {
    final mins = (durationSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (durationSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }
}

class CallSession {
  final String id;
  final String originalCallerUid;
  final String originalCalleeUid;
  final String currentCallerUid;
  final String currentCalleeUid;
  final String callerName;
  final String calleeName;
  final String callerIdentifier;
  final String calleeIdentifier;
  final String status;
  final int flipCount;
  final bool callerAutoConnectOnFlip;
  final bool calleeAutoConnectOnFlip;
  final Map<String, dynamic> offer;
  final Map<String, dynamic>? answer;
  final String endedBy;
  final int durationSeconds;

  const CallSession({
    required this.id,
    required this.originalCallerUid,
    required this.originalCalleeUid,
    required this.currentCallerUid,
    required this.currentCalleeUid,
    required this.callerName,
    required this.calleeName,
    required this.callerIdentifier,
    required this.calleeIdentifier,
    required this.status,
    required this.flipCount,
    required this.callerAutoConnectOnFlip,
    required this.calleeAutoConnectOnFlip,
    required this.offer,
    required this.answer,
    required this.endedBy,
    required this.durationSeconds,
  });

  factory CallSession.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return CallSession(
      id: doc.id,
      originalCallerUid: d['originalCallerUid'] as String,
      originalCalleeUid: d['originalCalleeUid'] as String,
      currentCallerUid: d['currentCallerUid'] as String,
      currentCalleeUid: d['currentCalleeUid'] as String,
      callerName: d['callerName'] as String,
      calleeName: d['calleeName'] as String,
      callerIdentifier: d['callerIdentifier'] as String,
      calleeIdentifier: d['calleeIdentifier'] as String,
      status: d['status'] as String,
      flipCount: (d['flipCount'] as num?)?.toInt() ?? 0,
      callerAutoConnectOnFlip: d['callerAutoConnectOnFlip'] as bool? ?? false,
      calleeAutoConnectOnFlip: d['calleeAutoConnectOnFlip'] as bool? ?? false,
      offer: Map<String, dynamic>.from(d['offer'] as Map),
      answer: d['answer'] == null ? null : Map<String, dynamic>.from(d['answer'] as Map),
      endedBy: d['endedBy'] as String? ?? '',
      durationSeconds: (d['durationSeconds'] as num?)?.toInt() ?? 0,
    );
  }

  bool get isRinging => status == 'ringing' || status == 'inverted_ringing';
  bool get isActive => status == 'active' || status == 'inverted_active';
  bool get isTerminal =>
      status == 'ended' || status == 'declined' || status == 'missed' || status == 'paklonk';
  bool isLogicalCaller(String uid) => currentCallerUid == uid;
  bool isOriginalOfferer(String uid) => originalCallerUid == uid;
  String peerNameFor(String uid) => currentCallerUid == uid ? calleeName : callerName;
  String peerIdentifierFor(String uid) =>
      currentCallerUid == uid ? calleeIdentifier : callerIdentifier;
  String peerUidFor(String uid) => currentCallerUid == uid ? currentCalleeUid : currentCallerUid;
}