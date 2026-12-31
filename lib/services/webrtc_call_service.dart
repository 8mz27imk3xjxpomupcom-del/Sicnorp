import 'dart:async';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import '../models/models.dart';
import 'call_backend_service.dart';

class WebRtcCallService extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final CallBackendService _backend = CallBackendService();

  RTCPeerConnection? _pc;
  MediaStream? _localStream;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _callSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _candSub;

  CallSession? _currentSession;
  bool _isConnected = false;
  bool _isMuted = false;
  bool _isSpeakerOn = false;
  bool _isGeneratingAnswer = false;
  bool _disposing = false;
  Timer? _durationTimer;
  int _elapsedSeconds = 0;

  CallSession? get currentSession => _currentSession;
  bool get isConnected => _isConnected;
  bool get isMuted => _isMuted;
  bool get isSpeakerOn => _isSpeakerOn;
  int get elapsedSeconds => _elapsedSeconds;
  String? get myUid => _auth.currentUser?.uid;

  String get formattedTimer {
    final m = (_elapsedSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (_elapsedSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  String _generateCallId() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
    final rand = Random.secure();
    return List.generate(24, (_) => chars[rand.nextInt(chars.length)]).join();
  }

  Future<RTCPeerConnection> _initPeerConnection({
    required String callId,
    required bool isOfferer,
  }) async {
    final iceServers = await _backend.fetchIceServers();
    final pc = await createPeerConnection({
      'iceServers': iceServers,
      'sdpSemantics': 'unified-plan',
    });

    _localStream = await navigator.mediaDevices.getUserMedia({
      'audio': {
        'echoCancellation': true,
        'noiseSuppression': true,
        'autoGainControl': true,
      },
      'video': false,
    });

    for (final track in _localStream!.getAudioTracks()) {
      await pc.addTrack(track, _localStream!);
    }

    final myCandCollection = isOfferer ? 'offererCandidates' : 'answererCandidates';
    pc.onIceCandidate = (candidate) {
      if (candidate.candidate == null || myUid == null) return;
      _db.collection('calls').doc(callId).collection(myCandCollection).add({
        'candidate': candidate.candidate!,
        'sdpMid': candidate.sdpMid ?? '',
        'sdpMLineIndex': candidate.sdpMLineIndex ?? 0,
        'senderUid': myUid!,
        'createdAt': FieldValue.serverTimestamp(),
      });
    };

    pc.onConnectionState = (state) {
      if (state == RTCPeerConnectionState.RTCPeerConnectionStateConnected) {
        _startTimerIfNeeded();
        _isConnected = true;
        notifyListeners();
      } else if (state == RTCPeerConnectionState.RTCPeerConnectionStateFailed ||
          state == RTCPeerConnectionState.RTCPeerConnectionStateDisconnected) {
        _isConnected = false;
        notifyListeners();
      }
    };

    return pc;
  }

  void _listenRemoteCandidates(String callId, {required bool isOfferer}) {
    final remoteCollection = isOfferer ? 'answererCandidates' : 'offererCandidates';
    _candSub?.cancel();
    _candSub = _db
        .collection('calls')
        .doc(callId)
        .collection(remoteCollection)
        .snapshots()
        .listen((snap) async {
      for (final change in snap.docChanges) {
        if (change.type == DocumentChangeType.added && _pc != null) {
          final d = change.doc.data();
          if (d == null) continue;
          try {
            await _pc!.addCandidate(RTCIceCandidate(
              d['candidate'] as String,
              d['sdpMid'] as String?,
              (d['sdpMLineIndex'] as num?)?.toInt(),
            ));
          } catch (_) {}
        }
      }
    });
  }

  void _startTimerIfNeeded() {
    if (_durationTimer != null) return;
    _elapsedSeconds = 0;
    _durationTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _elapsedSeconds++;
      notifyListeners();
    });
  }

  /// Инициализация исходящего звонка (Offerer)
  Future<String> startOutgoingCall({
    required DirectoryEntry callee,
    required bool autoConnectOnFlip,
  }) async {
    final user = _auth.currentUser!;
    final profile = await _backend.getMyProfile();
    final callerName = (profile['displayName'] as String?) ?? user.displayName ?? 'User';
    final callerIdentifier = (profile['identifierMasked'] as String?) ?? user.email ?? '';

    final callId = _generateCallId();
    _pc = await _initPeerConnection(callId: callId, isOfferer: true);

    final offer = await _pc!.createOffer({
      'offerToReceiveAudio': true,
      'offerToReceiveVideo': false,
    });
    await _pc!.setLocalDescription(offer);

    final callRef = _db.collection('calls').doc(callId);
    final userRef = _db.collection('users').doc(user.uid);
    final batch = _db.batch();

    batch.set(callRef, {
      'originalCallerUid': user.uid,
      'originalCalleeUid': callee.uid,
      'currentCallerUid': user.uid,
      'currentCalleeUid': callee.uid,
      'callerName': callerName,
      'calleeName': callee.displayName,
      'callerIdentifier': callerIdentifier,
      'calleeIdentifier': callee.identifierMasked,
      'status': 'ringing',
      'flipCount': 0,
      'callerAutoConnectOnFlip': autoConnectOnFlip,
      'calleeAutoConnectOnFlip': false,
      'offer': {'type': offer.type, 'sdp': offer.sdp},
      'answer': null,
      'endedBy': '',
      'durationSeconds': 0,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'endedAt': null,
    });

    // Обновляем timestamp для rate limit в Security Rules
    batch.update(userRef, {
      'lastCallCreatedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    await batch.commit();
    _listenRemoteCandidates(callId, isOfferer: true);
    _attachCallListener(callId);

    // Отправка FCM-пуша через Cloudflare Worker
    unawaited(_backend.dispatchIncomingPush(callId));
    return callId;
  }

  /// Присоединение к входящему вызову (без открытия микрофона до Accept / Sicnorp)
  Future<void> attachIncomingCall(String callId) async {
    final snap = await _db.collection('calls').doc(callId).get();
    if (!snap.exists) return;
    _currentSession = CallSession.fromDoc(snap);
    _attachCallListener(callId);
    notifyListeners();
  }

  void _attachCallListener(String callId) {
    _callSub?.cancel();
    _callSub = _db.collection('calls').doc(callId).snapshots().listen((snap) async {
      if (!snap.exists || _disposing) return;
      final session = CallSession.fromDoc(snap);
      _currentSession = session;
      final uid = myUid;
      if (uid == null) return;

      // Если пришёл Answer и мы Offerer — завершаем рукопожатие DTLS-SRTP
      if (session.isOriginalOfferer(uid) && session.answer != null && _pc != null) {
        final remoteDesc = await _pc!.getRemoteDescription();
        if (remoteDesc == null) {
          await _pc!.setRemoteDescription(RTCSessionDescription(
            session.answer!['sdp'] as String,
            session.answer!['type'] as String,
          ));
          _listenRemoteCandidates(callId, isOfferer: true);
        }
      }

      // Если произошло автосоединение через Sicnorp, а Answer должен создать originalCalleeUid
      if (session.status == 'inverted_active' &&
          !session.isOriginalOfferer(uid) &&
          session.answer == null &&
          !_isGeneratingAnswer) {
        await _createAndPublishAnswer(session);
      }

      if (session.isActive && session.answer != null) {
        _startTimerIfNeeded();
      }

      if (session.isTerminal) {
        await _cleanupPeerOnly();
      }
      notifyListeners();
    });
  }

  Future<void> _createAndPublishAnswer(CallSession session) async {
    _isGeneratingAnswer = true;
    try {
      _pc ??= await _initPeerConnection(callId: session.id, isOfferer: false);
      final remoteDesc = await _pc!.getRemoteDescription();
      if (remoteDesc == null) {
        await _pc!.setRemoteDescription(RTCSessionDescription(
          session.offer['sdp'] as String,
          session.offer['type'] as String,
        ));
      }
      final answer = await _pc!.createAnswer({
        'offerToReceiveAudio': true,
        'offerToReceiveVideo': false,
      });
      await _pc!.setLocalDescription(answer);
      _listenRemoteCandidates(session.id, isOfferer: false);

      await _db.collection('calls').doc(session.id).update({
        'answer': {'type': answer.type, 'sdp': answer.sdp},
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } finally {
      _isGeneratingAnswer = false;
    }
  }

  /// 1. ACCEPT / ПРИНЯТЬ
  Future<void> acceptCall() async {
    final session = _currentSession;
    final uid = myUid;
    if (session == null || uid == null || session.currentCalleeUid != uid) return;

    if (!session.isOriginalOfferer(uid) && session.answer == null) {
      _pc ??= await _initPeerConnection(callId: session.id, isOfferer: false);
      await _pc!.setRemoteDescription(RTCSessionDescription(
        session.offer['sdp'] as String,
        session.offer['type'] as String,
      ));
      final answer = await _pc!.createAnswer({
        'offerToReceiveAudio': true,
        'offerToReceiveVideo': false,
      });
      await _pc!.setLocalDescription(answer);
      _listenRemoteCandidates(session.id, isOfferer: false);

      await _db.collection('calls').doc(session.id).update({
        'status': 'active',
        'answer': {'type': answer.type, 'sdp': answer.sdp},
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } else {
      await _db.collection('calls').doc(session.id).update({
        'status': 'active',
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
    _startTimerIfNeeded();
  }

  /// 2. DECLINE / ОТКЛОНИТЬ
  Future<void> declineCall() async {
    final session = _currentSession;
    final uid = myUid;
    if (session == null || uid == null || !session.isRinging) return;

    final batch = _db.batch();
    final callRef = _db.collection('calls').doc(session.id);

    batch.update(callRef, {
      'status': 'declined',
      'endedBy': uid,
      'durationSeconds': 0,
      'endedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    _writeMirroredLogs(
      batch: batch,
      session: session,
      callerDirection: 'outgoing',
      calleeDirection: 'missed',
      durationSeconds: 0,
      isPaklonk: false,
    );

    await batch.commit();
    await _cleanupPeerOnly();
  }

  /// 3. SICNORP / СЫКЛОНИТЬ — зеркальный разворот вызова без сброса сессии
  Future<void> sicnorpCall() async {
    final session = _currentSession;
    final uid = myUid;
    if (session == null || uid == null || !session.isRinging) return;
    if (session.currentCalleeUid != uid) return;

    final autoConnect = session.currentCallerUid == session.originalCallerUid
        ? session.callerAutoConnectOnFlip
        : session.calleeAutoConnectOnFlip;

    final nextStatus = autoConnect ? 'inverted_active' : 'inverted_ringing';
    final nextFlip = session.flipCount + 1;

    Map<String, dynamic>? immediateAnswer;
    if (autoConnect && !session.isOriginalOfferer(uid) && session.answer == null) {
      _pc ??= await _initPeerConnection(callId: session.id, isOfferer: false);
      await _pc!.setRemoteDescription(RTCSessionDescription(
        session.offer['sdp'] as String,
        session.offer['type'] as String,
      ));
      final answer = await _pc!.createAnswer({
        'offerToReceiveAudio': true,
        'offerToReceiveVideo': false,
      });
      await _pc!.setLocalDescription(answer);
      _listenRemoteCandidates(session.id, isOfferer: false);
      immediateAnswer = {'type': answer.type, 'sdp': answer.sdp};
    }

    await _db.collection('calls').doc(session.id).update({
      'currentCallerUid': session.currentCalleeUid,
      'currentCalleeUid': session.currentCallerUid,
      'callerName': session.calleeName,
      'calleeName': session.callerName,
      'callerIdentifier': session.calleeIdentifier,
      'calleeIdentifier': session.callerIdentifier,
      'status': nextStatus,
      'flipCount': nextFlip,
      if (immediateAnswer != null) 'answer': immediateAnswer,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    if (autoConnect) _startTimerIfNeeded();
  }

  /// 4. PAPIP / ПАКЛОНК — мгновенный сброс без аудио, но обоим пишется Пропущенный 00:12
  Future<void> paklonkCall() async {
    final session = _currentSession;
    final uid = myUid;
    if (session == null || uid == null || !session.isRinging) return;
    if (session.currentCalleeUid != uid) return;

    final batch = _db.batch();
    final callRef = _db.collection('calls').doc(session.id);

    batch.update(callRef, {
      'status': 'paklonk',
      'endedBy': uid,
      'durationSeconds': 12,
      'endedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    _writeMirroredLogs(
      batch: batch,
      session: session,
      callerDirection: 'missed',
      calleeDirection: 'missed',
      durationSeconds: 12,
      isPaklonk: true,
    );

    await batch.commit();
    await _cleanupPeerOnly();
  }

  /// Завершение или отмена текущего звонка
  Future<void> hangUp() async {
    final session = _currentSession;
    final uid = myUid;
    if (session == null || uid == null) return;
    if (session.isTerminal) {
      await clearSession();
      return;
    }

    final batch = _db.batch();
    final callRef = _db.collection('calls').doc(session.id);

    if (session.isRinging && session.currentCallerUid == uid) {
      batch.update(callRef, {
        'status': 'missed',
        'endedBy': uid,
        'durationSeconds': 0,
        'endedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      _writeMirroredLogs(
        batch: batch,
        session: session,
        callerDirection: 'outgoing',
        calleeDirection: 'missed',
        durationSeconds: 0,
        isPaklonk: false,
      );
    } else if (session.isActive) {
      batch.update(callRef, {
        'status': 'ended',
        'endedBy': uid,
        'durationSeconds': _elapsedSeconds,
        'endedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      _writeMirroredLogs(
        batch: batch,
        session: session,
        callerDirection: 'outgoing',
        calleeDirection: 'incoming',
        durationSeconds: _elapsedSeconds,
        isPaklonk: false,
      );
    } else {
      await declineCall();
      return;
    }

    await batch.commit();
    await _cleanupPeerOnly();
  }

  void _writeMirroredLogs({
    required WriteBatch batch,
    required CallSession session,
    required String callerDirection,
    required String calleeDirection,
    required int durationSeconds,
    required bool isPaklonk,
  }) {
    final callerLogRef = _db
        .collection('users')
        .doc(session.currentCallerUid)
        .collection('call_logs')
        .doc('${session.id}_${session.currentCallerUid}');

    final calleeLogRef = _db
        .collection('users')
        .doc(session.currentCalleeUid)
        .collection('call_logs')
        .doc('${session.id}_${session.currentCalleeUid}');

    batch.set(callerLogRef, {
      'callId': session.id,
      'peerUid': session.currentCalleeUid,
      'peerName': session.calleeName,
      'peerIdentifier': session.calleeIdentifier,
      'direction': callerDirection,
      'durationSeconds': durationSeconds,
      'isPaklonk': isPaklonk,
      'isSicnorp': session.flipCount > 0,
      'flipCount': session.flipCount,
      'createdAt': FieldValue.serverTimestamp(),
    });

    batch.set(calleeLogRef, {
      'callId': session.id,
      'peerUid': session.currentCallerUid,
      'peerName': session.callerName,
      'peerIdentifier': session.callerIdentifier,
      'direction': calleeDirection,
      'durationSeconds': durationSeconds,
      'isPaklonk': isPaklonk,
      'isSicnorp': session.flipCount > 0,
      'flipCount': session.flipCount,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> toggleMute() async {
    _isMuted = !_isMuted;
    final tracks = _localStream?.getAudioTracks() ?? [];
    for (final track in tracks) {
      track.enabled = !_isMuted;
    }
    notifyListeners();
  }

  Future<void> toggleSpeaker() async {
    _isSpeakerOn = !_isSpeakerOn;
    await Helper.setSpeakerphoneOn(_isSpeakerOn);
    notifyListeners();
  }

  Future<void> _cleanupPeerOnly() async {
    _durationTimer?.cancel();
    _durationTimer = null;
    _isConnected = false;
    _isMuted = false;
    _isSpeakerOn = false;

    if (_localStream != null) {
      for (final t in _localStream!.getTracks()) {
        await t.stop();
      }
      await _localStream!.dispose();
      _localStream = null;
    }
    if (_pc != null) {
      await _pc!.close();
      await _pc!.dispose();
      _pc = null;
    }
    await _candSub?.cancel();
    _candSub = null;
  }

  Future<void> clearSession() async {
    await _callSub?.cancel();
    _callSub = null;
    await _cleanupPeerOnly();
    _currentSession = null;
    _elapsedSeconds = 0;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposing = true;
    _durationTimer?.cancel();
    _callSub?.cancel();
    _candSub?.cancel();
    _localStream?.dispose();
    _pc?.dispose();
    super.dispose();
  }
}