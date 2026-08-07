import 'package:flutter/material.dart';

import '../../models/shared_list_item.dart';
import '../../repositories/shared_list_repository.dart';

enum ListsMode { shopping, todos }

class ListsScreen extends StatefulWidget {
  const ListsScreen({
    super.key,
    required this.householdId,
    required this.sharedListRepository,
    required this.people,
  });

  final String householdId;
  final SharedListRepository sharedListRepository;
  final List<String> people;

  @override
  State<ListsScreen> createState() => _ListsScreenState();
}

class _ListsScreenState extends State<ListsScreen> {
  ListsMode _mode = ListsMode.shopping;
  final _shoppingTitleController = TextEditingController();
  final _shoppingQuantityController = TextEditingController();
  final _todoTopicController = TextEditingController();
  final _todoTitleController = TextEditingController();
  String _selectedShoppingCategory = 'Supermarkt';
  String _selectedTodoList = 'Gemeinsam';
  bool _showDoneItems = true;

  @override
  void dispose() {
    _shoppingTitleController.dispose();
    _shoppingQuantityController.dispose();
    _todoTopicController.dispose();
    _todoTitleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<SharedListItem>>(
      stream: widget.sharedListRepository.watchItemsForHousehold(
        widget.householdId,
      ),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text(snapshot.error.toString()));
        }

        final items = snapshot.data ?? const <SharedListItem>[];

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            SegmentedButton<ListsMode>(
              segments: const [
                ButtonSegment(
                  value: ListsMode.shopping,
                  icon: Icon(Icons.shopping_cart_outlined),
                  label: Text('Einkauf'),
                ),
                ButtonSegment(
                  value: ListsMode.todos,
                  icon: Icon(Icons.checklist),
                  label: Text('To-do'),
                ),
              ],
              selected: {_mode},
              onSelectionChanged: (selection) {
                setState(() {
                  _mode = selection.first;
                });
              },
            ),
            const SizedBox(height: 16),
            if (_mode == ListsMode.shopping)
              _ShoppingListsOverview(
                selectedCategory: _selectedShoppingCategory,
                titleController: _shoppingTitleController,
                quantityController: _shoppingQuantityController,
                items: items
                    .where((item) => item.type == SharedListType.shopping)
                    .toList(growable: false),
                onCategorySelected: _selectShoppingCategory,
                onAddItem: _addShoppingItem,
                onToggleItem: _toggleItem,
                onDeleteItem: _deleteItem,
                onReorderItems: _reorderItems,
                showDoneItems: _showDoneItems,
                onShowDoneChanged: _setShowDoneItems,
              )
            else
              _TodoListsOverview(
                people: widget.people,
                selectedList: _selectedTodoList,
                topicController: _todoTopicController,
                titleController: _todoTitleController,
                items: items
                    .where((item) => item.type == SharedListType.todo)
                    .toList(growable: false),
                onListSelected: _selectTodoList,
                onAddTodo: _addTodo,
                onToggleTodo: _toggleItem,
                onDeleteTodo: _deleteItem,
                onReorderTodos: _reorderItems,
                showDoneItems: _showDoneItems,
                onShowDoneChanged: _setShowDoneItems,
              ),
          ],
        );
      },
    );
  }

  void _selectShoppingCategory(String category) {
    setState(() {
      _selectedShoppingCategory = category;
    });
  }

  void _selectTodoList(String listName) {
    setState(() {
      _selectedTodoList = listName;
    });
  }

  void _setShowDoneItems(bool value) {
    setState(() {
      _showDoneItems = value;
    });
  }

  Future<void> _addShoppingItem() async {
    final title = _shoppingTitleController.text.trim();

    if (title.isEmpty) {
      _showMessage('Bitte einen Einkaufsartikel eingeben.');
      return;
    }

    try {
      await widget.sharedListRepository.createItem(
        householdId: widget.householdId,
        type: SharedListType.shopping,
        group: _selectedShoppingCategory,
        title: title,
        quantity: _shoppingQuantityController.text,
        sortOrder: _nextSortOrder(),
      );
      _shoppingTitleController.clear();
      _shoppingQuantityController.clear();
    } catch (e) {
      _showMessage(e.toString());
    }
  }

  Future<void> _addTodo() async {
    final title = _todoTitleController.text.trim();

    if (title.isEmpty) {
      _showMessage('Bitte eine Aufgabe eingeben.');
      return;
    }

    try {
      await widget.sharedListRepository.createItem(
        householdId: widget.householdId,
        type: SharedListType.todo,
        group: _selectedTodoList,
        topic: _todoTopicController.text.trim().isEmpty
            ? 'Allgemein'
            : _todoTopicController.text.trim(),
        title: title,
        sortOrder: _nextSortOrder(),
      );
      _todoTitleController.clear();
    } catch (e) {
      _showMessage(e.toString());
    }
  }

  Future<void> _toggleItem(SharedListItem item, bool value) async {
    try {
      await widget.sharedListRepository.updateDone(
        householdId: widget.householdId,
        itemId: item.id,
        isDone: value,
      );
    } catch (e) {
      _showMessage(e.toString());
    }
  }

  Future<void> _deleteItem(SharedListItem item) async {
    try {
      await widget.sharedListRepository.deleteItem(
        householdId: widget.householdId,
        itemId: item.id,
      );
    } catch (e) {
      _showMessage(e.toString());
    }
  }

  Future<void> _reorderItems(List<SharedListItem> orderedItems) async {
    try {
      await widget.sharedListRepository.updateOrder(
        householdId: widget.householdId,
        itemIds: orderedItems.map((item) => item.id).toList(growable: false),
      );
    } catch (e) {
      _showMessage(e.toString());
    }
  }

  int _nextSortOrder() => DateTime.now().millisecondsSinceEpoch;

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

