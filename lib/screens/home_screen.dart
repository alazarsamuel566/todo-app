import 'package:flutter/material.dart';

import '../models/todo.dart';
import '../state/todo_controller.dart';
import 'edit_task_screen.dart';

/// Screen 1: the task list.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.controller});

  final TodoController controller;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _newTaskController = TextEditingController();

  @override
  void dispose() {
    _newTaskController.dispose();
    super.dispose();
  }

  void _addTask() {
    final title = _newTaskController.text.trim();
    if (title.isEmpty) return;

    widget.controller.add(title);
    _newTaskController.clear();
  }

  void _openEditScreen(Todo todo) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) =>
            EditTaskScreen(controller: widget.controller, todo: todo),
      ),
    );
  }

  void _deleteTask(Todo todo) {
    final deleted = widget.controller.delete(todo.id);
    if (deleted == null) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Deleted "${deleted.todo.title}"'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              widget.controller.restore(deleted);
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
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ListenableBuilder(
            listenable: widget.controller,
            builder: (context, child) {
              final todos = widget.controller.todos;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          key: const Key('add-task-field'),
                          controller: _newTaskController,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _addTask(),
                          decoration: const InputDecoration(
                            hintText: 'Enter a new task',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        height: 56,
                        child: FilledButton(
                          key: const Key('add-task-button'),
                          onPressed: _addTask,
                          child: const Text('Add'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (todos.isEmpty)
                    const Expanded(child: _EmptyTaskList())
                  else ...[
                    Text(
                      _getSummary(widget.controller.activeCount),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: ListView.builder(
                        itemCount: todos.length,
                        itemBuilder: (context, index) {
                          final todo = todos[index];
                          return Card(
                            key: ValueKey('todo-card-${todo.id}'),
                            margin: const EdgeInsets.only(bottom: 8),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              key: ValueKey('todo-item-${todo.id}'),
                              onTap: () {
                                widget.controller.toggle(todo.id);
                              },
                              child: Row(
                                children: [
                                  Checkbox(
                                    value: todo.completed,
                                    onChanged: (_) {
                                      widget.controller.toggle(todo.id);
                                    },
                                  ),
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 16,
                                      ),
                                      child: Text(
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
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Edit ${todo.title}',
                                    icon: const Icon(Icons.edit),
                                    onPressed: () => _openEditScreen(todo),
                                  ),
                                  IconButton(
                                    tooltip: 'Delete ${todo.title}',
                                    icon: const Icon(Icons.delete),
                                    onPressed: () => _deleteTask(todo),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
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
  const _EmptyTaskList();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle_outline, size: 64, color: Colors.grey),
          SizedBox(height: 12),
          Text(
            'No tasks yet',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 4),
          Text(
            'Add your first task above.',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
