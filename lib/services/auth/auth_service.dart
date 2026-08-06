import 'package:firebase_auth/firebase_auth.dart';

import '../../models/auth_user.dart';

class AuthService {
  AuthService({FirebaseAuth? firebaseAuth})
    : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  final FirebaseAuth _firebaseAuth;

  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  User? get currentUser => _firebaseAuth.currentUser;

  Stream<AuthUser?> get authUserChanges {
    return authStateChanges.map(_authUserFromFirebaseUser);
  }

  AuthUser? get currentAuthUser => _authUserFromFirebaseUser(currentUser);

  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) {
    return _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<UserCredential> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) {
    return _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signOut() {
    return _firebaseAuth.signOut();
  }
}

AuthUser? _authUserFromFirebaseUser(User? user) {
  if (user == null) {
    return null;
  }

  return AuthUser(
    id: user.uid,
    displayName: user.displayName,
    email: user.email,
  );
}