class _ShoppingListsOverview extends StatelessWidget {
  const _ShoppingListsOverview({
    required this.selectedCategory,
    required this.titleController,
    required this.quantityController,
    required this.items,
    required this.onCategorySelected,
    required this.onAddItem,
    required this.onToggleItem,
    required this.onDeleteItem,
    required this.onReorderItems,
    required this.showDoneItems,
    required this.onShowDoneChanged,
  });

  static const categories = [
    ('Supermarkt', Icons.local_grocery_store_outlined),
    ('Online Shopping', Icons.local_shipping_outlined),
    ('Drogerie', Icons.spa_outlined),
  ];

  final String selectedCategory;
  final TextEditingController titleController;
  final TextEditingController quantityController;
  final List<SharedListItem> items;
  final ValueChanged<String> onCategorySelected;
  final VoidCallback onAddItem;
  final void Function(SharedListItem item, bool value) onToggleItem;
  final ValueChanged<SharedListItem> onDeleteItem;
  final ValueChanged<List<SharedListItem>> onReorderItems;
  final bool showDoneItems;
  final ValueChanged<bool> onShowDoneChanged;

  @override
  Widget build(BuildContext context) {
    final visibleItems = items
        .where(
          (item) =>
              item.group == selectedCategory && (showDoneItems || !item.isDone),
        )
        .toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Einkaufslisten', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (title, icon) in categories)
              ChoiceChip(
                avatar: Icon(icon),
                label: Text(title),
                selected: selectedCategory == title,
                onSelected: (selected) {
                  if (selected) {
                    onCategorySelected(title);
                  }
                },
              ),
          ],
        ),
        const SizedBox(height: 16),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Erledigte anzeigen'),
          value: showDoneItems,
          onChanged: onShowDoneChanged,
        ),
        const SizedBox(height: 8),
        TextField(
          controller: quantityController,
          decoration: const InputDecoration(
            labelText: 'Menge',
            hintText: '2 Liter',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: titleController,
          decoration: InputDecoration(
            labelText: 'Artikel',
            hintText: 'Milch',
            suffixIcon: IconButton(
              onPressed: onAddItem,
              icon: const Icon(Icons.add),
              tooltip: 'Artikel hinzufuegen',
            ),
          ),
          onSubmitted: (_) => onAddItem(),
        ),
        const SizedBox(height: 16),
        if (visibleItems.isEmpty)
          const Text('Noch keine Eintraege.')
        else
          _ReorderableSharedList(
            items: visibleItems,
            onToggle: onToggleItem,
            onDelete: onDeleteItem,
            onReorder: onReorderItems,
          ),
      ],
    );
  }
}

class _TodoListsOverview extends StatelessWidget {
  const _TodoListsOverview({
    required this.people,
    required this.selectedList,
    required this.topicController,
    required this.titleController,
    required this.items,
    required this.onListSelected,
    required this.onAddTodo,
    required this.onToggleTodo,
    required this.onDeleteTodo,
    required this.onReorderTodos,
    required this.showDoneItems,
    required this.onShowDoneChanged,
  });

  final List<String> people;
  final String selectedList;
  final TextEditingController topicController;
  final TextEditingController titleController;
  final List<SharedListItem> items;
  final ValueChanged<String> onListSelected;
  final VoidCallback onAddTodo;
  final void Function(SharedListItem item, bool value) onToggleTodo;
  final ValueChanged<SharedListItem> onDeleteTodo;
  final ValueChanged<List<SharedListItem>> onReorderTodos;
  final bool showDoneItems;
  final ValueChanged<bool> onShowDoneChanged;

