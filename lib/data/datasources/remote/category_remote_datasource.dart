import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../domain/entities/enums.dart';
import '../../../domain/entities/category_entity.dart';

class CategoryRemoteDataSource {
  final FirebaseFirestore _firestore;
  CategoryRemoteDataSource(this._firestore);

  CollectionReference<Map<String, dynamic>> _collection(String uid) =>
      _firestore.collection('users').doc(uid).collection('categories');

  Future<void> upsert(String uid, CategoryEntity category) async {
    await _collection(uid).doc(category.id).set({
      'name': category.name,
      'colorValue': category.colorValue,
      'createdAt': category.createdAt.millisecondsSinceEpoch,
      'syncStatus': SyncStatus.synced.index,
    });
  }

  Future<void> delete(String uid, String id) async {
    await _collection(uid).doc(id).delete();
  }

  Future<List<CategoryEntity>> fetchAll(String uid) async {
    final snapshot = await _collection(uid).get();
    return snapshot.docs.map((d) {
      final m = d.data();
      return CategoryEntity(
        id: d.id,
        name: m['name'] as String,
        colorValue: m['colorValue'] as int,
        createdAt: DateTime.fromMillisecondsSinceEpoch(m['createdAt'] as int),
        syncStatus: SyncStatus.synced,
      );
    }).toList();
  }
}
