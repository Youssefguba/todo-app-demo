import 'package:hive/hive.dart';
import '../../domain/entities/enums.dart';
import '../../domain/entities/category_entity.dart';

part 'category_model.g.dart';

@HiveType(typeId: 1)
class CategoryModel extends HiveObject {
  @HiveField(0) String id;
  @HiveField(1) String name;
  @HiveField(2) int colorValue;
  @HiveField(3) DateTime createdAt;
  @HiveField(4) int syncStatus;

  CategoryModel({
    required this.id,
    required this.name,
    required this.colorValue,
    required this.createdAt,
    required this.syncStatus,
  });

  factory CategoryModel.fromEntity(CategoryEntity e) => CategoryModel(
        id: e.id,
        name: e.name,
        colorValue: e.colorValue,
        createdAt: e.createdAt,
        syncStatus: e.syncStatus.index,
      );

  CategoryEntity toEntity() => CategoryEntity(
        id: id,
        name: name,
        colorValue: colorValue,
        createdAt: createdAt,
        syncStatus: SyncStatus.values[syncStatus],
      );
}
