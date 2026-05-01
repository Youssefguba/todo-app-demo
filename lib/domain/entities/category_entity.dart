import 'package:equatable/equatable.dart';
import 'enums.dart';

class CategoryEntity extends Equatable {
  final String id;
  final String name;
  final int colorValue;
  final DateTime createdAt;
  final SyncStatus syncStatus;

  const CategoryEntity({
    required this.id,
    required this.name,
    required this.colorValue,
    required this.createdAt,
    this.syncStatus = SyncStatus.pendingUpload,
  });

  CategoryEntity copyWith({
    String? id,
    String? name,
    int? colorValue,
    DateTime? createdAt,
    SyncStatus? syncStatus,
  }) {
    return CategoryEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      colorValue: colorValue ?? this.colorValue,
      createdAt: createdAt ?? this.createdAt,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }

  @override
  List<Object?> get props => [id, name, colorValue, createdAt, syncStatus];
}
