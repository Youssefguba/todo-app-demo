import '../../entities/todo_entity.dart';
import '../../repositories/todo_repository.dart';

class SaveTodo {
  final TodoRepository _repository;
  SaveTodo(this._repository);

  Future<void> call(TodoEntity todo) => _repository.saveTodo(todo);
}
