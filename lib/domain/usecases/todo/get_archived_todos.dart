import '../../entities/todo_entity.dart';
import '../../repositories/todo_repository.dart';

class GetArchivedTodos {
  final TodoRepository _repository;
  GetArchivedTodos(this._repository);

  Stream<List<TodoEntity>> call() => _repository.watchArchivedTodos();
}
