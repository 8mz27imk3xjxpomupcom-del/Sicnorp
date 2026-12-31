import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../models/models.dart';
import 'auth_service.dart';

class CallBackendService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<DirectoryEntry?> lookupByIdentifier(String rawInput) async {
    if (rawInput.trim().isEmpty) return null;
    final hash = AuthService.sha256Hash(rawInput);
    final doc = await _db.collection('directory').doc(hash).get();
    if (!doc.exists || doc.data() == null) return null;
    return DirectoryEntry.fromMap(doc.data()!);
  }

  Future<Map<String, dynamic>> getMyProfile() async {
    final uid = _auth.currentUser!.uid;
    final snap = await _db.collection('users').doc(uid).get();
    return snap.data() ?? {};
  }

  Future<void> addContact({
    required String displayName,
    required String rawIdentifier,
    bool isFavorite = false,
    String groupName = '',
  }) async {
    final entry = await lookupByIdentifier(rawIdentifier);
    if (entry == null) throw StateError('USER_NOT_FOUND');
    final uid = _auth.currentUser!.uid;
    if (entry.uid == uid) throw StateError('CANNOT_ADD_SELF');

    await _db.collection('users').doc(uid).collection('contacts').doc(entry.uid).set({
      'peerUid': entry.uid,
      'displayName': displayName.trim().isEmpty ? entry.displayName : displayName.trim(),
      'identifier': AuthService.normalizeIdentifier(rawIdentifier),
      'isFavorite': isFavorite,
      'groupName': groupName.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<ContactItem>> watchContacts() {
    final uid = _auth.currentUser!.uid;
    return _db
        .collection('users')
        .doc(uid)
        .collection('contacts')
        .orderBy('displayName')
        .snapshots()
        .map((snap) => snap.docs.map(ContactItem.fromDoc).toList());
  }

  Stream<List<CallLogItem>> watchCallLogs({bool missedOnly = false}) {
    final uid = _auth.currentUser!.uid;
    Query<Map<String, dynamic>> query = _db
        .collection('users')
        .doc(uid)
        .collection('call_logs')
        .orderBy('createdAt', descending: true)
        .limit(100);
    if (missedOnly) {
      query = query.where('direction', isEqualTo: 'missed');
    }
    return query.snapshots().map((snap) => snap.docs.map(CallLogItem.fromDoc).toList());
  }

  Future<void> clearAllCallLogs() async {
    final uid = _auth.currentUser!.uid;
    final snap = await _db.collection('users').doc(uid).collection('call_logs').limit(200).get();
    final batch = _db.batch();
    for (final doc in snap.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  Future<List<Map<String, dynamic>>> fetchIceServers() async {
    final user = _auth.currentUser;
    if (user == null || AppConfig.workerBaseUrl.contains('YOUR-SUBDOMAIN')) {
      return AppConfig.fallbackIceServers;
    }
    try {
      final token = await user.getIdToken();
      final res = await http
          .get(
            Uri.parse('${AppConfig.workerBaseUrl}/turn-credentials'),
            headers: {'Authorization': 'Bearer $token'},
          )
          .timeout(const Duration(seconds: 5));
      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body) as Map<String, dynamic>;
        final servers = decoded['iceServers'] as List<dynamic>?;
        if (servers != null && servers.isNotEmpty) {
          return servers.map((e) => Map<String, dynamic>.from(e as Map)).toList();
        }
      }
    } catch (_) {}
    return AppConfig.fallbackIceServers;
  }

  Future<void> dispatchIncomingPush(String callId) async {
    final user = _auth.currentUser;
    if (user == null || AppConfig.workerBaseUrl.contains('YOUR-SUBDOMAIN')) return;
    try {
      final token = await user.getIdToken();
      await http
          .post(
            Uri.parse('${AppConfig.workerBaseUrl}/notify-call'),
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({'callId': callId}),
          )
          .timeout(const Duration(seconds: 6));
    } catch (_) {}
  }
}