import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../domain/entities/enums.dart';
import '../../../domain/entities/todo_entity.dart';
import '../../../domain/entities/subtask.dart';
import '../../../domain/entities/reminder.dart';
import '../../../domain/entities/recurrence_rule.dart';

class TodoRemoteDataSource {
  final FirebaseFirestore _firestore;
  TodoRemoteDataSource(this._firestore);

  CollectionReference<Map<String, dynamic>> _collection(String uid) =>
      _firestore.collection('users').doc(uid).collection('todos');

  Future<void> upsert(String uid, TodoEntity todo) async {
    await _collection(uid).doc(todo.id).set(_toMap(todo));
  }

  Future<void> delete(String uid, String id) async {
    await _collection(uid).doc(id).delete();
  }

  Future<List<TodoEntity>> fetchAll(String uid) async {
    final snapshot = await _collection(uid).get();
    return snapshot.docs.map((d) => _fromMap(d.id, d.data())).toList();
  }

  Map<String, dynamic> _toMap(TodoEntity e) => {
        'title': e.title,
        'notes': e.notes,
        'categoryId': e.categoryId,
        'priority': e.priority.index,
        'dueDate': e.dueDate?.millisecondsSinceEpoch,
        'isCompleted': e.isCompleted,
        'completedAt': e.completedAt?.millisecondsSinceEpoch,
        'subtasks': e.subtasks.map((s) => {'id': s.id, 'title': s.title, 'isCompleted': s.isCompleted, 'order': s.order}).toList(),
        'reminders': e.reminders.map((r) => {'id': r.id, 'scheduledAt': r.scheduledAt.millisecondsSinceEpoch, 'isSnoozed': r.isSnoozed}).toList(),
        'recurrence': e.recurrence == null ? null : {'type': e.recurrence!.type.index, 'interval': e.recurrence!.interval, 'weekdays': e.recurrence!.weekdays},
        'isArchived': e.isArchived,
        'createdAt': e.createdAt.millisecondsSinceEpoch,
        'updatedAt': e.updatedAt.millisecondsSinceEpoch,
        'syncStatus': SyncStatus.synced.index,
      };

  TodoEntity _fromMap(String id, Map<String, dynamic> m) => TodoEntity(
        id: id,
        title: m['title'] as String,
        notes: m['notes'] as String?,
        categoryId: m['categoryId'] as String?,
        priority: Priority.values[m['priority'] as int],
        dueDate: m['dueDate'] != null ? DateTime.fromMillisecondsSinceEpoch(m['dueDate'] as int) : null,
        isCompleted: m['isCompleted'] as bool,
        completedAt: m['completedAt'] != null ? DateTime.fromMillisecondsSinceEpoch(m['completedAt'] as int) : null,
        subtasks: (m['subtasks'] as List<dynamic>? ?? [])
            .map((s) => Subtask(id: s['id'], title: s['title'], isCompleted: s['isCompleted'], order: s['order']))
            .toList(),
        reminders: (m['reminders'] as List<dynamic>? ?? [])
            .map((r) => Reminder(id: r['id'], scheduledAt: DateTime.fromMillisecondsSinceEpoch(r['scheduledAt']), isSnoozed: r['isSnoozed']))
            .toList(),
        recurrence: m['recurrence'] == null
            ? null
            : RecurrenceRule(
                type: RecurrenceType.values[m['recurrence']['type'] as int],
                interval: m['recurrence']['interval'] as int,
                weekdays: (m['recurrence']['weekdays'] as List?)?.cast<int>(),
              ),
        isArchived: m['isArchived'] as bool,
        createdAt: DateTime.fromMillisecondsSinceEpoch(m['createdAt'] as int),
        updatedAt: DateTime.fromMillisecondsSinceEpoch(m['updatedAt'] as int),
        syncStatus: SyncStatus.synced,
      );
}
