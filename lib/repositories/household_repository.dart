import '../models/household.dart';
import '../models/user_membership.dart';
import '../services/remote/household_remote_service.dart';
import '../services/remote/membership_remote_service.dart';

typedef GetOrCreateHouseholdMembershipAction =
    Future<HouseholdMembership> Function({required String userId});

class HouseholdMembership {
  const HouseholdMembership({
    required this.household,
    required this.membership,
  });

  final Household household;
  final UserMembership membership;
}

class HouseholdRepository {
  HouseholdRepository({
    HouseholdRemoteService? householdRemoteService,
    MembershipRemoteService? membershipRemoteService,
  }) : _householdRemoteService =
           householdRemoteService ?? HouseholdRemoteService(),
       _membershipRemoteService =
           membershipRemoteService ?? MembershipRemoteService(),
       _getOrCreatePrivateHouseholdForUser = null;

  HouseholdRepository.test({
    required GetOrCreateHouseholdMembershipAction
    getOrCreatePrivateHouseholdForUser,
  }) : _householdRemoteService = null,
       _membershipRemoteService = null,
       _getOrCreatePrivateHouseholdForUser = getOrCreatePrivateHouseholdForUser;

  final HouseholdRemoteService? _householdRemoteService;
  final MembershipRemoteService? _membershipRemoteService;
  final GetOrCreateHouseholdMembershipAction?
  _getOrCreatePrivateHouseholdForUser;

  Future<HouseholdMembership> getOrCreatePrivateHouseholdForUser({
    required String userId,
  }) async {
    final getOrCreatePrivateHouseholdForUser =
        _getOrCreatePrivateHouseholdForUser;

    if (getOrCreatePrivateHouseholdForUser != null) {
      return getOrCreatePrivateHouseholdForUser(userId: userId);
    }

    final membershipRemoteService = _membershipRemoteService!;
    final householdRemoteService = _householdRemoteService!;

    var membership = await membershipRemoteService.getMembershipForUser(userId);

    if (membership == null) {
      final householdId = await householdRemoteService.createPrivateHousehold(
        createdBy: userId,
      );

      await membershipRemoteService.createMembershipForUser(
        userId: userId,
        householdId: householdId,
        role: 'owner',
      );

      membership = await membershipRemoteService.getMembershipForUser(userId);
    }

    if (membership == null) {
      throw StateError('Membership konnte nicht geladen werden.');
    }

    if (!membership.aktiv) {
      throw StateError('Membership ist nicht aktiv.');
    }

    if (membership.householdId.isEmpty) {
      throw StateError('Membership hat keine Household-ID.');
    }

    final household = await householdRemoteService.getHouseholdById(
      membership.householdId,
    );

    if (household == null) {
      throw StateError('Haushalt konnte nicht geladen werden.');
    }

    return HouseholdMembership(household: household, membership: membership);
  }
}
