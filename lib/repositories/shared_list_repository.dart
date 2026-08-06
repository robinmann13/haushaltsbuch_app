import '../models/shared_list_item.dart';
import '../services/remote/shared_list_remote_service.dart';

typedef WatchSharedListItemsAction =
    Stream<List<SharedListItem>> Function(String householdId);

typedef CreateSharedListItemAction =
    Future<String> Function({
      required String householdId,
      required SharedListType type,
      required String group,
      required String title,
      String? topic,
    });

typedef UpdateSharedListItemDoneAction =
    Future<void> Function({
      required String householdId,
      required String itemId,
      required bool isDone,
    });

typedef DeleteSharedListItemAction =
    Future<void> Function({
      required String householdId,
      required String itemId,
    });

class SharedListRepository {
  SharedListRepository({SharedListRemoteService? sharedListRemoteService})
    : _sharedListRemoteService =
          sharedListRemoteService ?? SharedListRemoteService(),
      _watchItemsForHousehold = null,
      _createItem = null,
      _updateDone = null,
      _deleteItem = null;

  SharedListRepository.test({
    WatchSharedListItemsAction? watchItemsForHousehold,
    CreateSharedListItemAction? createItem,
    UpdateSharedListItemDoneAction? updateDone,
    DeleteSharedListItemAction? deleteItem,
  }) : _sharedListRemoteService = null,
       _watchItemsForHousehold =
           watchItemsForHousehold ?? ((_) => Stream.value(const [])),
       _createItem = createItem ?? _defaultCreateItem,
       _updateDone = updateDone ?? _defaultUpdateDone,
       _deleteItem = deleteItem ?? _defaultDeleteItem;

  final SharedListRemoteService? _sharedListRemoteService;
  final WatchSharedListItemsAction? _watchItemsForHousehold;
  final CreateSharedListItemAction? _createItem;
  final UpdateSharedListItemDoneAction? _updateDone;
  final DeleteSharedListItemAction? _deleteItem;

  Stream<List<SharedListItem>> watchItemsForHousehold(String householdId) {
    final watchItemsForHousehold = _watchItemsForHousehold;

    if (watchItemsForHousehold != null) {
      return watchItemsForHousehold(householdId);
    }

    return _sharedListRemoteService!.watchItemsForHousehold(householdId);
  }

  Future<String> createItem({
    required String householdId,
    required SharedListType type,
    required String group,
    required String title,
    String? topic,
  }) {
    final createItem = _createItem;

    if (createItem != null) {
      return createItem(
        householdId: householdId,
        type: type,
        group: group,
        title: title,
        topic: topic,
      );
    }

    return _sharedListRemoteService!.createItem(
      householdId: householdId,
      type: type,
      group: group,
      title: title,
      topic: topic,
    );
  }

  Future<void> updateDone({
    required String householdId,
    required String itemId,
    required bool isDone,
  }) {
    final updateDone = _updateDone;

    if (updateDone != null) {
      return updateDone(
        householdId: householdId,
        itemId: itemId,
        isDone: isDone,
      );
    }

    return _sharedListRemoteService!.updateDone(
      householdId: householdId,
      itemId: itemId,
      isDone: isDone,
    );
  }

  Future<void> deleteItem({
    required String householdId,
    required String itemId,
  }) {
    final deleteItem = _deleteItem;

    if (deleteItem != null) {
      return deleteItem(householdId: householdId, itemId: itemId);
    }

    return _sharedListRemoteService!.deleteItem(
      householdId: householdId,
      itemId: itemId,
    );
  }
}

Future<String> _defaultCreateItem({
  required String householdId,
  required SharedListType type,
  required String group,
  required String title,
  String? topic,
}) async {
  return 'test-list-item';
}

Future<void> _defaultUpdateDone({
  required String householdId,
  required String itemId,
  required bool isDone,
}) async {}

Future<void> _defaultDeleteItem({
  required String householdId,
  required String itemId,
}) async {}
