import 'package:flutter/material.dart';

import '../../models/auth_user.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/entry_repository.dart';
import '../../repositories/household_repository.dart';
import '../../repositories/shared_list_repository.dart';
import '../home/home_screen.dart';
import 'login_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({
    super.key,
    AuthRepository? authRepository,
    EntryRepository? entryRepository,
    HouseholdRepository? householdRepository,
    SharedListRepository? sharedListRepository,
  }) : _authRepository = authRepository,
       _entryRepository = entryRepository,
       _householdRepository = householdRepository,
       _sharedListRepository = sharedListRepository;

  final AuthRepository? _authRepository;
  final EntryRepository? _entryRepository;
  final HouseholdRepository? _householdRepository;
  final SharedListRepository? _sharedListRepository;

  @override
  Widget build(BuildContext context) {
    final authRepository = _authRepository ?? AuthRepository();
    final householdRepository = _householdRepository ?? HouseholdRepository();

    return StreamBuilder<AuthUser?>(
      stream: authRepository.authUserChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final user = snapshot.data;

        if (user == null) {
          return LoginScreen(authRepository: authRepository);
        }

        return _HouseholdLoader(
          authRepository: authRepository,
          entryRepository: _entryRepository,
          sharedListRepository: _sharedListRepository,
          householdRepository: householdRepository,
          user: user,
        );
      },
    );
  }
}

class _HouseholdLoader extends StatefulWidget {
  const _HouseholdLoader({
    required this.authRepository,
    this.entryRepository,
    this.sharedListRepository,
    required this.householdRepository,
    required this.user,
  });

  final AuthRepository authRepository;
  final EntryRepository? entryRepository;
  final SharedListRepository? sharedListRepository;
  final HouseholdRepository householdRepository;
  final AuthUser user;

  @override
  State<_HouseholdLoader> createState() => _HouseholdLoaderState();
}

class _HouseholdLoaderState extends State<_HouseholdLoader> {
  late Future<HouseholdMembership> _householdMembershipFuture;

  @override
  void initState() {
    super.initState();
    _loadHouseholdMembership();
  }

  @override
  void didUpdateWidget(_HouseholdLoader oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.user.id != widget.user.id) {
      _loadHouseholdMembership();
    }
  }

  void _loadHouseholdMembership() {
    _householdMembershipFuture = widget.householdRepository
        .getOrCreatePrivateHouseholdForUser(userId: widget.user.id);
  }

  void _retry() {
    setState(_loadHouseholdMembership);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<HouseholdMembership>(
      future: _householdMembershipFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text('Haushaltsbuch')),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Haushalt konnte nicht geladen werden.'),
                    const SizedBox(height: 12),
                    Text(
                      snapshot.error.toString(),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _retry,
                      child: const Text('Erneut versuchen'),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: widget.authRepository.signOut,
                      child: const Text('Abmelden'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final householdMembership = snapshot.data;

        if (householdMembership == null) {
          return const Scaffold(
            body: Center(child: Text('Keine Haushaltsdaten gefunden.')),
          );
        }

        return HomeScreen(
          authRepository: widget.authRepository,
          entryRepository: widget.entryRepository,
          sharedListRepository: widget.sharedListRepository,
          householdMembership: householdMembership,
          userId: widget.user.id,
          userDisplayName: widget.user.displayName,
          userEmail: widget.user.email,
        );
      },
    );
  }
}
