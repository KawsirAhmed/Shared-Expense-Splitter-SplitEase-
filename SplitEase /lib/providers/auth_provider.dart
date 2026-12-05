import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/app_user.dart';
import '../services/firestore_service.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirestoreService _fs;

  User? _user;
  AppUser? _profile;
  bool _loading = true;

  AuthProvider(this._fs) {
    _auth.authStateChanges().listen((u) async {
      _user = u;
      _profile = u == null ? null : await _fs.getUser(u.uid);
      _loading = false;
      notifyListeners();
    });
  }

  User? get user => _user;
  AppUser? get profile => _profile;
  bool get loading => _loading;
  bool get isLoggedIn => _user != null;

  Future<void> register(String name, String email, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim().toLowerCase(),
      password: password,
    );
    await _fs.createUserProfile(
        cred.user!.uid, name.trim(), email.trim().toLowerCase());
    _profile = await _fs.getUser(cred.user!.uid);
    notifyListeners();
  }

  Future<void> login(String email, String password) => _auth.signInWithEmailAndPassword(
        email: email.trim().toLowerCase(),
        password: password,
      );

  Future<void> logout() => _auth.signOut();
}
