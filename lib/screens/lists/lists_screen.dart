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
  final _todoTopicController = TextEditingController();
  final _todoTitleController = TextEditingController();
  String _selectedShoppingCategory = 'Supermarkt';
  String _selectedTodoList = 'Gemeinsam';

  @override
  void dispose() {
    _shoppingTitleController.dispose();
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
                items: items
                    .where((item) => item.type == SharedListType.shopping)
                    .toList(growable: false),
                onCategorySelected: _selectShoppingCategory,
                onAddItem: _addShoppingItem,
                onToggleItem: _toggleItem,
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
      );
      _shoppingTitleController.clear();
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
    required this.items,
    required this.onCategorySelected,
    required this.onAddItem,
    required this.onToggleItem,
  });

  static const categories = [
    ('Supermarkt', Icons.local_grocery_store_outlined),
    ('Online Shopping', Icons.local_shipping_outlined),
    ('Drogerie', Icons.spa_outlined),
  ];

  final String selectedCategory;
  final TextEditingController titleController;
  final List<SharedListItem> items;
  final ValueChanged<String> onCategorySelected;
  final VoidCallback onAddItem;
  final void Function(SharedListItem item, bool value) onToggleItem;

  @override
  Widget build(BuildContext context) {
    final visibleItems = items
        .where((item) => item.group == selectedCategory)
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
          for (final item in visibleItems)
            _SharedListCheckboxTile(item: item, onToggle: onToggleItem),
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
  });

  final List<String> people;
  final String selectedList;
  final TextEditingController topicController;
  final TextEditingController titleController;
  final List<SharedListItem> items;
  final ValueChanged<String> onListSelected;
  final VoidCallback onAddTodo;
  final void Function(SharedListItem item, bool value) onToggleTodo;

  @override
  Widget build(BuildContext context) {
    final todoLists = ['Gemeinsam', ...people];
    final visibleItems = items
        .where((item) => item.group == selectedList)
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
            for (final item in topic.value)
              _SharedListCheckboxTile(item: item, onToggle: onToggleTodo),
            const SizedBox(height: 8),
          ],
      ],
    );
  }
}

class _SharedListCheckboxTile extends StatelessWidget {
  const _SharedListCheckboxTile({required this.item, required this.onToggle});

  final SharedListItem item;
  final void Function(SharedListItem item, bool value) onToggle;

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
    );
  }
}
