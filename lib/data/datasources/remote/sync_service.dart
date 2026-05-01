import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../domain/entities/enums.dart';
import '../local/todo_local_datasource.dart';
import '../local/category_local_datasource.dart';
import 'todo_remote_datasource.dart';
import 'category_remote_datasource.dart';

class SyncService {
  final FirebaseAuth _auth;
  final TodoLocalDataSource _todoLocal;
  final CategoryLocalDataSource _categoryLocal;
  final TodoRemoteDataSource _todoRemote;
  final CategoryRemoteDataSource _categoryRemote;

  Timer? _periodicTimer;

  SyncService(
    this._auth,
    this._todoLocal,
    this._categoryLocal,
    this._todoRemote,
    this._categoryRemote,
  );

  String? get _uid => _auth.currentUser?.uid;

  void startPeriodicSync() {
    _periodicTimer?.cancel();
    _periodicTimer = Timer.periodic(const Duration(minutes: 15), (_) => sync());
  }

  void stopPeriodicSync() => _periodicTimer?.cancel();

  Future<void> sync() async {
    final uid = _uid;
    if (uid == null) return;
    try {
      await _pushTodos(uid);
      await _pullTodos(uid);
      await _pushCategories(uid);
      await _pullCategories(uid);
    } catch (_) {
      // Sync errors are non-fatal; will retry on next trigger.
    }
  }

  Future<void> _pushTodos(String uid) async {
    final pending = _todoLocal.getPendingSync();
    for (final todo in pending) {
      if (todo.syncStatus == SyncStatus.pendingDelete) {
        await _todoRemote.delete(uid, todo.id);
        await _todoLocal.delete(todo.id);
      } else {
        await _todoRemote.upsert(uid, todo);
        await _todoLocal.save(todo.copyWith(syncStatus: SyncStatus.synced));
      }
    }
  }

  Future<void> _pullTodos(String uid) async {
    final remote = await _todoRemote.fetchAll(uid);
    for (final remoteTodo in remote) {
      final local = _todoLocal.getById(remoteTodo.id);
      if (local == null || remoteTodo.updatedAt.isAfter(local.updatedAt)) {
        await _todoLocal.save(remoteTodo);
      }
    }
  }

  Future<void> _pushCategories(String uid) async {
    final pending = _categoryLocal.getPendingSync();
    for (final cat in pending) {
      if (cat.syncStatus == SyncStatus.pendingDelete) {
        await _categoryRemote.delete(uid, cat.id);
        await _categoryLocal.delete(cat.id);
      } else {
        await _categoryRemote.upsert(uid, cat);
        await _categoryLocal.save(cat.copyWith(syncStatus: SyncStatus.synced));
      }
    }
  }

  Future<void> _pullCategories(String uid) async {
    final remote = await _categoryRemote.fetchAll(uid);
    final local = _categoryLocal.getAll();
    final localIds = local.map((c) => c.id).toSet();
    for (final remoteCat in remote) {
      if (!localIds.contains(remoteCat.id)) {
        await _categoryLocal.save(remoteCat);
      }
    }
  }
}
