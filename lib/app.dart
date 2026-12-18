import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'screens/home_screen.dart';
import 'screens/todo_detail_screen.dart';
import 'state/todo_controller.dart';

class TodoApp extends StatefulWidget {
  const TodoApp({
    super.key,
    required this.controller,
    this.initialLocation = '/',
  });

  final TodoController controller;
  final String initialLocation;

  @override
  State<TodoApp> createState() => _TodoAppState();
}

class _TodoAppState extends State<TodoApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = GoRouter(
      initialLocation: widget.initialLocation,
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) =>
              HomeScreen(controller: widget.controller),
          routes: [
            GoRoute(
              path: 'todo/new',
              builder: (context, state) =>
                  TodoDetailScreen(controller: widget.controller),
            ),
            GoRoute(
              path: 'todo/:id',
              builder: (context, state) => TodoDetailScreen(
                controller: widget.controller,
                todoId: state.pathParameters['id'],
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'My To-Do List',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
        ),
        useMaterial3: true,
      ),
      routerConfig: _router,
    );
  }
}
