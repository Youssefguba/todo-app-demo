import '../../entities/category_entity.dart';
import '../../repositories/category_repository.dart';

class GetCategories {
  final CategoryRepository _repository;
  GetCategories(this._repository);

  Stream<List<CategoryEntity>> call() => _repository.watchCategories();
}
