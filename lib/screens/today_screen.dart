import 'package:flutter/material.dart';

import '../data/store.dart';
import '../date_fmt.dart';
import '../l10n.dart';
import '../models.dart';
import '../widgets/common.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({
    super.key,
    required this.store,
    required this.onAdd,
    required this.onEdit,
  });

  final TaskStore store;
  final Future<void> Function([Task? task]) onAdd;
  final Future<void> Function([Task? task]) onEdit;

  @override
  Widget build(BuildContext context) {
    final s = S(store.lang);
    final dates = Dates(store.lang);
    final scheme = Theme.of(context).colorScheme;
    final tasks = store.todayTasks;
    final now = DateTime.now();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(s.appName, style: Theme.of(context).textTheme.headlineSmall),
                    const SizedBox(height: 2),
                    Text(
                      dates.long(now),
                      style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              _HeaderButton(
                icon: store.themeMode == ThemeMode.dark
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
                onTap: store.toggleTheme,
              ),
              const SizedBox(width: 6),
              _HeaderButton(
                icon: Icons.translate_rounded,
                onTap: () => store.setLang(store.lang == Lang.ar ? Lang.en : Lang.ar),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SectionCard(
            child: Row(
              children: <Widget>[
                ProgressRing(
                  progress: store.todayProgress,
                  size: 96,
                  stroke: 9,
                  label: '${(store.todayProgress * 100).round()}%',
                  caption: s.todayLabel,
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(s.todayProgress, style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 6),
                      Text(
                        s.doneOf(store.todayDone, store.todayTotal),
                        style: TextStyle(
                          fontSize: 14,
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          store.todayTotal > 0 && store.todayDone == store.todayTotal
                              ? s.allDone
                              : s.nothingYet,
                          style: TextStyle(
                            fontSize: 11.5,
                            height: 1.3,
                            fontWeight: FontWeight.w700,
                            color: scheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: <Widget>[
              Text(s.todayLabel, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${tasks.length}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (tasks.isEmpty)
            _EmptyToday(s: s)
          else
            for (final task in tasks) ...<Widget>[
              _TaskTile(
                task: task,
                store: store,
                s: s,
                dates: dates,
                onTap: () => onEdit(task),
              ),
              const SizedBox(height: 8),
            ],
        ],
      ),
    );
  }
}

class _HeaderButton extends StatelessWidget {
  const _HeaderButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(icon, size: 20, color: scheme.onSurfaceVariant),
        ),
      ),
    );
  }
}

class _TaskTile extends StatelessWidget {
  const _TaskTile({
    required this.task,
    required this.store,
    required this.s,
    required this.dates,
    required this.onTap,
  });

  final Task task;
  final TaskStore store;
  final S s;
  final Dates dates;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final list = store.listById(task.listId);
    final overdue = store.isOverdue(task);
    final due = task.dueDate;
    final parts = <String>[
      if (list != null) list.name,
      if (overdue) s.overdue else if (due != null) dates.clock(due),
    ];
    final metaColor = overdue ? const Color(0xFFE05A5A) : scheme.onSurfaceVariant;
    return SectionCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: RoundCheck(done: task.done, onTap: () => store.toggle(task)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    task.title,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      height: 1.35,
                      color: task.done ? scheme.onSurfaceVariant : scheme.onSurface,
                      decoration: task.done ? TextDecoration.lineThrough : null,
                      decorationColor: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: <Widget>[
                      Icon(
                        overdue ? Icons.error_outline_rounded : Icons.schedule_rounded,
                        size: 13,
                        color: metaColor,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          parts.join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: metaColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: PriorityDot(priority: task.priority),
          ),
        ],
      ),
    );
  }
}

class _EmptyToday extends StatelessWidget {
  const _EmptyToday({required this.s});

  final S s;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SectionCard(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
      child: Column(
        children: <Widget>[
          Icon(Icons.check_circle_outline_rounded, size: 34, color: scheme.primary),
          const SizedBox(height: 10),
          Text(s.emptyList, style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}
