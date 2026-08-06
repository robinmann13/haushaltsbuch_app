import 'package:flutter/material.dart';

import '../../repositories/auth_repository.dart';
import '../../repositories/household_repository.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.authRepository,
    required this.householdMembership,
    required this.userId,
    this.userEmail,
    this.userDisplayName,
  });

  final AuthRepository authRepository;
  final HouseholdMembership householdMembership;
  final String userId;
  final String? userEmail;
  final String? userDisplayName;

  @override
  Widget build(BuildContext context) {
    final household = householdMembership.household;
    final membership = householdMembership.membership;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        Text('Konto', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        ListTile(
          leading: const Icon(Icons.person),
          title: Text(userDisplayName ?? userEmail ?? userId),
          subtitle: Text(userEmail ?? 'Keine E-Mail hinterlegt'),
        ),
        const Divider(),
        Text('Haushalt', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        ListTile(
          leading: const Icon(Icons.home),
          title: Text(household.name),
          subtitle: Text('Rolle: ${membership.role}'),
        ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.logout),
          title: const Text('Abmelden'),
          onTap: authRepository.signOut,
        ),
      ],
    );
  }
}
