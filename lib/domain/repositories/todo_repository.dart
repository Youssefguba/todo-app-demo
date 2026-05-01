import '../entities/todo_entity.dart';

abstract class TodoRepository {
  Future<List<TodoEntity>> getActiveTodos();
  Future<List<TodoEntity>> getArchivedTodos();
  Future<TodoEntity?> getTodoById(String id);
  Future<void> saveTodo(TodoEntity todo);
  Future<void> deleteTodo(String id);
  Future<List<TodoEntity>> searchTodos(String query, {bool includeArchived = false});
  Stream<List<TodoEntity>> watchActiveTodos();
  Stream<List<TodoEntity>> watchArchivedTodos();
}
