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

class SharedListRepository {
  SharedListRepository({SharedListRemoteService? sharedListRemoteService})
    : _sharedListRemoteService =
          sharedListRemoteService ?? SharedListRemoteService(),
      _watchItemsForHousehold = null,
      _createItem = null,
      _updateDone = null;

  SharedListRepository.test({
    WatchSharedListItemsAction? watchItemsForHousehold,
    CreateSharedListItemAction? createItem,
    UpdateSharedListItemDoneAction? updateDone,
  }) : _sharedListRemoteService = null,
       _watchItemsForHousehold =
           watchItemsForHousehold ?? ((_) => Stream.value(const [])),
       _createItem = createItem ?? _defaultCreateItem,
       _updateDone = updateDone ?? _defaultUpdateDone;

  final SharedListRemoteService? _sharedListRemoteService;
  final WatchSharedListItemsAction? _watchItemsForHousehold;
  final CreateSharedListItemAction? _createItem;
  final UpdateSharedListItemDoneAction? _updateDone;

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
