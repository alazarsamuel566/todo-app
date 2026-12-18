import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/todo.dart';

abstract interface class TodoStore {
  Future<List<Todo>> load();

  Future<void> save(List<Todo> todos);
}

/// Persists tasks as a JSON list in the platform's shared preferences.
class SharedPreferencesTodoStore implements TodoStore {
  SharedPreferencesTodoStore(this._preferences);

  static const String storageKey = 'todo_app.tasks.v1';

  final SharedPreferences _preferences;

  @override
  Future<List<Todo>> load() async {
    final raw = _preferences.getString(storageKey);
    if (raw == null || raw.isEmpty) return const [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .map(Todo.fromJson)
          .whereType<Todo>()
          .toList(growable: false);
    } on FormatException {
      // Ignore unreadable local data instead of blocking app startup.
      return const [];
    }
  }

  @override
  Future<void> save(List<Todo> todos) async {
    final payload = jsonEncode(
      todos.map((todo) => todo.toJson()).toList(growable: false),
    );
    await _preferences.setString(storageKey, payload);
  }
}
