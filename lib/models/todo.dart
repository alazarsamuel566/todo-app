import 'package:flutter/foundation.dart';

DateTime _dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

@immutable
class Todo {
  const Todo({
    required this.id,
    required this.title,
    required this.createdAt,
    this.completed = false,
    this.note = '',
    this.dueDate,
  });

  final String id;
  final String title;
  final DateTime createdAt;
  final bool completed;
  final String note;

  /// Local date without a time of day, or `null` when no due date is set.
  final DateTime? dueDate;

  Todo copyWith({
    String? title,
    bool? completed,
    String? note,
    DateTime? dueDate,
    bool clearDueDate = false,
  }) {
    return Todo(
      id: id,
      title: title ?? this.title,
      createdAt: createdAt,
      completed: completed ?? this.completed,
      note: note ?? this.note,
      dueDate: clearDueDate
          ? null
          : dueDate == null
          ? this.dueDate
          : _dateOnly(dueDate),
    );
  }

  Map<String, Object?> toJson() {
    return {
      'id': id,
      'title': title,
      'createdAt': createdAt.toUtc().toIso8601String(),
      'completed': completed,
      'note': note,
      'dueDate': dueDate == null ? null : _dateOnly(dueDate!).toIso8601String(),
    };
  }

  /// Returns `null` when [json] is not a valid stored task.
  static Todo? fromJson(Object? json) {
    if (json is! Map) return null;

    final id = json['id'];
    final title = json['title'];
    final createdAtRaw = json['createdAt'];
    final completed = json['completed'];
    final noteRaw = json['note'];
    final dueDateRaw = json['dueDate'];

    if (id is! String ||
        id.isEmpty ||
        title is! String ||
        title.trim().isEmpty ||
        createdAtRaw is! String ||
        completed is! bool) {
      return null;
    }

    final createdAt = DateTime.tryParse(createdAtRaw);
    if (createdAt == null) return null;

    if (noteRaw != null && noteRaw is! String) return null;

    DateTime? dueDate;
    if (dueDateRaw != null) {
      if (dueDateRaw is! String) return null;
      final parsed = DateTime.tryParse(dueDateRaw);
      if (parsed == null) return null;
      dueDate = _dateOnly(parsed);
    }

    return Todo(
      id: id,
      title: title,
      createdAt: createdAt.toLocal(),
      completed: completed,
      note: (noteRaw as String?) ?? '',
      dueDate: dueDate,
    );
  }
}
