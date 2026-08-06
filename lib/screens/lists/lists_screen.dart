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
          _TodoListsOverview(people: widget.people),
      ],
    );
  }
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
  const _TodoListsOverview({required this.people});

  final List<String> people;

  @override
  Widget build(BuildContext context) {
    final todoLists = ['Gemeinsam', ...people];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('To-do-Listen', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        for (final title in todoLists)
          _ListSectionTile(
            icon: title == 'Gemeinsam'
                ? Icons.groups_outlined
                : Icons.person_outline,
            title: title,
            subtitle: 'Noch keine Aufgaben.',
          ),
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
