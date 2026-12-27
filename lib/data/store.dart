import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n.dart';
import '../models.dart';

const String _storageKey = 'tasks_state_v1';
const List<int> _palette = <int>[0xFF0E7C86, 0xFF4C6FFF, 0xFFE8A33D, 0xFFB65BD8, 0xFFE05A5A];

bool sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

class TaskStore extends ChangeNotifier {
  TaskStore._(this._prefs, this.tasks, this.lists, this.lang, this.themeMode);

  final SharedPreferences _prefs;
  final List<Task> tasks;
  final List<TaskList> lists;
  Lang lang;
  ThemeMode themeMode;
  int _counter = 0;

  static Future<TaskStore> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null) {
      final seed = _seed();
      final store = TaskStore._(prefs, seed.$2, seed.$1, Lang.ar, ThemeMode.light);
      await store._save();
      return store;
    }
    final data = jsonDecode(raw) as Map<String, dynamic>;
    final lists = (data['lists'] as List<dynamic>)
        .map((e) => TaskList.fromJson(e as Map<String, dynamic>))
        .toList();
    final tasks = (data['tasks'] as List<dynamic>)
        .map((e) => Task.fromJson(e as Map<String, dynamic>))
        .toList();
    return TaskStore._(
      prefs,
      tasks,
      lists,
      Lang.values[(data['lang'] as num?)?.toInt() ?? 0],
      ThemeMode.values[(data['theme'] as num?)?.toInt() ?? 0],
    );
  }

  String newId(String prefix) {
    _counter++;
    return '$prefix${DateTime.now().microsecondsSinceEpoch}$_counter';
  }

  Future<void> _save() async {
    await _prefs.setString(
      _storageKey,
      jsonEncode(<String, dynamic>{
        'lists': lists.map((e) => e.toJson()).toList(),
        'tasks': tasks.map((e) => e.toJson()).toList(),
        'lang': lang.index,
        'theme': themeMode.index,
      }),
    );
  }

  Future<void> setLang(Lang value) async {
    lang = value;
    notifyListeners();
    await _save();
  }

  Future<void> toggleTheme() async {
    themeMode = themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
    await _save();
  }

  TaskList? listById(String id) {
    for (final list in lists) {
      if (list.id == id) return list;
    }
    return null;
  }

  List<Task> get todayTasks {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final result = tasks.where((t) {
      final due = t.dueDate;
      if (due == null) return false;
      if (sameDay(due, now)) return true;
      return !t.done && due.isBefore(start);
    }).toList();
    result.sort((a, b) {
      if (a.done != b.done) return a.done ? 1 : -1;
      final aOver = isOverdue(a);
      final bOver = isOverdue(b);
      if (aOver != bOver) return aOver ? -1 : 1;
      final byPriority = b.priority.index.compareTo(a.priority.index);
      if (byPriority != 0) return byPriority;
      return a.dueDate!.compareTo(b.dueDate!);
    });
    return result;
  }

  int get todayTotal => todayTasks.length;
  int get todayDone => todayTasks.where((t) => t.done).length;
  double get todayProgress => todayTotal == 0 ? 0 : todayDone / todayTotal;

  bool isOverdue(Task task) {
    final due = task.dueDate;
    if (due == null || task.done) return false;
    final now = DateTime.now();
    return due.isBefore(DateTime(now.year, now.month, now.day));
  }

  DateTime get _todayStart {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  List<Task> get completedLastSeven {
    final from = _todayStart.subtract(const Duration(days: 6));
    return tasks.where((t) => t.completedAt != null && !t.completedAt!.isBefore(from)).toList();
  }

  List<int> get weeklyBars {
    final days = weekDays;
    return List<int>.generate(7, (i) {
      return tasks.where((t) => t.completedAt != null && sameDay(t.completedAt!, days[i])).length;
    });
  }

  List<DateTime> get weekDays {
    final from = _todayStart.subtract(const Duration(days: 6));
    return List<DateTime>.generate(7, (i) => from.add(Duration(days: i)));
  }

  int get streak {
    var day = _todayStart;
    if (tasks.every((t) => t.completedAt == null || !sameDay(t.completedAt!, day))) {
      day = day.subtract(const Duration(days: 1));
    }
    var count = 0;
    while (tasks.any((t) => t.completedAt != null && sameDay(t.completedAt!, day))) {
      count++;
      day = day.subtract(const Duration(days: 1));
    }
    return count;
  }

  int openInList(String listId) => tasks.where((t) => t.listId == listId && !t.done).length;
  int totalInList(String listId) => tasks.where((t) => t.listId == listId).length;
  int doneInList(String listId) => tasks.where((t) => t.listId == listId && t.done).length;

  Future<void> addTask(Task task) async {
    tasks.add(task);
    notifyListeners();
    await _save();
  }

  Future<void> updateTask(Task task) async {
    final index = tasks.indexWhere((t) => t.id == task.id);
    if (index == -1) return;
    tasks[index] = task;
    notifyListeners();
    await _save();
  }

  Future<void> toggle(Task task) async {
    task.done = !task.done;
    task.completedAt = task.done ? DateTime.now() : null;
    notifyListeners();
    await _save();
  }

  Future<void> removeTask(Task task) async {
    tasks.removeWhere((t) => t.id == task.id);
    notifyListeners();
    await _save();
  }

  Future<void> clearCompleted() async {
    tasks.removeWhere((t) => t.done);
    notifyListeners();
    await _save();
  }

  Future<TaskList> addList(String name) async {
    final list = TaskList(id: newId('l'), name: name, color: _palette[lists.length % _palette.length]);
    lists.add(list);
    notifyListeners();
    await _save();
    return list;
  }

  Future<void> removeList(TaskList list) async {
    lists.removeWhere((l) => l.id == list.id);
    for (final task in tasks) {
      if (task.listId == list.id) task.listId = '';
    }
    notifyListeners();
    await _save();
  }

  static (List<TaskList>, List<Task>) _seed() {
    final lists = <TaskList>[
      TaskList(id: 'l1', name: 'الشغل', color: 0xFF0E7C86),
      TaskList(id: 'l2', name: 'الكلية', color: 0xFF4C6FFF),
      TaskList(id: 'l3', name: 'شخصي', color: 0xFFE8A33D),
    ];
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    var n = 0;
    String id() => 'seed${++n}';

    final tasks = <Task>[
      Task(
        id: id(),
        title: 'تسليم مشروع الفلاتر',
        note: 'آخر تعديل على الشاشة الرئيسية قبل التسليم',
        priority: Priority.high,
        listId: 'l2',
        dueDate: today.add(const Duration(hours: 20)),
      ),
      Task(
        id: id(),
        title: 'مراجعة محاضرة الداتا ستراكشر',
        note: 'الأشجار الثنائية والـ AVL',
        priority: Priority.high,
        listId: 'l2',
        dueDate: today.add(const Duration(hours: 18)),
      ),
      Task(
        id: id(),
        title: 'فاتورة الإنترنت',
        priority: Priority.medium,
        listId: 'l1',
        dueDate: today.subtract(const Duration(days: 1, hours: 2)),
      ),
      Task(
        id: id(),
        title: 'اجتماع الفريق الأسبوعي',
        priority: Priority.medium,
        listId: 'l1',
        dueDate: today.add(const Duration(hours: 11)),
        done: true,
        completedAt: today.add(const Duration(hours: 11)),
      ),
      Task(
        id: id(),
        title: 'تمرين جيم',
        priority: Priority.low,
        listId: 'l3',
        dueDate: today.add(const Duration(hours: 21)),
      ),
      Task(
        id: id(),
        title: 'قراءة ٢٠ صفحة',
        priority: Priority.low,
        listId: 'l3',
        dueDate: today.add(const Duration(hours: 22)),
        done: true,
        completedAt: today.add(const Duration(hours: 9)),
      ),
      Task(
        id: id(),
        title: 'تحضير سلايدات المحاضرة',
        priority: Priority.medium,
        listId: 'l2',
        dueDate: today.add(const Duration(days: 1, hours: 16)),
      ),
    ];

    const history = <(int, String, String, int)>[
      (6, 'مراجعة درس Algorithms', 'l2', 1),
      (5, 'تمرين جيم', 'l3', 0),
      (5, 'رد على إيميلات الشغل', 'l1', 1),
      (5, 'مراجعة كود المشروع', 'l1', 2),
      (4, 'تشطيب شاشة الإعدادات', 'l1', 1),
      (4, 'مذاكرة الداتا ستراكشر', 'l2', 2),
      (3, 'تحضير أسئلة السكشن', 'l2', 1),
      (3, 'مكالمة مع الفريق', 'l1', 1),
      (3, 'تمرين مشي ٣٠ دقيقة', 'l3', 0),
      (3, 'قراءة ٢٠ صفحة', 'l3', 0),
      (2, 'مراجعة الـ Cubit', 'l2', 2),
      (1, 'رد على العميل', 'l1', 1),
      (1, 'تمرين جيم', 'l3', 0),
    ];
    for (final item in history) {
      final day = today.subtract(Duration(days: item.$1));
      tasks.add(
        Task(
          id: id(),
          title: item.$2,
          priority: Priority.values[item.$4],
          listId: item.$3,
          dueDate: day.add(const Duration(hours: 17)),
          done: true,
          completedAt: day.add(Duration(hours: 10 + (item.$1 % 6))),
        ),
      );
    }
    return (lists, tasks);
  }
}
