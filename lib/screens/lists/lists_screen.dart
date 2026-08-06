import 'package:flutter/material.dart';

enum ListsMode { shopping, todos }

class ListsScreen extends StatefulWidget {
  const ListsScreen({super.key, required this.people});

  final List<String> people;

  @override
  State<ListsScreen> createState() => _ListsScreenState();
}

class _ListsScreenState extends State<ListsScreen> {
  ListsMode _mode = ListsMode.shopping;
  final _todoTopicController = TextEditingController();
  final _todoTitleController = TextEditingController();
  final List<TodoItemDraft> _todoItems = [
    TodoItemDraft(
      listName: 'Gemeinsam',
      topic: 'Haushalt',
      title: 'Kueche aufraeumen',
    ),
  ];
  String _selectedTodoList = 'Gemeinsam';

  @override
  void dispose() {
    _todoTopicController.dispose();
    _todoTitleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
          const _ShoppingListsOverview()
        else
          _TodoListsOverview(
            people: widget.people,
            selectedList: _selectedTodoList,
            topicController: _todoTopicController,
            titleController: _todoTitleController,
            items: _todoItems,
            onListSelected: _selectTodoList,
            onAddTodo: _addTodo,
            onToggleTodo: _toggleTodo,
          ),
      ],
    );
  }

  void _selectTodoList(String listName) {
    setState(() {
      _selectedTodoList = listName;
    });
  }

  void _addTodo() {
    final title = _todoTitleController.text.trim();

    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bitte eine Aufgabe eingeben.')),
      );
      return;
    }

    setState(() {
      _todoItems.add(
        TodoItemDraft(
          listName: _selectedTodoList,
          topic: _todoTopicController.text.trim().isEmpty
              ? 'Allgemein'
              : _todoTopicController.text.trim(),
          title: title,
        ),
      );
      _todoTitleController.clear();
    });
  }

  void _toggleTodo(TodoItemDraft item, bool value) {
    setState(() {
      item.isDone = value;
    });
  }
}

class TodoItemDraft {
  TodoItemDraft({
    required this.listName,
    required this.topic,
    required this.title,
    this.isDone = false,
  });

  final String listName;
  final String topic;
  final String title;
  bool isDone;
}

class _ShoppingListsOverview extends StatelessWidget {
  const _ShoppingListsOverview();

  static const categories = [
    ('Supermarkt', Icons.local_grocery_store_outlined),
    ('Online Shopping', Icons.local_shipping_outlined),
    ('Drogerie', Icons.spa_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Einkaufslisten', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        for (final (title, icon) in categories)
          _ListSectionTile(
            icon: icon,
            title: title,
            subtitle: 'Noch keine Eintraege.',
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
  });

  final List<String> people;
  final String selectedList;
  final TextEditingController topicController;
  final TextEditingController titleController;
  final List<TodoItemDraft> items;
  final ValueChanged<String> onListSelected;
  final VoidCallback onAddTodo;
  final void Function(TodoItemDraft item, bool value) onToggleTodo;

  @override
  Widget build(BuildContext context) {
    final todoLists = ['Gemeinsam', ...people];
    final visibleItems = items
        .where((item) => item.listName == selectedList)
        .toList(growable: false);
    final topics = <String, List<TodoItemDraft>>{};

    for (final item in visibleItems) {
      topics.putIfAbsent(item.topic, () => []).add(item);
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
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: item.isDone,
                onChanged: (value) => onToggleTodo(item, value ?? false),
                title: Text(
                  item.title,
                  style: item.isDone
                      ? const TextStyle(decoration: TextDecoration.lineThrough)
                      : null,
                ),
              ),
            const SizedBox(height: 8),
          ],
      ],
    );
  }
}

class _ListSectionTile extends StatelessWidget {
  const _ListSectionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Liste ist noch nicht verbunden.')),
        );
      },
    );
  }
}
