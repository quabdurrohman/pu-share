import 'package:firebase_auth/firebase_auth.dart';

import 'app_user.dart';
import 'auth_failure.dart';
import 'auth_repository.dart';
import 'token_storage.dart';

/// [AuthRepository] backed by Firebase Authentication (email and password).
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({
    required FirebaseAuth firebaseAuth,
    required TokenStorage tokenStorage,
  })  : _auth = firebaseAuth,
        _tokens = tokenStorage;

  final FirebaseAuth _auth;
  final TokenStorage _tokens;

  @override
  Stream<AppUser?> get user => _auth.userChanges().asyncMap(_onUserChanged);

  @override
  Future<String?> get savedToken async => _tokens.read();

  @override
  Future<void> logIn({required String email, required String password}) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
    } on FirebaseAuthException catch (e) {
      throw AuthFailure.fromCode(e.code);
    }
  }

  @override
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await credential.user?.updateDisplayName(name.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthFailure.fromCode(e.code);
    }
  }

  @override
  Future<void> logOut() => _auth.signOut();

  /// Keeps the saved token in step with Firebase and converts the user.
  Future<AppUser?> _onUserChanged(User? firebaseUser) async {
    if (firebaseUser == null) {
      await _tokens.clear();
      return null;
    }
    try {
      final token = await firebaseUser.getIdToken();
      if (token != null) await _tokens.save(token);
    } on FirebaseAuthException {
      // Offline: keep the token saved last time; Firebase refreshes it later.
    }
    return AppUser(
      id: firebaseUser.uid,
      email: firebaseUser.email ?? '',
      displayName: firebaseUser.displayName,
    );
  }
}
