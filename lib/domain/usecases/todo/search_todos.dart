import '../../entities/todo_entity.dart';
import '../../repositories/todo_repository.dart';

class SearchTodos {
  final TodoRepository _repository;
  SearchTodos(this._repository);

  Future<List<TodoEntity>> call(String query, {bool includeArchived = false}) =>
      _repository.searchTodos(query, includeArchived: includeArchived);
}
