import 'package:firebase_auth/firebase_auth.dart';

import '../services/auth/auth_service.dart';

typedef AuthCredentialsAction =
    Future<void> Function({required String email, required String password});

class AuthRepository {
  AuthRepository({AuthService? authService})
    : _authService = authService ?? AuthService(),
      _authStateChanges = null,
      _currentUser = null,
      _signIn = null,
      _register = null,
      _signOut = null;

  AuthRepository.test({
    Stream<User?> Function()? authStateChanges,
    User? Function()? currentUser,
    AuthCredentialsAction? signIn,
    AuthCredentialsAction? register,
    Future<void> Function()? signOut,
  }) : _authService = null,
       _authStateChanges = authStateChanges ?? (() => const Stream.empty()),
       _currentUser = currentUser ?? (() => null),
       _signIn = signIn ?? (({required email, required password}) async {}),
       _register = register ?? (({required email, required password}) async {}),
       _signOut = signOut ?? (() async {});

  final AuthService? _authService;
  final Stream<User?> Function()? _authStateChanges;
  final User? Function()? _currentUser;
  final AuthCredentialsAction? _signIn;
  final AuthCredentialsAction? _register;
  final Future<void> Function()? _signOut;

  Stream<User?> get authStateChanges {
    final authStateChanges = _authStateChanges;

    if (authStateChanges != null) {
      return authStateChanges();
    }

    return _authService!.authStateChanges;
  }

  User? get currentUser {
    final currentUser = _currentUser;

    if (currentUser != null) {
      return currentUser();
    }

    return _authService!.currentUser;
  }

  Future<void> signIn({required String email, required String password}) async {
    final signIn = _signIn;

    if (signIn != null) {
      return signIn(email: email, password: password);
    }

    await _authService!.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<void> register({
    required String email,
    required String password,
  }) async {
    final register = _register;

    if (register != null) {
      return register(email: email, password: password);
    }

    await _authService!.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signOut() {
    final signOut = _signOut;

    if (signOut != null) {
      return signOut();
    }

    return _authService!.signOut();
  }
}
