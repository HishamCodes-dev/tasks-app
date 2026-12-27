import 'package:flutter/material.dart';

import '../data/store.dart';
import '../l10n.dart';
import '../models.dart';
import 'lists_screen.dart';
import 'stats_screen.dart';
import 'task_edit_screen.dart';
import 'today_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.store});

  final TaskStore store;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  Future<void> _openEditor([Task? task]) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => TaskEditScreen(store: widget.store, task: task),
        fullscreenDialog: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S(widget.store.lang);
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: <Widget>[
          TodayScreen(store: widget.store, onAdd: _openEditor, onEdit: _openEditor),
          ListsScreen(store: widget.store, onAddTask: _openEditor),
          StatsScreen(store: widget.store),
        ],
      ),
      floatingActionButton: _index == 2
          ? null
          : FloatingActionButton(
              onPressed: () => _openEditor(),
              tooltip: s.addTask,
              child: const Icon(Icons.add_rounded, size: 26),
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: <NavigationDestination>[
          NavigationDestination(
            icon: const Icon(Icons.today_outlined),
            selectedIcon: const Icon(Icons.today_rounded),
            label: s.today,
          ),
          NavigationDestination(
            icon: const Icon(Icons.folder_outlined),
            selectedIcon: const Icon(Icons.folder_rounded),
            label: s.lists,
          ),
          NavigationDestination(
            icon: const Icon(Icons.insights_outlined),
            selectedIcon: const Icon(Icons.insights_rounded),
            label: s.stats,
          ),
        ],
      ),
    );
  }
}
