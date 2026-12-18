import 'package:flutter/foundation.dart';

@immutable
class Todo {
  const Todo({
    required this.id,
    required this.title,
    required this.createdAt,
    this.completed = false,
  });

  final String id;
  final String title;
  final DateTime createdAt;
  final bool completed;

  Todo copyWith({String? title, bool? completed}) {
    return Todo(
      id: id,
      title: title ?? this.title,
      createdAt: createdAt,
      completed: completed ?? this.completed,
    );
  }

  Map<String, Object?> toJson() {
    return {
      'id': id,
      'title': title,
      'createdAt': createdAt.toUtc().toIso8601String(),
      'completed': completed,
    };
  }

  /// Returns `null` when [json] is not a valid stored task.
  static Todo? fromJson(Object? json) {
    if (json is! Map) return null;

    final id = json['id'];
    final title = json['title'];
    final createdAtRaw = json['createdAt'];
    final completed = json['completed'];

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

    return Todo(
      id: id,
      title: title,
      createdAt: createdAt.toLocal(),
      completed: completed,
    );
  }
}
