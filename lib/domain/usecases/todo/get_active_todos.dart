import '../../entities/todo_entity.dart';
import '../../repositories/todo_repository.dart';

class GetActiveTodos {
  final TodoRepository _repository;
  GetActiveTodos(this._repository);

  Stream<List<TodoEntity>> call() => _repository.watchActiveTodos();
}
