import 'package:flutter_test/flutter_test.dart';
import 'package:todo_app/models/todo.dart';
import 'package:todo_app/state/todo_controller.dart';

import 'support/memory_todo_store.dart';

void main() {
  group('TodoController', () {
    late MemoryTodoStore store;
    late TodoController controller;
    late DateTime now;

    setUp(() {
      store = MemoryTodoStore();
      now = DateTime(2026, 12, 18, 9);
      controller = TodoController(
        store,
        clock: () => now = now.add(const Duration(minutes: 1)),
      );
    });

    test('add trims titles, rejects blanks, and puts newest first', () {
      controller.add('  First task  ');
      controller.add('Second task');

      expect(controller.todos.map((todo) => todo.title), [
        'Second task',
        'First task',
      ]);
      expect(controller.todos.last.title, 'First task');
      expect(controller.totalCount, 2);

      expect(() => controller.add('   '), throwsArgumentError);
      expect(controller.totalCount, 2);
    });

    test('toggle, update, and counts stay in sync', () {
      final first = controller.add('One');
      final second = controller.add('Two');

      controller.toggle(first.id);
      expect(controller.completedCount, 1);
      expect(controller.activeCount, 1);

      controller.update(second.id, title: '  Two, updated  ', completed: true);
      expect(controller.todoById(second.id)!.title, 'Two, updated');
      expect(controller.todoById(second.id)!.completed, isTrue);
      expect(controller.completedCount, 2);
      expect(controller.activeCount, 0);

      controller.update(second.id, title: 'Two again', completed: false);
      expect(controller.completedCount, 1);
      expect(controller.activeCount, 1);

      expect(
        () => controller.update(first.id, title: '   '),
        throwsArgumentError,
      );
      expect(controller.todoById(first.id)!.title, 'One');
      expect(controller.todoById('missing'), isNull);
      controller.toggle('missing');
      controller.update('missing', title: 'Ignored');
      expect(controller.totalCount, 2);
    });

    test('delete returns a snapshot and restore puts it back in place', () {
      final first = controller.add('A');
      controller.add('B');
      final newest = controller.add('C');
      // Newest first: C, B, A.

      final deleted = controller.delete(newest.id)!;
      expect(deleted.index, 0);
      expect(controller.todos.map((todo) => todo.title), ['B', 'A']);

      final middleOfList = controller.delete(
        controller.todos.firstWhere((todo) => todo.title == 'B').id,
      )!;
      expect(middleOfList.index, 0);
      expect(controller.restore(middleOfList), isTrue);
      expect(controller.restore(middleOfList), isFalse);
      expect(controller.restore(deleted), isTrue);
      expect(controller.todos.map((todo) => todo.title), ['C', 'B', 'A']);

      expect(controller.delete('missing'), isNull);
      expect(controller.todoById(first.id), isNotNull);
    });

    test('counts are zero for an empty list', () {
      expect(controller.totalCount, 0);
      expect(controller.activeCount, 0);
      expect(controller.completedCount, 0);
    });

    test('loads seeded tasks and persists mutations in order', () async {
      final seeded = MemoryTodoStore(
        initial: [
          Todo(
            id: 'seed',
            title: 'Seeded task',
            createdAt: DateTime(2026, 12, 1),
          ),
        ],
      );

      final loaded = await TodoController.load(seeded);
      expect(loaded.totalCount, 1);

      loaded.toggle('seed');
      final fresh = loaded.add('Fresh task');
      loaded.delete('seed');
      await loaded.flush();

      expect(seeded.saves, hasLength(3));
      expect(seeded.saves[0].single.completed, isTrue);
      expect(seeded.saves[1].map((todo) => todo.title), [
        'Fresh task',
        'Seeded task',
      ]);
      expect(seeded.saves.last.map((todo) => todo.id), [fresh.id]);
    });

    test('restoring keeps the original completion state', () {
      final todo = controller.add('Keep me');
      controller.toggle(todo.id);
      final deleted = controller.delete(todo.id)!;

      controller.restore(deleted);
      expect(controller.todoById(todo.id)!.completed, isTrue);
      expect(controller.completedCount, 1);
    });
  });
}
