import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/todo_store.dart';
import '../models/todo.dart';

/// A removed task plus the position it occupied, so an undo can put it back
/// where it was.
@immutable
class DeletedTodo {
  const DeletedTodo({required this.todo, required this.index});

  final Todo todo;
  final int index;
}

class TodoController extends ChangeNotifier {
  TodoController(
    this._store, {
    List<Todo> initial = const [],
    DateTime Function()? clock,
  }) : _todos = List.of(initial),
       _clock = clock ?? DateTime.now;

  /// Loads saved tasks before creating the controller.
  static Future<TodoController> load(
    TodoStore store, {
    DateTime Function()? clock,
  }) async {
    final todos = await store.load();
    return TodoController(store, initial: todos, clock: clock);
  }

  final TodoStore _store;
  final DateTime Function() _clock;
  final List<Todo> _todos;
  Future<void> _pendingSave = Future<void>.value();
  int _idSequence = 0;

  List<Todo> get todos => List.unmodifiable(_todos);

  int get totalCount => _todos.length;

  int get completedCount => _todos.where((todo) => todo.completed).length;

  int get activeCount => totalCount - completedCount;

  Todo? todoById(String id) {
    for (final todo in _todos) {
      if (todo.id == id) return todo;
    }
    return null;
  }

  /// Adds a trimmed, non-empty task at the top of the list.
  Todo add(String title, {String note = '', DateTime? dueDate}) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(
        title,
        'title',
        'A task needs a non-empty title.',
      );
    }

    final now = _clock();
    final todo = Todo(
      id: '${now.microsecondsSinceEpoch}-${_idSequence++}',
      title: trimmed,
      createdAt: now,
      note: note.trim(),
      dueDate: _dateOnly(dueDate),
    );
    _todos.insert(0, todo);
    _commit();
    return todo;
  }

  void toggle(String id) {
    final index = _indexOf(id);
    if (index == -1) return;
    final todo = _todos[index];
    _todos[index] = todo.copyWith(completed: !todo.completed);
    _commit();
  }

  void update(
    String id, {
    required String title,
    bool? completed,
    String? note,
    DateTime? dueDate,
    bool clearDueDate = false,
  }) {
    final index = _indexOf(id);
    if (index == -1) return;

    final trimmed = title.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(
        title,
        'title',
        'A task needs a non-empty title.',
      );
    }

    _todos[index] = _todos[index].copyWith(
      title: trimmed,
      completed: completed,
      note: note?.trim(),
      dueDate: _dateOnly(dueDate),
      clearDueDate: clearDueDate,
    );
    _commit();
  }

  static DateTime? _dateOnly(DateTime? value) {
    if (value == null) return null;
    return DateTime(value.year, value.month, value.day);
  }

  /// Removes a task and returns the information needed to restore it.
  DeletedTodo? delete(String id) {
    final index = _indexOf(id);
    if (index == -1) return null;
    final removed = _todos.removeAt(index);
    _commit();
    return DeletedTodo(todo: removed, index: index);
  }

  /// Puts a deleted task back at its previous position.
  bool restore(DeletedTodo deleted) {
    if (todoById(deleted.todo.id) != null) return false;
    final index = deleted.index.clamp(0, _todos.length);
    _todos.insert(index, deleted.todo);
    _commit();
    return true;
  }

  /// Completes once every change made so far has been handed to the store.
  Future<void> flush() => _pendingSave;

  int _indexOf(String id) => _todos.indexWhere((todo) => todo.id == id);

  void _commit() {
    notifyListeners();

    // Writes are chained so a slow save can never overwrite a newer one.
    final snapshot = List<Todo>.unmodifiable(_todos);
    _pendingSave = _pendingSave.then((_) async {
      try {
        await _store.save(snapshot);
      } catch (error) {
        debugPrint('Could not save tasks: $error');
      }
    });
  }
}
