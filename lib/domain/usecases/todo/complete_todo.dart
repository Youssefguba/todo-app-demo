import '../../entities/enums.dart';
import '../../entities/todo_entity.dart';
import '../../repositories/todo_repository.dart';
import '../../../core/utils/recurrence_helper.dart';

class CompleteTodo {
  final TodoRepository _repository;
  CompleteTodo(this._repository);

  Future<void> call(TodoEntity todo) async {
    final completed = todo.copyWith(
      isCompleted: true,
      isArchived: true,
      completedAt: DateTime.now(),
      updatedAt: DateTime.now(),
      syncStatus: SyncStatus.pendingUpload,
    );
    await _repository.saveTodo(completed);

    if (todo.recurrence != null) {
      final next = RecurrenceHelper.nextOccurrence(todo);
      if (next != null) await _repository.saveTodo(next);
    }
  }
}
