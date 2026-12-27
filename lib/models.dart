import 'package:flutter/material.dart';

enum Priority { low, medium, high }

class TaskList {
  TaskList({required this.id, required this.name, required this.color});

  final String id;
  String name;
  int color;

  Color get colorValue => Color(color);

  Map<String, dynamic> toJson() => <String, dynamic>{'id': id, 'name': name, 'color': color};

  factory TaskList.fromJson(Map<String, dynamic> json) => TaskList(
        id: json['id'] as String,
        name: json['name'] as String,
        color: (json['color'] as num).toInt(),
      );
}

class Task {
  Task({
    required this.id,
    required this.title,
    this.note = '',
    this.priority = Priority.medium,
    this.listId = '',
    this.dueDate,
    this.done = false,
    this.completedAt,
  });

  final String id;
  String title;
  String note;
  Priority priority;
  String listId;
  DateTime? dueDate;
  bool done;
  DateTime? completedAt;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'note': note,
        'priority': priority.index,
        'listId': listId,
        'due': dueDate?.toIso8601String(),
        'done': done,
        'completedAt': completedAt?.toIso8601String(),
      };

  factory Task.fromJson(Map<String, dynamic> json) => Task(
        id: json['id'] as String,
        title: json['title'] as String,
        note: (json['note'] as String?) ?? '',
        priority: Priority.values[(json['priority'] as num?)?.toInt() ?? 1],
        listId: (json['listId'] as String?) ?? '',
        dueDate: json['due'] == null ? null : DateTime.parse(json['due'] as String),
        done: (json['done'] as bool?) ?? false,
        completedAt:
            json['completedAt'] == null ? null : DateTime.parse(json['completedAt'] as String),
      );
}
