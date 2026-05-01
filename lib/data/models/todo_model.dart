import 'package:hive/hive.dart';
import '../../domain/entities/enums.dart';
import '../../domain/entities/todo_entity.dart';
import '../../domain/entities/subtask.dart';
import '../../domain/entities/reminder.dart';
import '../../domain/entities/recurrence_rule.dart';

part 'todo_model.g.dart';

@HiveType(typeId: 0)
class TodoModel extends HiveObject {
  @HiveField(0) String id;
  @HiveField(1) String title;
  @HiveField(2) String? notes;
  @HiveField(3) String? categoryId;
  @HiveField(4) int priority;
  @HiveField(5) DateTime? dueDate;
  @HiveField(6) bool isCompleted;
  @HiveField(7) DateTime? completedAt;
  @HiveField(8) List<Map> subtasks;
  @HiveField(9) List<Map> reminders;
  @HiveField(10) Map? recurrence;
  @HiveField(11) bool isArchived;
  @HiveField(12) DateTime createdAt;
  @HiveField(13) DateTime updatedAt;
  @HiveField(14) int syncStatus;

  TodoModel({
    required this.id,
    required this.title,
    this.notes,
    this.categoryId,
    required this.priority,
    this.dueDate,
    required this.isCompleted,
    this.completedAt,
    required this.subtasks,
    required this.reminders,
    this.recurrence,
    required this.isArchived,
    required this.createdAt,
    required this.updatedAt,
    required this.syncStatus,
  });

  factory TodoModel.fromEntity(TodoEntity e) => TodoModel(
        id: e.id,
        title: e.title,
        notes: e.notes,
        categoryId: e.categoryId,
        priority: e.priority.index,
        dueDate: e.dueDate,
        isCompleted: e.isCompleted,
        completedAt: e.completedAt,
        subtasks: e.subtasks
            .map((s) => {'id': s.id, 'title': s.title, 'isCompleted': s.isCompleted, 'order': s.order})
            .toList(),
        reminders: e.reminders
            .map((r) => {'id': r.id, 'scheduledAt': r.scheduledAt.millisecondsSinceEpoch, 'isSnoozed': r.isSnoozed})
            .toList(),
        recurrence: e.recurrence == null
            ? null
            : {
                'type': e.recurrence!.type.index,
                'interval': e.recurrence!.interval,
                'weekdays': e.recurrence!.weekdays,
              },
        isArchived: e.isArchived,
        createdAt: e.createdAt,
        updatedAt: e.updatedAt,
        syncStatus: e.syncStatus.index,
      );

  TodoEntity toEntity() => TodoEntity(
        id: id,
        title: title,
        notes: notes,
        categoryId: categoryId,
        priority: Priority.values[priority],
        dueDate: dueDate,
        isCompleted: isCompleted,
        completedAt: completedAt,
        subtasks: subtasks
            .map((s) => Subtask(
                  id: s['id'] as String,
                  title: s['title'] as String,
                  isCompleted: s['isCompleted'] as bool,
                  order: s['order'] as int,
                ))
            .toList(),
        reminders: reminders
            .map((r) => Reminder(
                  id: r['id'] as String,
                  scheduledAt: DateTime.fromMillisecondsSinceEpoch(r['scheduledAt'] as int),
                  isSnoozed: r['isSnoozed'] as bool,
                ))
            .toList(),
        recurrence: recurrence == null
            ? null
            : RecurrenceRule(
                type: RecurrenceType.values[recurrence!['type'] as int],
                interval: recurrence!['interval'] as int,
                weekdays: (recurrence!['weekdays'] as List?)?.cast<int>(),
              ),
        isArchived: isArchived,
        createdAt: createdAt,
        updatedAt: updatedAt,
        syncStatus: SyncStatus.values[syncStatus],
      );
}
