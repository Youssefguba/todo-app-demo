import '../../domain/entities/category_entity.dart';
import '../../domain/repositories/category_repository.dart';
import '../datasources/local/category_local_datasource.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  final CategoryLocalDataSource _local;
  CategoryRepositoryImpl(this._local);

  @override
  Future<List<CategoryEntity>> getCategories() async => _local.getAll();

  @override
  Future<void> saveCategory(CategoryEntity category) => _local.save(category);

  @override
  Future<void> deleteCategory(String id) => _local.delete(id);

  @override
  Stream<List<CategoryEntity>> watchCategories() => _local.watchAll();
}
