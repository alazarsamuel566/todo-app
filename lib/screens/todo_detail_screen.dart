import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/todo.dart';
import '../state/todo_controller.dart';

/// Screen 2: create a new todo or edit/delete an existing one.
class TodoDetailScreen extends StatefulWidget {
  const TodoDetailScreen({super.key, required this.controller, this.todoId});

  final TodoController controller;

  /// `null` when creating a new todo, otherwise the id to look up.
  final String? todoId;

  @override
  State<TodoDetailScreen> createState() => _TodoDetailScreenState();
}

class _TodoDetailScreenState extends State<TodoDetailScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  DateTime? _dueDate;
  Todo? _initial;

  bool get _isNew => widget.todoId == null;

  @override
  void initState() {
    super.initState();
    final todo = _isNew ? null : widget.controller.todoById(widget.todoId!);
    _initial = todo;
    if (todo != null) {
      _titleController.text = todo.title;
      _noteController.text = todo.note;
      _dueDate = todo.dueDate;
    }
    _titleController.addListener(_onTitleChanged);
  }

  @override
  void dispose() {
    _titleController.removeListener(_onTitleChanged);
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _onTitleChanged() {
    setState(() {});
  }

  bool get _canSave => _titleController.text.trim().isNotEmpty;

  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime(now.year, now.month, now.day),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _dueDate = DateTime(picked.year, picked.month, picked.day);
    });
  }

  void _save() {
    if (!_canSave) return;

    final title = _titleController.text;
    final note = _noteController.text;
    final dueDate = _dueDate;
    final initial = _initial;

    if (initial == null) {
      widget.controller.add(title, note: note, dueDate: dueDate);
    } else {
      widget.controller.update(
        initial.id,
        title: title,
        note: note,
        dueDate: dueDate,
        clearDueDate: dueDate == null,
      );
    }
    context.pop();
  }

  void _delete() {
    final initial = _initial;
    if (initial == null) return;

    final deleted = widget.controller.delete(initial.id);
    if (deleted == null) return;

    final messenger = ScaffoldMessenger.of(context);
    context.pop();
    messenger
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

  @override
  Widget build(BuildContext context) {
    final notFound = !_isNew && _initial == null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          notFound
              ? 'Todo Detail'
              : _isNew
              ? 'New Todo'
              : 'Todo Detail',
        ),
      ),
      body: SafeArea(
        child: notFound
            ? const Center(
                child: Text('Todo not found', style: TextStyle(fontSize: 18)),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      key: const Key('detail-title-field'),
                      controller: _titleController,
                      autofocus: _isNew,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Title',
                        hintText: 'What needs to be done?',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      key: const Key('detail-note-field'),
                      controller: _noteController,
                      minLines: 3,
                      maxLines: 6,
                      decoration: const InputDecoration(
                        labelText: 'Note (optional)',
                        alignLabelWithHint: true,
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.event),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _dueDate == null
                                    ? 'No due date'
                                    : 'Due ${_dueDate!.year}-'
                                          '${_dueDate!.month.toString().padLeft(2, '0')}-'
                                          '${_dueDate!.day.toString().padLeft(2, '0')}',
                                key: const Key('detail-due-date-label'),
                              ),
                            ),
                            if (_dueDate != null)
                              IconButton(
                                key: const Key('clear-due-date-button'),
                                tooltip: 'Clear due date',
                                icon: const Icon(Icons.close),
                                onPressed: () {
                                  setState(() {
                                    _dueDate = null;
                                  });
                                },
                              ),
                            TextButton(
                              key: const Key('pick-due-date-button'),
                              onPressed: _pickDueDate,
                              child: Text(
                                _dueDate == null ? 'Pick date' : 'Change',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      key: const Key('save-task-button'),
                      onPressed: _canSave ? _save : null,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Text('Save'),
                      ),
                    ),
                    if (!_isNew) ...[
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        key: const Key('delete-task-button'),
                        onPressed: _delete,
                        icon: const Icon(Icons.delete_outline),
                        label: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Text('Delete'),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
      ),
    );
  }
}
