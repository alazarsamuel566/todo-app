import 'package:flutter/material.dart';

import '../models/todo.dart';
import '../state/todo_controller.dart';

/// Screen 2: edit a task's title and completion status.
class EditTaskScreen extends StatefulWidget {
  const EditTaskScreen({
    super.key,
    required this.controller,
    required this.todo,
  });

  final TodoController controller;
  final Todo todo;

  @override
  State<EditTaskScreen> createState() => _EditTaskScreenState();
}

class _EditTaskScreenState extends State<EditTaskScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late bool _completed;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.todo.title);
    _completed = widget.todo.completed;
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _saveTask() {
    if (!_formKey.currentState!.validate()) return;

    widget.controller.update(
      widget.todo.id,
      title: _titleController.text,
      completed: _completed,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Task')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  key: const Key('edit-task-field'),
                  controller: _titleController,
                  autofocus: true,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'Task title',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a task title.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                Card(
                  child: SwitchListTile(
                    key: const Key('edit-status-switch'),
                    title: const Text('Completed'),
                    subtitle: const Text('Mark this task as done'),
                    value: _completed,
                    onChanged: (value) {
                      setState(() {
                        _completed = value;
                      });
                    },
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  key: const Key('save-task-button'),
                  onPressed: _saveTask,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text('Save Changes'),
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  key: const Key('cancel-edit-button'),
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text('Cancel'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
