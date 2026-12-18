import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/todo.dart';
import '../state/todo_controller.dart';

const _monthNames = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String formatDueDate(DateTime date) =>
    'Due ${_monthNames[date.month - 1]} ${date.day}, ${date.year}';

/// Screen 1: the task list.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.controller});

  final TodoController controller;

  void _deleteTask(BuildContext context, Todo todo) {
    final deleted = controller.delete(todo.id);
    if (deleted == null) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Deleted "${deleted.todo.title}"'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              controller.restore(deleted);
            },
          ),
        ),
      );
  }

  String _getSummary(int activeCount) {
    if (activeCount == 0) return 'All tasks are done!';
    if (activeCount == 1) return '1 task left';
    return '$activeCount tasks left';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My To-Do List')),
      floatingActionButton: FloatingActionButton(
        key: const Key('add-todo-button'),
        tooltip: 'Add todo',
        onPressed: () => context.go('/todo/new'),
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ListenableBuilder(
            listenable: controller,
            builder: (context, child) {
              final todos = controller.todos;

              if (todos.isEmpty) {
                return _EmptyTaskList(onAdd: () => context.go('/todo/new'));
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    _getSummary(controller.activeCount),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.only(bottom: 88),
                      itemCount: todos.length,
                      itemBuilder: (context, index) {
                        final todo = todos[index];
                        return Card(
                          key: ValueKey('todo-card-${todo.id}'),
                          margin: const EdgeInsets.only(bottom: 8),
                          clipBehavior: Clip.antiAlias,
                          child: Row(
                            children: [
                              Checkbox(
                                value: todo.completed,
                                onChanged: (_) => controller.toggle(todo.id),
                              ),
                              Expanded(
                                child: InkWell(
                                  key: ValueKey('todo-item-${todo.id}'),
                                  onTap: () => context.go('/todo/${todo.id}'),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          todo.title,
                                          style: TextStyle(
                                            fontSize: 16,
                                            decoration: todo.completed
                                                ? TextDecoration.lineThrough
                                                : null,
                                            color: todo.completed
                                                ? Colors.grey
                                                : null,
                                          ),
                                        ),
                                        if (todo.dueDate != null) ...[
                                          const SizedBox(height: 2),
                                          Text(
                                            formatDueDate(todo.dueDate!),
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: Colors.grey.shade700,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Delete ${todo.title}',
                                icon: const Icon(Icons.delete),
                                onPressed: () => _deleteTask(context, todo),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _EmptyTaskList extends StatelessWidget {
  const _EmptyTaskList({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle_outline, size: 64, color: Colors.grey),
          const SizedBox(height: 12),
          const Text(
            'No tasks yet',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          const Text(
            'Add your first task to get started.',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 16),
          FilledButton(
            key: const Key('add-first-todo-button'),
            onPressed: onAdd,
            child: const Text('Add your first todo'),
          ),
        ],
      ),
    );
  }
}
