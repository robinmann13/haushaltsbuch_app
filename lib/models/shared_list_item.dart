import 'package:cloud_firestore/cloud_firestore.dart';

enum SharedListType {
  shopping,
  todo;

  String get value => name;

  static SharedListType fromValue(String value) {
    return SharedListType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => SharedListType.todo,
    );
  }
}

class SharedListItem {
  const SharedListItem({
    required this.id,
    required this.householdId,
    required this.type,
    required this.group,
    required this.title,
    required this.isDone,
    required this.sortOrder,
    this.quantity,
    this.topic,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String householdId;
  final SharedListType type;
  final String group;
  final String title;
  final bool isDone;
  final int sortOrder;
  final String? quantity;
  final String? topic;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory SharedListItem.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data() ?? <String, dynamic>{};

    return SharedListItem(
      id: snapshot.id,
      householdId: data['householdId'] as String? ?? '',
      type: SharedListType.fromValue(data['type'] as String? ?? 'todo'),
      group: data['group'] as String? ?? '',
      title: data['title'] as String? ?? '',
      isDone: data['isDone'] as bool? ?? false,
      sortOrder: data['sortOrder'] as int? ?? 0,
      quantity: data['quantity'] as String?,
      topic: data['topic'] as String?,
      createdAt: _readDateTime(data['createdAt']),
      updatedAt: _readDateTime(data['updatedAt']),
    );
  }
}

DateTime? _readDateTime(Object? value) {
  if (value is Timestamp) {
    return value.toDate();
  }

  if (value is DateTime) {
    return value;
  }

  if (value is String) {
    return DateTime.tryParse(value);
  }

  return null;
}
