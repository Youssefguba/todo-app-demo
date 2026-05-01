import 'package:hive_flutter/hive_flutter.dart';
import '../../models/category_model.dart';
import '../../../domain/entities/category_entity.dart';

class CategoryLocalDataSource {
  static const _boxName = 'categories';
  late Box<CategoryModel> _box;

  Future<void> init() async {
    _box = await Hive.openBox<CategoryModel>(_boxName);
  }

  List<CategoryEntity> getAll() =>
      _box.values.map((m) => m.toEntity()).toList();

  Future<void> save(CategoryEntity category) async {
    await _box.put(category.id, CategoryModel.fromEntity(category));
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  Stream<List<CategoryEntity>> watchAll() =>
      _box.watch().map((_) => getAll()).distinct();

  List<CategoryEntity> getPendingSync() => _box.values
      .where((m) => m.syncStatus != 0)
      .map((m) => m.toEntity())
      .toList();
}
