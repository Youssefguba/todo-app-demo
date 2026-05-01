import '../../domain/entities/todo_entity.dart';
import '../../domain/repositories/todo_repository.dart';
import '../datasources/local/todo_local_datasource.dart';

class TodoRepositoryImpl implements TodoRepository {
  final TodoLocalDataSource _local;
  TodoRepositoryImpl(this._local);

  @override
  Future<List<TodoEntity>> getActiveTodos() async => _local.getActive();

  @override
  Future<List<TodoEntity>> getArchivedTodos() async => _local.getArchived();

  @override
  Future<TodoEntity?> getTodoById(String id) async => _local.getById(id);

  @override
  Future<void> saveTodo(TodoEntity todo) => _local.save(todo);

  @override
  Future<void> deleteTodo(String id) => _local.delete(id);

  @override
  Future<List<TodoEntity>> searchTodos(String query, {bool includeArchived = false}) async =>
      _local.search(query, includeArchived: includeArchived);

  @override
  Stream<List<TodoEntity>> watchActiveTodos() => _local.watchActive();

  @override
  Stream<List<TodoEntity>> watchArchivedTodos() => _local.watchArchived();
}
