import 'package:todo_app/data/todo_store.dart';
import 'package:todo_app/models/todo.dart';

/// In-memory store used by tests, including a record of every save snapshot.
class MemoryTodoStore implements TodoStore {
  MemoryTodoStore({List<Todo> initial = const []}) : _tasks = List.of(initial);

  List<Todo> _tasks;
  final List<List<Todo>> saves = [];

  @override
  Future<List<Todo>> load() async => List.of(_tasks);

  @override
  Future<void> save(List<Todo> todos) async {
    saves.add(List.of(todos));
    _tasks = List.of(todos);
  }
}
