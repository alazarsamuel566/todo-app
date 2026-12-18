import 'dart:convert';

import 'package:todo_app/data/todo_store.dart';
import 'package:todo_app/models/todo.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('round-trips tasks through shared preferences', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final store = SharedPreferencesTodoStore(preferences);

    final createdAt = DateTime.utc(2026, 12, 18, 9, 30);
    await store.save([
      Todo(
        id: 'one',
        title: 'First task',
        createdAt: createdAt,
        completed: true,
      ),
      Todo(
        id: 'two',
        title: 'Second task',
        createdAt: createdAt,
        note: 'Bring the folder',
        dueDate: DateTime(2026, 12, 20),
      ),
    ]);

    final reloaded = await SharedPreferencesTodoStore(
      await SharedPreferences.getInstance(),
    ).load();

    expect(reloaded, hasLength(2));
    expect(reloaded.first.id, 'one');
    expect(reloaded.first.title, 'First task');
    expect(reloaded.first.completed, isTrue);
    expect(reloaded.first.createdAt.toUtc(), createdAt);
    expect(reloaded.last.completed, isFalse);
    expect(reloaded.last.note, 'Bring the folder');
    expect(reloaded.last.dueDate, DateTime(2026, 12, 20));
    expect(reloaded.first.note, isEmpty);
    expect(reloaded.first.dueDate, isNull);
  });

  test('returns an empty list for missing or corrupt data', () async {
    SharedPreferences.setMockInitialValues({});
    expect(
      await SharedPreferencesTodoStore(await SharedPreferences.getInstance())
          .load(),
      isEmpty,
    );

    SharedPreferences.setMockInitialValues({
      SharedPreferencesTodoStore.storageKey: '{not json',
    });
    expect(
      await SharedPreferencesTodoStore(await SharedPreferences.getInstance())
          .load(),
      isEmpty,
    );
  });

  test('skips invalid entries but keeps valid ones', () async {
    SharedPreferences.setMockInitialValues({
      SharedPreferencesTodoStore.storageKey: jsonEncode([
        {
          'id': 'ok',
          'title': 'Still valid',
          'createdAt': '2026-12-18T09:00:00.000Z',
          'completed': false,
        },
        {'id': 7},
        'not a task',
      ]),
    });

    final todos = await SharedPreferencesTodoStore(
      await SharedPreferences.getInstance(),
    ).load();

    expect(todos.map((todo) => todo.title), ['Still valid']);
  });
}
