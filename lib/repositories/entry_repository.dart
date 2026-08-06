import '../models/entry.dart';
import '../services/remote/entry_remote_service.dart';

typedef WatchTransactionsAction =
    Stream<List<HouseholdTransaction>> Function(String householdId);

typedef GetTransactionsAction =
    Future<List<HouseholdTransaction>> Function(String householdId);

typedef CreateTransactionAction =
    Future<String> Function({
      required String householdId,
      required String userId,
      required TransactionType type,
      required int amountCent,
      required String category,
      required String person,
      required DateTime date,
      String? note,
    });

typedef UpdateEntryAction =
    Future<void> Function({
      required String householdId,
      required String entryId,
      required TransactionType type,
      required int amountCent,
      required String category,
      required String person,
      required DateTime date,
      String? note,
    });

typedef DeleteEntryAction =
    Future<void> Function({
      required String householdId,
      required String entryId,
    });

class EntryRepository {
  EntryRepository({EntryRemoteService? entryRemoteService})
    : _entryRemoteService = entryRemoteService ?? EntryRemoteService(),
      _watchTransactionsForHousehold = null,
      _getTransactionsForHousehold = null,
      _createTransaction = null,
      _updateEntry = null,
      _deleteEntry = null;

  EntryRepository.test({
    WatchTransactionsAction? watchTransactionsForHousehold,
    GetTransactionsAction? getTransactionsForHousehold,
    CreateTransactionAction? createTransaction,
    UpdateEntryAction? updateEntry,
    DeleteEntryAction? deleteEntry,
  }) : _entryRemoteService = null,
       _watchTransactionsForHousehold =
           watchTransactionsForHousehold ?? ((_) => const Stream.empty()),
       _getTransactionsForHousehold =
           getTransactionsForHousehold ??
           ((_) async => const <HouseholdTransaction>[]),
       _createTransaction = createTransaction ?? _defaultCreateTransaction,
       _updateEntry = updateEntry ?? _defaultUpdateEntry,
       _deleteEntry = deleteEntry ?? _defaultDeleteEntry;

  final EntryRemoteService? _entryRemoteService;
  final WatchTransactionsAction? _watchTransactionsForHousehold;
  final GetTransactionsAction? _getTransactionsForHousehold;
  final CreateTransactionAction? _createTransaction;
  final UpdateEntryAction? _updateEntry;
  final DeleteEntryAction? _deleteEntry;

  Stream<List<HouseholdTransaction>> watchTransactionsForHousehold(
    String householdId,
  ) {
    final watchTransactionsForHousehold = _watchTransactionsForHousehold;

    if (watchTransactionsForHousehold != null) {
      return watchTransactionsForHousehold(householdId);
    }

    return _entryRemoteService!.watchTransactionsForHousehold(householdId);
  }

  Future<List<HouseholdTransaction>> getTransactionsForHousehold(
    String householdId,
  ) {
    final getTransactionsForHousehold = _getTransactionsForHousehold;

    if (getTransactionsForHousehold != null) {
      return getTransactionsForHousehold(householdId);
    }

    return _entryRemoteService!.getTransactionsForHousehold(householdId);
  }

  Future<String> createTransaction({
    required String householdId,
    required String userId,
    required TransactionType type,
    required int amountCent,
    required String category,
    required String person,
    required DateTime date,
    String? note,
  }) {
    final createTransaction = _createTransaction;

    if (createTransaction != null) {
      return createTransaction(
        householdId: householdId,
        userId: userId,
        type: type,
        amountCent: amountCent,
        category: category,
        person: person,
        date: date,
        note: note,
      );
    }

    return _entryRemoteService!.createTransaction(
      householdId: householdId,
      userId: userId,
      type: type,
      amountCent: amountCent,
      category: category,
      person: person,
      date: date,
      note: note,
    );
  }

  Future<void> updateEntry({
    required String householdId,
    required String entryId,
    required TransactionType type,
    required int amountCent,
    required String category,
    required String person,
    required DateTime date,
    String? note,
  }) {
    final updateEntry = _updateEntry;

    if (updateEntry != null) {
      return updateEntry(
        householdId: householdId,
        entryId: entryId,
        type: type,
        amountCent: amountCent,
        category: category,
        person: person,
        date: date,
        note: note,
      );
    }

    return _entryRemoteService!.updateEntry(
      householdId: householdId,
      entryId: entryId,
      type: type,
      amountCent: amountCent,
      category: category,
      person: person,
      date: date,
      note: note,
    );
  }

  Future<void> deleteEntry({
    required String householdId,
    required String entryId,
  }) {
    final deleteEntry = _deleteEntry;

    if (deleteEntry != null) {
      return deleteEntry(householdId: householdId, entryId: entryId);
    }

    return _entryRemoteService!.deleteEntry(
      householdId: householdId,
      entryId: entryId,
    );
  }
}

Future<String> _defaultCreateTransaction({
  required String householdId,
  required String userId,
  required TransactionType type,
  required int amountCent,
  required String category,
  required String person,
  required DateTime date,
  String? note,
}) async {
  return 'test-entry';
}

Future<void> _defaultUpdateEntry({
  required String householdId,
  required String entryId,
  required TransactionType type,
  required int amountCent,
  required String category,
  required String person,
  required DateTime date,
  String? note,
}) async {}

Future<void> _defaultDeleteEntry({
  required String householdId,
  required String entryId,
}) async {}
