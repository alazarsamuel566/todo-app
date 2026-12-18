import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/todo_store.dart';
import 'state/todo_controller.dart';

Future<void> main() async {
  usePathUrlStrategy();
  WidgetsFlutterBinding.ensureInitialized();

  final preferences = await SharedPreferences.getInstance();
  final controller = await TodoController.load(
    SharedPreferencesTodoStore(preferences),
  );

  runApp(TodoApp(controller: controller));
}
