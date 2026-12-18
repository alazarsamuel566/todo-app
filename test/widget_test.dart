import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_app/app.dart';
import 'package:todo_app/models/todo.dart';
import 'package:todo_app/state/todo_controller.dart';

import 'support/memory_todo_store.dart';

typedef _Harness = ({TodoController controller, MemoryTodoStore store});

Future<_Harness> _pumpApp(
  WidgetTester tester, {
  List<Todo> initial = const [],
}) async {
  tester.view.physicalSize = const Size(430, 932);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final store = MemoryTodoStore(initial: initial);
  final controller = TodoController(store, initial: initial);
  await tester.pumpWidget(TodoApp(controller: controller));
  await tester.pumpAndSettle();

  return (controller: controller, store: store);
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _addTask(WidgetTester tester, String title) async {
  await tester.enterText(find.byKey(const Key('add-task-field')), title);
  await tester.pump();
  await tester.tap(find.byKey(const Key('add-task-button')));
  await tester.pumpAndSettle();
}

Finder _checkboxFor(String id) {
  return find.descendant(
    of: find.byKey(ValueKey('todo-item-$id')),
    matching: find.byType(Checkbox),
  );
}

void main() {
  testWidgets('add, mark done, delete with Undo, and edit a task', (
    tester,
  ) async {
    final harness = await _pumpApp(tester);
    final controller = harness.controller;

    expect(find.text('My To-Do List'), findsOneWidget);
    expect(find.text('No tasks yet'), findsOneWidget);
    expect(find.textContaining('%'), findsNothing);

    // Blank adds are ignored.
    await tester.tap(find.byKey(const Key('add-task-button')));
    await tester.pumpAndSettle();
    expect(controller.totalCount, 0);
    expect(find.text('No tasks yet'), findsOneWidget);

    // Add two tasks.
    await _addTask(tester, 'Buy groceries');
    await _addTask(tester, 'Book dentist');
    expect(find.text('Buy groceries'), findsOneWidget);
    expect(find.text('Book dentist'), findsOneWidget);
    expect(find.text('2 tasks left'), findsOneWidget);
    expect(controller.totalCount, 2);

    // Mark "Buy groceries" as done.
    final groceriesId = controller.todos
        .firstWhere((todo) => todo.title == 'Buy groceries')
        .id;
    await _tapVisible(tester, _checkboxFor(groceriesId));
    expect(controller.todoById(groceriesId)!.completed, isTrue);
    expect(controller.completedCount, 1);
    expect(find.text('1 task left'), findsOneWidget);
    expect(find.textContaining('%'), findsNothing);

    // Delete the active task, then undo.
    await _tapVisible(tester, find.byTooltip('Delete Book dentist'));
    expect(controller.totalCount, 1);
    expect(find.text('Book dentist'), findsNothing);
    expect(find.text('Deleted "Book dentist"'), findsOneWidget);
    expect(find.widgetWithText(SnackBarAction, 'Undo'), findsOneWidget);

    await _tapVisible(tester, find.text('Undo'));
    expect(controller.totalCount, 2);
    expect(controller.activeCount, 1);
    expect(find.text('Book dentist'), findsOneWidget);
    expect(controller.todos.first.title, 'Book dentist');
    expect(find.text('Deleted "Book dentist"'), findsNothing);

    // Screen 2: edit the title and status, then save.
    await _tapVisible(tester, find.byTooltip('Edit Buy groceries'));
    expect(find.text('Edit Task'), findsOneWidget);
    expect(
      tester
          .widget<SwitchListTile>(find.byKey(const Key('edit-status-switch')))
          .value,
      isTrue,
    );

    await tester.enterText(
      find.byKey(const Key('edit-task-field')),
      '  Buy oat milk  ',
    );
    await tester.pump();
    await _tapVisible(tester, find.byKey(const Key('edit-status-switch')));
    expect(
      tester
          .widget<SwitchListTile>(find.byKey(const Key('edit-status-switch')))
          .value,
      isFalse,
    );

    await _tapVisible(tester, find.byKey(const Key('save-task-button')));
    expect(find.text('Edit Task'), findsNothing);
    expect(find.text('Buy oat milk'), findsOneWidget);
    expect(find.text('Buy groceries'), findsNothing);
    expect(find.text('2 tasks left'), findsOneWidget);
    expect(controller.todoById(groceriesId)!.title, 'Buy oat milk');
    expect(controller.todoById(groceriesId)!.completed, isFalse);
    expect(find.textContaining('%'), findsNothing);

    // The saved snapshot has the trimmed title and final state.
    await controller.flush();
    expect(harness.store.saves, isNotEmpty);
    final saved = harness.store.saves.last;
    expect(saved.map((todo) => todo.title), ['Book dentist', 'Buy oat milk']);
    expect(saved.every((todo) => !todo.completed), isTrue);
  });

  testWidgets('keyboard submit adds a task and clears the field', (
    tester,
  ) async {
    final harness = await _pumpApp(tester);

    await tester.enterText(
      find.byKey(const Key('add-task-field')),
      'Stretch for five minutes',
    );
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(harness.controller.totalCount, 1);
    expect(find.text('Stretch for five minutes'), findsOneWidget);
    expect(find.text('1 task left'), findsOneWidget);
    final field = tester.widget<TextField>(
      find.byKey(const Key('add-task-field')),
    );
    expect(field.controller!.text, isEmpty);
  });

  testWidgets('empty edits are rejected and cancel discards changes', (
    tester,
  ) async {
    final seeded = Todo(
      id: 'seed',
      title: 'Plan the week',
      createdAt: DateTime(2026, 12, 18, 9),
    );
    final harness = await _pumpApp(tester, initial: [seeded]);

    await _tapVisible(tester, find.byTooltip('Edit Plan the week'));
    expect(find.text('Edit Task'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('edit-task-field')), '   ');
    await tester.pump();
    await _tapVisible(tester, find.byKey(const Key('save-task-button')));
    expect(find.text('Please enter a task title.'), findsOneWidget);
    expect(find.text('Edit Task'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('edit-task-field')),
      'Changed but discarded',
    );
    await tester.pump();
    await _tapVisible(tester, find.byKey(const Key('cancel-edit-button')));

    expect(find.text('Edit Task'), findsNothing);
    expect(find.text('Plan the week'), findsOneWidget);
    expect(find.text('Changed but discarded'), findsNothing);
    expect(harness.controller.todoById('seed')!.title, 'Plan the week');
  });

  testWidgets('the whole task row toggles while edit and delete still work', (
    tester,
  ) async {
    final seeded = [
      Todo(
        id: 'row',
        title: 'Walk the dog',
        createdAt: DateTime(2026, 12, 18, 9),
      ),
      Todo(
        id: 'other',
        title: 'Call mum',
        createdAt: DateTime(2026, 12, 18, 10),
      ),
    ];
    final harness = await _pumpApp(tester, initial: seeded);

    // Tapping the row text toggles completion.
    await _tapVisible(tester, find.text('Walk the dog'));
    expect(harness.controller.todoById('row')!.completed, isTrue);

    // Tapping the empty area just before the buttons toggles it back.
    final cardRect = tester.getRect(
      find.byKey(const ValueKey('todo-card-row')),
    );
    final editRect = tester.getRect(find.byTooltip('Edit Walk the dog'));
    await tester.tapAt(Offset(editRect.center.dx - 32, cardRect.center.dy));
    await tester.pumpAndSettle();
    expect(harness.controller.todoById('row')!.completed, isFalse);

    // Tapping the edit icon opens the editor without toggling completion.
    await _tapVisible(tester, find.byTooltip('Edit Walk the dog'));
    expect(find.text('Edit Task'), findsOneWidget);
    expect(harness.controller.todoById('row')!.completed, isFalse);
    await _tapVisible(tester, find.byKey(const Key('cancel-edit-button')));
    expect(harness.controller.todoById('row')!.completed, isFalse);

    // Tapping the delete icon deletes without toggling first, so Undo brings
    // the task back in the same state.
    await _tapVisible(tester, find.text('Walk the dog'));
    expect(harness.controller.todoById('row')!.completed, isTrue);
    await _tapVisible(tester, find.byTooltip('Delete Walk the dog'));
    expect(harness.controller.todoById('row'), isNull);
    expect(harness.controller.totalCount, 1);
    await _tapVisible(tester, find.text('Undo'));
    expect(harness.controller.todoById('row')!.completed, isTrue);
    expect(harness.controller.totalCount, 2);
  });

  testWidgets('finishing every task shows the done message and no percentage', (
    tester,
  ) async {
    final seeded = Todo(
      id: 'only',
      title: 'Finish the draft',
      createdAt: DateTime(2026, 12, 18, 9),
    );
    final harness = await _pumpApp(tester, initial: [seeded]);

    await _tapVisible(tester, _checkboxFor('only'));

    expect(harness.controller.completedCount, 1);
    expect(harness.controller.activeCount, 0);
    expect(find.text('All tasks are done!'), findsOneWidget);
    expect(find.textContaining('%'), findsNothing);
  });
}
