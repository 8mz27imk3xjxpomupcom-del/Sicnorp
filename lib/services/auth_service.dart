import 'dart:convert';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  static String normalizeIdentifier(String raw) {
    final trimmed = raw.trim();
    if (trimmed.contains('@')) return trimmed.toLowerCase();
    final cleaned = trimmed.replaceAll(RegExp(r'[^0-9+]'), '');
    if (cleaned.startsWith('8') && cleaned.length == 11) {
      return '+7${cleaned.substring(1)}';
    }
    if (!cleaned.startsWith('+') && cleaned.length >= 10) {
      return '+$cleaned';
    }
    return cleaned;
  }

  static String sha256Hash(String input) {
    final normalized = normalizeIdentifier(input);
    return sha256.convert(utf8.encode(normalized)).toString();
  }

  static String maskIdentifier(String raw) {
    final norm = normalizeIdentifier(raw);
    if (norm.contains('@')) {
      final parts = norm.split('@');
      final name = parts[0];
      final visible = name.length <= 2 ? name[0] : name.substring(0, 2);
      return '$visible***@${parts[1]}';
    }
    if (norm.length <= 6) return norm;
    return '${norm.substring(0, 3)}***${norm.substring(norm.length - 4)}';
  }

  static String _clip(String value, int maxLen) =>
      value.length <= maxLen ? value : value.substring(0, maxLen);

  /// Вход через нативное окно выбора Google-аккаунта.
  /// Возвращает false, если пользователь просто закрыл окно выбора.
  Future<bool> signInWithGoogle() async {
    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) return false;

    final googleAuth = await googleUser.authentication;
    if (googleAuth.idToken == null && googleAuth.accessToken == null) {
      throw StateError('GOOGLE_AUTH_TOKEN_MISSING');
    }

    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );
    await _auth.signInWithCredential(credential);
    return true;
  }

  Future<void> completeVerifiedSession() async {
    final user = _auth.currentUser;
    if (user == null || !user.emailVerified) return;
    await user.getIdToken(true);
    await ensureProfileWithAutoNumber();
    try {
      await syncFcmToken();
    } catch (_) {}
  }

  Future<String> ensureProfileWithAutoNumber({String? fallbackName}) async {
    final user = _auth.currentUser;
    if (user == null || !user.emailVerified) {
      throw StateError('EMAIL_NOT_VERIFIED');
    }

    final userRef = _db.collection('users').doc(user.uid);
    final existing = await userRef.get();
    if (existing.exists) {
      return (existing.data()?['identifierMasked'] as String?) ?? '';
    }

    final rawEmail = user.email?.trim().toLowerCase() ?? '';
    if (rawEmail.isEmpty) {
      throw StateError('EMAIL_MISSING');
    }

    final rawName = (fallbackName?.trim().isNotEmpty == true)
        ? fallbackName!.trim()
        : (user.displayName?.trim().isNotEmpty == true
            ? user.displayName!.trim()
            : rawEmail.split('@').first);
    final safeName = _clip(rawName.trim().isEmpty ? 'User' : rawName.trim(), 60);

    final emailHash = sha256Hash(rawEmail);
    final maskedEmail = _clip(maskIdentifier(rawEmail), 80);
    final rawToken = await _safeGetFcmToken();
    final safeToken = rawToken.length <= 4096 ? rawToken : '';
    final emailDirRef = _db.collection('directory').doc(emailHash);
    final rng = Random.secure();

    for (int attempt = 0; attempt < 15; attempt++) {
      final candidate = (1000000 + rng.nextInt(9000000)).toString();
      final phoneHash = sha256Hash(candidate);
      final combinedMasked = '$candidate · $maskedEmail';
      final profileMasked =
          combinedMasked.length <= 80 ? combinedMasked : maskedEmail;

      final numRef = _db.collection('number_index').doc(candidate);
      final phoneDirRef = _db.collection('directory').doc(phoneHash);

      final created = await _db.runTransaction<bool>((tx) async {
        final userSnap = await tx.get(userRef);
        final numSnap = await tx.get(numRef);
        final phoneDirSnap = await tx.get(phoneDirRef);

        if (userSnap.exists) return true;
        if (numSnap.exists || phoneDirSnap.exists) return false;

        tx.set(numRef, {
          'uid': user.uid,
          'createdAt': FieldValue.serverTimestamp(),
        });
        tx.set(userRef, {
          'displayName': safeName,
          'emailHash': emailHash,
          'phoneHash': phoneHash,
          'identifierMasked': profileMasked,
          'fcmToken': safeToken,
          'autoConnectOnFlip': false,
          'lastCallCreatedAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
        tx.set(emailDirRef, {
          'uid': user.uid,
          'displayName': safeName,
          'identifierType': 'email',
          'identifierMasked': maskedEmail,
          'updatedAt': FieldValue.serverTimestamp(),
        });
        tx.set(phoneDirRef, {
          'uid': user.uid,
          'displayName': safeName,
          'identifierType': 'phone',
          'identifierMasked': candidate,
          'updatedAt': FieldValue.serverTimestamp(),
        });
        return true;
      });

      if (created) return candidate;
    }

    throw StateError('FAILED_TO_ALLOCATE_NUMBER');
  }

  Future<void> syncFcmToken() async {
    final user = _auth.currentUser;
    if (user == null || !user.emailVerified) return;
    final token = await _safeGetFcmToken();
    if (token.isEmpty || token.length > 4096) return;
    await _db.collection('users').doc(user.uid).update({
      'fcmToken': token,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> syncAutoConnectSetting(bool autoConnect) async {
    final user = _auth.currentUser;
    if (user == null || !user.emailVerified) return;
    await _db.collection('users').doc(user.uid).update({
      'autoConnectOnFlip': autoConnect,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<String> _safeGetFcmToken() async {
    try {
      return await FirebaseMessaging.instance.getToken() ?? '';
    } catch (_) {
      return '';
    }
  }

  Future<void> sendVerificationEmail() async {}

  Future<void> signOut() async {
    final user = _auth.currentUser;
    if (user != null && user.emailVerified) {
      try {
        await _db.collection('users').doc(user.uid).update({
          'fcmToken': '',
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } catch (_) {}
    }
    try {
      await _googleSignIn.signOut();
    } catch (_) {}
    await _auth.signOut();
  }
}