import 'package:flutter/material.dart';

import '../data/store.dart';
import '../date_fmt.dart';
import '../l10n.dart';
import '../models.dart';

class TaskEditScreen extends StatefulWidget {
  const TaskEditScreen({super.key, required this.store, this.task});

  final TaskStore store;
  final Task? task;

  @override
  State<TaskEditScreen> createState() => _TaskEditScreenState();
}

class _TaskEditScreenState extends State<TaskEditScreen> {
  late final TextEditingController _title;
  late final TextEditingController _note;
  late Priority _priority;
  late String _listId;
  DateTime? _due;

  bool get _isEditing => widget.task != null;

  @override
  void initState() {
    super.initState();
    final task = widget.task;
    _title = TextEditingController(text: task?.title ?? '');
    _note = TextEditingController(text: task?.note ?? '');
    _priority = task?.priority ?? Priority.medium;
    _listId = task?.listId ?? (widget.store.lists.isEmpty ? '' : widget.store.lists.first.id);
    final now = DateTime.now();
    _due = task?.dueDate ?? DateTime(now.year, now.month, now.day, 20);
  }

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final s = S(widget.store.lang);
    final title = _title.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.titleRequired)));
      return;
    }
    final task = widget.task ??
        Task(
          id: widget.store.newId('t'),
          title: title,
          listId: _listId,
          dueDate: _due,
        );
    task.title = title;
    task.note = _note.text.trim();
    task.priority = _priority;
    task.listId = _listId;
    task.dueDate = _due;
    if (_isEditing) {
      await widget.store.updateTask(task);
    } else {
      await widget.store.addTask(task);
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _pickCustomDate() async {
    final s = S(widget.store.lang);
    final dates = Dates(widget.store.lang);
    final now = DateTime.now();
    final days = List<DateTime>.generate(21, (i) {
      final base = DateTime(now.year, now.month, now.day).add(Duration(days: i));
      return base;
    });
    final picked = await showModalBottomSheet<DateTime>(
      context: context,
      showDragHandle: true,
      builder: (context) => SizedBox(
        height: 380,
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Row(
                children: <Widget>[
                  Text(s.dueDate, style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: days.length,
                itemBuilder: (context, index) {
                  final day = days[index];
                  return ListTile(
                    title: Text(dates.long(day)),
                    trailing: Text(
                      dates.dayMonth(day),
                      style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                    ),
                    onTap: () => Navigator.of(context).pop(day.add(const Duration(hours: 20))),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
    if (picked != null) setState(() => _due = picked);
  }

  Future<void> _delete() async {
    final s = S(widget.store.lang);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.deleteTaskTitle),
        content: Text(s.deleteTaskBody),
        actions: <Widget>[
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(s.cancel)),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: Text(s.delete)),
        ],
      ),
    );
    if (confirmed == true && widget.task != null) {
      await widget.store.removeTask(widget.task!);
      if (mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S(widget.store.lang);
    final dates = Dates(widget.store.lang);
    final scheme = Theme.of(context).colorScheme;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    String otherDateLabel() {
      if (_due == null) return s.customDate;
      if (sameDay(_due!, today)) return s.customDate;
      if (sameDay(_due!, today.add(const Duration(days: 1)))) return s.customDate;
      return dates.dayMonth(_due!);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? s.editTask : s.addTask),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: <Widget>[
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: _delete,
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: <Widget>[
          _Label(s.title),
          TextField(
            controller: _title,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(hintText: s.titleHint),
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 18),
          _Label(s.note),
          TextField(
            controller: _note,
            maxLines: 3,
            decoration: InputDecoration(hintText: s.noteHint),
            style: const TextStyle(fontSize: 13.5, height: 1.5),
          ),
          const SizedBox(height: 18),
          _Label(s.priority),
          Wrap(
            spacing: 8,
            children: <Widget>[
              for (final p in Priority.values)
                ChoiceChip(
                  label: Text(
                    p == Priority.low ? s.low : (p == Priority.medium ? s.medium : s.high),
                  ),
                  selected: _priority == p,
                  onSelected: (_) => setState(() => _priority = p),
                ),
            ],
          ),
          const SizedBox(height: 18),
          _Label(s.dueDate),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              ChoiceChip(
                label: Text(s.todayLabel),
                selected: _due != null && sameDay(_due!, today),
                onSelected: (_) => setState(() => _due = today.add(const Duration(hours: 20))),
              ),
              ChoiceChip(
                label: Text(s.tomorrow),
                selected: _due != null && sameDay(_due!, today.add(const Duration(days: 1))),
                onSelected: (_) => setState(
                  () => _due = today.add(const Duration(days: 1, hours: 20)),
                ),
              ),
              ChoiceChip(
                label: Text(s.noDate),
                selected: _due == null,
                onSelected: (_) => setState(() => _due = null),
              ),
              ActionChip(
                avatar: Icon(Icons.event_outlined, size: 16, color: scheme.primary),
                label: Text(otherDateLabel()),
                onPressed: _pickCustomDate,
              ),
            ],
          ),
          const SizedBox(height: 18),
          _Label(s.list),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final list in widget.store.lists)
                ChoiceChip(
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(color: list.colorValue, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 6),
                      Text(list.name),
                    ],
                  ),
                  selected: _listId == list.id,
                  onSelected: (_) => setState(() => _listId = list.id),
                ),
            ],
          ),
          const SizedBox(height: 30),
          FilledButton(
            onPressed: _save,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: Text(s.save, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, right: 2),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w800,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
