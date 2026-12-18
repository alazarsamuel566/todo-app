import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_app/app.dart';
import 'package:todo_app/models/todo.dart';
import 'package:todo_app/screens/todo_detail_screen.dart';
import 'package:todo_app/state/todo_controller.dart';

import 'support/memory_todo_store.dart';

typedef _Harness = ({TodoController controller, MemoryTodoStore store});

Future<_Harness> _pumpApp(
  WidgetTester tester, {
  List<Todo> initial = const [],
  String initialLocation = '/',
}) async {
  tester.view.physicalSize = const Size(430, 932);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final store = MemoryTodoStore(initial: initial);
  final controller = TodoController(store, initial: initial);
  await tester.pumpWidget(
    TodoApp(controller: controller, initialLocation: initialLocation),
  );
  await tester.pumpAndSettle();

  return (controller: controller, store: store);
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder _checkboxFor(String id) {
  return find.descendant(
    of: find.byKey(ValueKey('todo-card-$id')),
    matching: find.byType(Checkbox),
  );
}

void main() {
  testWidgets('empty list shows message and Add your first todo opens detail', (
    tester,
  ) async {
    final harness = await _pumpApp(tester);
    final controller = harness.controller;

    expect(find.text('My To-Do List'), findsOneWidget);
    expect(find.text('No tasks yet'), findsOneWidget);
    expect(find.text('Add your first todo'), findsOneWidget);
    expect(find.byKey(const Key('add-todo-button')), findsOneWidget);
    expect(find.byTooltip('Edit Buy groceries'), findsNothing);

    // Save is disabled while the title is empty.
    await _tapVisible(tester, find.text('Add your first todo'));
    expect(find.text('New Todo'), findsOneWidget);
    final saveButton = find.byKey(const Key('save-task-button'));
    expect(tester.widget<FilledButton>(saveButton).onPressed, isNull);

    await tester.enterText(find.byKey(const Key('detail-title-field')), '   ');
    await tester.pump();
    expect(tester.widget<FilledButton>(saveButton).onPressed, isNull);

    await tester.enterText(
      find.byKey(const Key('detail-title-field')),
      '  Buy groceries  ',
    );
    await tester.pump();
    expect(tester.widget<FilledButton>(saveButton).onPressed, isNotNull);

    await tester.enterText(
      find.byKey(const Key('detail-note-field')),
      'Milk and bread',
    );
    await _tapVisible(tester, saveButton);

    expect(find.text('New Todo'), findsNothing);
    expect(find.text('Buy groceries'), findsOneWidget);
    expect(find.text('1 task left'), findsOneWidget);
    expect(controller.totalCount, 1);
    expect(controller.todos.single.note, 'Milk and bread');
  });

  testWidgets('+ button opens detail and allows setting a due date', (
    tester,
  ) async {
    final harness = await _pumpApp(tester);

    await _tapVisible(tester, find.byKey(const Key('add-todo-button')));
    expect(find.text('New Todo'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('detail-title-field')),
      'Pay rent',
    );
    await tester.pump();

    await _tapVisible(tester, find.byKey(const Key('pick-due-date-button')));
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    final now = DateTime.now();
    final picked =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
    expect(find.text('Due $picked'), findsOneWidget);
    expect(harness.controller.totalCount, 0);

    await _tapVisible(tester, find.byKey(const Key('save-task-button')));
    expect(find.text('Pay rent'), findsOneWidget);
    final todo = harness.controller.todos.single;
    expect(todo.dueDate, isNotNull);
    // The list shows the due date under the title.
    expect(find.textContaining('Due '), findsOneWidget);
  });

  testWidgets('checkbox toggles done and tapping the row opens detail', (
    tester,
  ) async {
    final seeded = [
      Todo(
        id: 'row',
        title: 'Walk the dog',
        createdAt: DateTime(2026, 12, 18, 9),
        dueDate: DateTime(2026, 12, 20),
      ),
      Todo(
        id: 'other',
        title: 'Call mum',
        createdAt: DateTime(2026, 12, 18, 10),
      ),
    ];
    final harness = await _pumpApp(tester, initial: seeded);

    expect(find.text('Due Dec 20, 2026'), findsOneWidget);
    expect(find.byTooltip('Edit Walk the dog'), findsNothing);
    expect(find.byTooltip('Delete Walk the dog'), findsOneWidget);

    // Tapping the checkbox marks it done without leaving the list.
    await _tapVisible(tester, _checkboxFor('row'));
    expect(harness.controller.todoById('row')!.completed, isTrue);
    expect(find.text('My To-Do List'), findsOneWidget);
    final title = tester.widget<Text>(find.text('Walk the dog'));
    expect(title.style?.decoration, TextDecoration.lineThrough);

    // Tapping the checkbox again marks it not done.
    await _tapVisible(tester, _checkboxFor('row'));
    expect(harness.controller.todoById('row')!.completed, isFalse);

    // Tapping the row (title) opens the detail page without toggling.
    await _tapVisible(tester, find.text('Walk the dog'));
    expect(find.text('Todo Detail'), findsOneWidget);
    expect(harness.controller.todoById('row')!.completed, isFalse);
  });

  testWidgets('detail screen edits title, note and due date, then saves', (
    tester,
  ) async {
    final seeded = Todo(
      id: 'seed',
      title: 'Plan the week',
      note: 'Old note',
      dueDate: DateTime(2026, 12, 25),
      createdAt: DateTime(2026, 12, 18, 9),
    );
    final harness = await _pumpApp(tester, initial: [seeded]);

    await _tapVisible(tester, find.text('Plan the week'));
    expect(find.text('Todo Detail'), findsOneWidget);
    expect(find.text('Old note'), findsOneWidget);
    expect(find.text('Due 2026-12-25'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('detail-title-field')),
      '  Plan next week  ',
    );
    await tester.enterText(
      find.byKey(const Key('detail-note-field')),
      'New note',
    );
    await _tapVisible(tester, find.byKey(const Key('clear-due-date-button')));
    expect(find.text('No due date'), findsOneWidget);

    await _tapVisible(tester, find.byKey(const Key('save-task-button')));
    expect(find.text('Todo Detail'), findsNothing);
    expect(find.text('Plan next week'), findsOneWidget);
    expect(find.text('Plan the week'), findsNothing);
    expect(find.text('Due Dec 25, 2026'), findsNothing);

    final updated = harness.controller.todoById('seed')!;
    expect(updated.title, 'Plan next week');
    expect(updated.note, 'New note');
    expect(updated.dueDate, isNull);

    await harness.controller.flush();
    expect(harness.store.saves, isNotEmpty);
    expect(harness.store.saves.last.single.note, 'New note');
    expect(harness.store.saves.last.single.dueDate, isNull);
  });

  testWidgets('delete from list with Undo still works', (tester) async {
    final seeded = [
      Todo(id: 'a', title: 'Buy milk', createdAt: DateTime(2026, 12, 18, 9)),
      Todo(
        id: 'b',
        title: 'Book dentist',
        createdAt: DateTime(2026, 12, 18, 10),
      ),
    ];
    final harness = await _pumpApp(tester, initial: seeded);

    await _tapVisible(tester, find.byTooltip('Delete Book dentist'));
    expect(harness.controller.totalCount, 1);
    expect(find.text('Book dentist'), findsNothing);
    expect(find.text('Deleted "Book dentist"'), findsOneWidget);

    await _tapVisible(tester, find.text('Undo'));
    expect(harness.controller.totalCount, 2);
    expect(find.text('Book dentist'), findsOneWidget);
  });

  testWidgets(
    'delete from detail removes the todo, returns to list, undo works',
    (tester) async {
      final seeded = Todo(
        id: 'gone',
        title: 'Clean desk',
        createdAt: DateTime(2026, 12, 18, 9),
      );
      final harness = await _pumpApp(tester, initial: [seeded]);

      await _tapVisible(tester, find.text('Clean desk'));
      expect(find.byKey(const Key('delete-task-button')), findsOneWidget);
      await _tapVisible(tester, find.byKey(const Key('delete-task-button')));

      expect(find.text('Todo Detail'), findsNothing);
      expect(find.text('No tasks yet'), findsOneWidget);
      expect(harness.controller.todoById('gone'), isNull);

      await _tapVisible(tester, find.text('Undo'));
      expect(harness.controller.todoById('gone'), isNotNull);
      expect(find.text('Clean desk'), findsOneWidget);
    },
  );

  testWidgets('new todo detail has no Delete button', (tester) async {
    final harness = await _pumpApp(tester);

    await _tapVisible(tester, find.byKey(const Key('add-todo-button')));
    expect(find.text('New Todo'), findsOneWidget);
    expect(find.byKey(const Key('delete-task-button')), findsNothing);
    expect(harness.controller.totalCount, 0);
  });

  testWidgets('unknown todo id shows Todo not found', (tester) async {
    await _pumpApp(tester, initialLocation: '/todo/does-not-exist');
    expect(find.text('Todo not found'), findsOneWidget);
  });

  testWidgets('deep link /todo/new opens the new todo detail', (tester) async {
    await _pumpApp(tester, initialLocation: '/todo/new');
    expect(find.text('New Todo'), findsOneWidget);
    expect(find.byKey(const Key('detail-title-field')), findsOneWidget);
  });

  testWidgets('TodoDetailScreen shows Todo not found when todo is missing', (
    tester,
  ) async {
    final controller = TodoController(MemoryTodoStore());
    await tester.pumpWidget(
      MaterialApp(
        home: TodoDetailScreen(controller: controller, todoId: 'missing'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Todo not found'), findsOneWidget);
  });
}