  @override
  Widget build(BuildContext context) {
    final todoLists = ['Gemeinsam', ...people];
    final visibleItems = items
        .where(
          (item) =>
              item.group == selectedList && (showDoneItems || !item.isDone),
        )
        .toList(growable: false);
    final topics = <String, List<SharedListItem>>{};

    for (final item in visibleItems) {
      topics.putIfAbsent(item.topic ?? 'Allgemein', () => []).add(item);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('To-do-Listen', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final listName in todoLists)
              ChoiceChip(
                avatar: Icon(
                  listName == 'Gemeinsam'
                      ? Icons.groups_outlined
                      : Icons.person_outline,
                ),
                label: Text(listName),
                selected: selectedList == listName,
                onSelected: (selected) {
                  if (selected) {
                    onListSelected(listName);
                  }
                },
              ),
          ],
        ),
        const SizedBox(height: 16),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Erledigte anzeigen'),
          value: showDoneItems,
          onChanged: onShowDoneChanged,
        ),
        const SizedBox(height: 8),
        TextField(
          controller: topicController,
          decoration: const InputDecoration(
            labelText: 'Oberthema',
            hintText: 'Haushalt',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: titleController,
          decoration: InputDecoration(
            labelText: 'Aufgabe',
            hintText: 'Kueche aufraeumen',
            suffixIcon: IconButton(
              onPressed: onAddTodo,
              icon: const Icon(Icons.add),
              tooltip: 'Aufgabe hinzufuegen',
            ),
          ),
          onSubmitted: (_) => onAddTodo(),
        ),
        const SizedBox(height: 16),
        if (visibleItems.isEmpty)
          const Text('Noch keine Aufgaben.')
        else
          for (final topic in topics.entries) ...[
            Text(topic.key, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 4),
            _ReorderableSharedList(
              items: topic.value,
              onToggle: onToggleTodo,
              onDelete: onDeleteTodo,
              onReorder: onReorderTodos,
            ),
            const SizedBox(height: 8),
          ],
      ],
    );
  }
}

class _ReorderableSharedList extends StatelessWidget {
  const _ReorderableSharedList({
    required this.items,
    required this.onToggle,
    required this.onDelete,
    required this.onReorder,
  });

  final List<SharedListItem> items;
  final void Function(SharedListItem item, bool value) onToggle;
  final ValueChanged<SharedListItem> onDelete;
  final ValueChanged<List<SharedListItem>> onReorder;

  @override
  Widget build(BuildContext context) {
    return ReorderableListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      buildDefaultDragHandles: false,
      itemCount: items.length,
      onReorder: (oldIndex, newIndex) {
        final reorderedItems = [...items];
        final targetIndex = newIndex > oldIndex ? newIndex - 1 : newIndex;
        final movedItem = reorderedItems.removeAt(oldIndex);
        reorderedItems.insert(targetIndex, movedItem);
        onReorder(reorderedItems);
      },
      itemBuilder: (context, index) {
        final item = items[index];

        return _SharedListCheckboxTile(
          key: ValueKey(item.id),
          index: index,
          item: item,
          onToggle: onToggle,
          onDelete: onDelete,
        );
      },
    );
  }
}

class _SharedListCheckboxTile extends StatelessWidget {
  const _SharedListCheckboxTile({
    super.key,
    required this.index,
    required this.item,
    required this.onToggle,
    required this.onDelete,
  });

  final int index;
  final SharedListItem item;
  final void Function(SharedListItem item, bool value) onToggle;
  final ValueChanged<SharedListItem> onDelete;

  @override
  Widget build(BuildContext context) {
    return CheckboxListTile(
      contentPadding: EdgeInsets.zero,
      value: item.isDone,
      onChanged: (value) => onToggle(item, value ?? false),
      title: Text(
        item.title,
        style: item.isDone
            ? const TextStyle(decoration: TextDecoration.lineThrough)
            : null,
      ),
      subtitle: item.quantity == null || item.quantity!.trim().isEmpty
          ? null
          : Text(item.quantity!),
      controlAffinity: ListTileControlAffinity.leading,
      secondary: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ReorderableDragStartListener(
            index: index,
            child: const Icon(Icons.drag_handle),
          ),
          IconButton(
            onPressed: () => onDelete(item),
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Listenpunkt loeschen',
          ),
        ],
      ),
    );
  }
}
