import 'package:flutter/material.dart';

import '../data/store.dart';
import '../date_fmt.dart';
import '../l10n.dart';
import '../models.dart';
import '../widgets/common.dart';

class ListsScreen extends StatefulWidget {
  const ListsScreen({super.key, required this.store, required this.onAddTask});

  final TaskStore store;
  final Future<void> Function([Task? task]) onAddTask;

  @override
  State<ListsScreen> createState() => _ListsScreenState();
}

class _ListsScreenState extends State<ListsScreen> {
  final Set<String> _expanded = <String>{'l1'};

  Future<void> _newList() async {
    final s = S(widget.store.lang);
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.addList),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(hintText: s.listNameHint),
          textInputAction: TextInputAction.done,
          onSubmitted: (value) => Navigator.of(context).pop(value),
        ),
        actions: <Widget>[
          TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(s.cancel)),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: Text(s.addList),
          ),
        ],
      ),
    );
    final trimmed = name?.trim() ?? '';
    if (trimmed.isNotEmpty) {
      await widget.store.addList(trimmed);
    }
    controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S(widget.store.lang);
    final dates = Dates(widget.store.lang);
    final scheme = Theme.of(context).colorScheme;
    final store = widget.store;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
        children: <Widget>[
          Text(s.lists, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 2),
          Text(
            s.listsHint,
            style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 18),
          for (final list in store.lists) ...<Widget>[
            SectionCard(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              child: Column(
                children: <Widget>[
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => setState(() {
                      if (!_expanded.remove(list.id)) _expanded.add(list.id);
                    }),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: list.colorValue.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(Icons.folder_rounded, size: 20, color: list.colorValue),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                list.name,
                                style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                s.tasksCount(store.openInList(list.id)),
                                style: TextStyle(fontSize: 11.5, color: scheme.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: <Widget>[
                            Text(
                              '${store.doneInList(list.id)}/${store.totalInList(list.id)}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: list.colorValue,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Icon(
                              _expanded.contains(list.id)
                                  ? Icons.keyboard_arrow_up_rounded
                                  : Icons.keyboard_arrow_down_rounded,
                              size: 20,
                              color: scheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (_expanded.contains(list.id)) ...<Widget>[
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: store.totalInList(list.id) == 0
                            ? 0
                            : store.doneInList(list.id) / store.totalInList(list.id),
                        minHeight: 5,
                        backgroundColor: scheme.surfaceContainerHighest,
                        color: list.colorValue,
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (final task in store.tasks.where((t) => t.listId == list.id).take(4))
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(
                          children: <Widget>[
                            RoundCheck(done: task.done, onTap: () => store.toggle(task)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                task.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: task.done ? scheme.onSurfaceVariant : scheme.onSurface,
                                  decoration: task.done ? TextDecoration.lineThrough : null,
                                ),
                              ),
                            ),
                            if (task.dueDate != null)
                              Text(
                                dates.dayMonth(task.dueDate!),
                                style: TextStyle(fontSize: 10.5, color: scheme.onSurfaceVariant),
                              ),
                          ],
                        ),
                      ),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton.icon(
                        onPressed: () => widget.onAddTask(),
                        icon: const Icon(Icons.add_rounded, size: 16),
                        label: Text(s.addTask, style: const TextStyle(fontSize: 12)),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: _newList,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: scheme.outline, style: BorderStyle.solid),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Icon(Icons.add_rounded, size: 18, color: scheme.primary),
                  const SizedBox(width: 8),
                  Text(
                    s.addList,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: scheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
