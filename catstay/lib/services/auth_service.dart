import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models.dart';

class AuthService {
  static final _auth = FirebaseAuth.instance;
  static final _db = FirebaseFirestore.instance;

  static Stream<User?> get authChanges => _auth.authStateChanges();

  static Stream<AppUser?> userStream(String uid) => _db
      .collection('users')
      .doc(uid)
      .snapshots()
      .map((d) => d.exists ? AppUser.fromDoc(d) : null);

  static Future<void> signIn(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email.trim(), password: password);

  /// [role] is 'student' or 'owner'. Admins are created manually (see README).
  static Future<void> signUp(
      {required String email,
      required String password,
      required String name,
      required String role}) async {
    final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(), password: password);
    await cred.user!.updateDisplayName(name);
    await _db.collection('users').doc(cred.user!.uid).set({
      'name': name.trim(),
      'email': email.trim(),
      'role': role,
      'status': 'active',
      'approved': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<void> resetPassword(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  static Future<void> signOut() => _auth.signOut();

  /// Asks for notification permission, saves the device token, joins topics.
  static Future<void> setupPush(String uid, String role) async {
    try {
      final m = FirebaseMessaging.instance;
      final settings = await m.requestPermission();
      if (settings.authorizationStatus == AuthorizationStatus.denied) return;

      // Cloud Functions send this value through Admin SDK's FCM token field.
      // The replacement API exposes a Firebase Installation ID instead.
      // ignore: deprecated_member_use
      final token = await m.getToken();
      if (token != null) {
        await _db.collection('users').doc(uid).update({'fcmToken': token});
      }
      await m.subscribeToTopic('all');
      await m.subscribeToTopic(role);
    } on FirebaseException catch (error, stackTrace) {
      debugPrint(
          'Optional push setup failed (${error.code}): ${error.message}');
      debugPrintStack(stackTrace: stackTrace);
    } on PlatformException catch (error, stackTrace) {
      debugPrint(
          'Optional push setup failed (${error.code}): ${error.message}');
      debugPrintStack(stackTrace: stackTrace);
    }
  }
}
