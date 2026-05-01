import '../../repositories/category_repository.dart';
import '../../repositories/todo_repository.dart';
import '../../entities/enums.dart';

class DeleteCategory {
  final CategoryRepository _categoryRepository;
  final TodoRepository _todoRepository;

  DeleteCategory(this._categoryRepository, this._todoRepository);

  Future<void> call(String categoryId) async {
    final todos = await _todoRepository.getActiveTodos();
    for (final todo in todos.where((t) => t.categoryId == categoryId)) {
      await _todoRepository.saveTodo(
        todo.copyWith(categoryId: null, updatedAt: DateTime.now(), syncStatus: SyncStatus.pendingUpload),
      );
    }
    await _categoryRepository.deleteCategory(categoryId);
  }
}
