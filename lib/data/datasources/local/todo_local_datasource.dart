import 'package:hive_flutter/hive_flutter.dart';
import '../../models/todo_model.dart';
import '../../../domain/entities/todo_entity.dart';

class TodoLocalDataSource {
  static const _boxName = 'todos';
  late Box<TodoModel> _box;

  Future<void> init() async {
    _box = await Hive.openBox<TodoModel>(_boxName);
  }

  List<TodoEntity> getActive() => _box.values
      .where((m) => !m.isArchived)
      .map((m) => m.toEntity())
      .toList();

  List<TodoEntity> getArchived() => _box.values
      .where((m) => m.isArchived)
      .map((m) => m.toEntity())
      .toList();

  TodoEntity? getById(String id) => _box.get(id)?.toEntity();

  Future<void> save(TodoEntity todo) async {
    await _box.put(todo.id, TodoModel.fromEntity(todo));
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  List<TodoEntity> search(String query, {bool includeArchived = false}) {
    final q = query.toLowerCase();
    return _box.values
        .where((m) => includeArchived || !m.isArchived)
        .map((m) => m.toEntity())
        .where((t) =>
            t.title.toLowerCase().contains(q) ||
            (t.notes?.toLowerCase().contains(q) ?? false) ||
            t.subtasks.any((s) => s.title.toLowerCase().contains(q)))
        .toList();
  }

  Stream<List<TodoEntity>> watchActive() =>
      _box.watch().map((_) => getActive()).distinct();

  Stream<List<TodoEntity>> watchArchived() =>
      _box.watch().map((_) => getArchived()).distinct();

  List<TodoEntity> getPendingSync() => _box.values
      .where((m) => m.syncStatus != 0) // 0 = synced
      .map((m) => m.toEntity())
      .toList();
}
