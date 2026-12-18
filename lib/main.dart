import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/todo_store.dart';
import 'state/todo_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final preferences = await SharedPreferences.getInstance();
  final controller = await TodoController.load(
    SharedPreferencesTodoStore(preferences),
  );

  runApp(TodoApp(controller: controller));
}
