import '../../entities/category_entity.dart';
import '../../repositories/category_repository.dart';

class SaveCategory {
  final CategoryRepository _repository;
  SaveCategory(this._repository);

  Future<void> call(CategoryEntity category) => _repository.saveCategory(category);
}
