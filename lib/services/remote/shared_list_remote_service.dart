import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/shared_list_item.dart';

class SharedListRemoteService {
  SharedListRemoteService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _items(String householdId) {
    return _firestore
        .collection('households')
        .doc(householdId)
        .collection('shared_list_items');
  }

  Stream<List<SharedListItem>> watchItemsForHousehold(String householdId) {
    return _items(householdId).snapshots().map((snapshot) {
      final items = snapshot.docs.map(SharedListItem.fromFirestore).toList();
      items.sort(_compareItems);
      return items;
    });
  }

  Future<String> createItem({
    required String householdId,
    required SharedListType type,
    required String group,
    required String title,
    required int sortOrder,
    String? quantity,
    String? topic,
  }) async {
    final document = _items(householdId).doc();
    final cleanTopic = topic?.trim();
    final cleanQuantity = quantity?.trim();

    await document.set({
      'householdId': householdId,
      'type': type.value,
      'group': group.trim(),
      'title': title.trim(),
      'isDone': false,
      'sortOrder': sortOrder,
      if (cleanQuantity != null && cleanQuantity.isNotEmpty)
        'quantity': cleanQuantity,
      if (cleanTopic != null && cleanTopic.isNotEmpty) 'topic': cleanTopic,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    return document.id;
  }

  Future<void> updateDone({
    required String householdId,
    required String itemId,
    required bool isDone,
  }) {
    return _items(householdId).doc(itemId).update({
      'isDone': isDone,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteItem({
    required String householdId,
    required String itemId,
  }) {
    return _items(householdId).doc(itemId).delete();
  }

  Future<void> updateOrder({
    required String householdId,
    required List<String> itemIds,
  }) {
    final batch = _firestore.batch();

    for (var index = 0; index < itemIds.length; index++) {
      batch.update(_items(householdId).doc(itemIds[index]), {
        'sortOrder': index * 1000,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }

    return batch.commit();
  }
}

int _compareItems(SharedListItem a, SharedListItem b) {
  final typeCompare = a.type.value.compareTo(b.type.value);
  if (typeCompare != 0) return typeCompare;

  final groupCompare = a.group.compareTo(b.group);
  if (groupCompare != 0) return groupCompare;

  final topicCompare = (a.topic ?? '').compareTo(b.topic ?? '');
  if (topicCompare != 0) return topicCompare;

  final sortCompare = a.sortOrder.compareTo(b.sortOrder);
  if (sortCompare != 0) return sortCompare;

  final aCreatedAt = a.createdAt;
  final bCreatedAt = b.createdAt;

  if (aCreatedAt != null && bCreatedAt != null) {
    return aCreatedAt.compareTo(bCreatedAt);
  }

  return a.title.compareTo(b.title);
}
