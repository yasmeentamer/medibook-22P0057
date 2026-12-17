import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../contract/services.dart';

class FirebaseAuthService implements AuthService {
  FirebaseAuthService({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _givenAuth = auth,
      _givenFirestore = firestore;

  final FirebaseAuth? _givenAuth;
  final FirebaseFirestore? _givenFirestore;

  FirebaseAuth get _auth => _givenAuth ?? FirebaseAuth.instance;
  FirebaseFirestore get _firestore =>
      _givenFirestore ?? FirebaseFirestore.instance;

  @override
  String? get currentEmail => _auth.currentUser?.email;

  @override
  Future<void> signIn(String email, String password) async {
    try {
      final result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      unawaited(_saveUser(result.user));
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(e.message ?? e.code);
    }
  }

  @override
  Future<void> register(String email, String password) async {
    try {
      final result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      unawaited(_saveUser(result.user));
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(e.message ?? e.code);
    }
  }

  @override
  Future<void> signOut() async {
    await _auth.signOut();
  }


  Future<void> _saveUser(User? user) async {
    if (user == null) return;
    try {
      await _firestore.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'email': user.email,
        'lastLoginAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      debugPrint('User saved to Firestore');
    } catch (e) {
      debugPrint('Could not save user to Firestore: $e');
    }
  }
}
