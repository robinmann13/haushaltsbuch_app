import '../models/auth_user.dart';
import '../services/auth/auth_service.dart';

typedef AuthCredentialsAction =
    Future<void> Function({required String email, required String password});

class AuthRepository {
  AuthRepository({AuthService? authService})
    : _authService = authService ?? AuthService(),
      _authUserChanges = null,
      _currentAuthUser = null,
      _signIn = null,
      _register = null,
      _signOut = null;

  AuthRepository.test({
    Stream<AuthUser?> Function()? authUserChanges,
    AuthUser? Function()? currentAuthUser,
    AuthCredentialsAction? signIn,
    AuthCredentialsAction? register,
    Future<void> Function()? signOut,
  }) : _authService = null,
       _authUserChanges = authUserChanges ?? (() => const Stream.empty()),
       _currentAuthUser = currentAuthUser ?? (() => null),
       _signIn = signIn ?? (({required email, required password}) async {}),
       _register = register ?? (({required email, required password}) async {}),
       _signOut = signOut ?? (() async {});

  final AuthService? _authService;
  final Stream<AuthUser?> Function()? _authUserChanges;
  final AuthUser? Function()? _currentAuthUser;
  final AuthCredentialsAction? _signIn;
  final AuthCredentialsAction? _register;
  final Future<void> Function()? _signOut;

  Stream<AuthUser?> get authUserChanges {
    final authUserChanges = _authUserChanges;

    if (authUserChanges != null) {
      return authUserChanges();
    }

    return _authService!.authUserChanges;
  }

  AuthUser? get currentAuthUser {
    final currentAuthUser = _currentAuthUser;

    if (currentAuthUser != null) {
      return currentAuthUser();
    }

    return _authService!.currentAuthUser;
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
