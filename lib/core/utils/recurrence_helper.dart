import 'package:uuid/uuid.dart';
import '../../domain/entities/enums.dart';
import '../../domain/entities/todo_entity.dart';

class RecurrenceHelper {
  static final _uuid = Uuid();

  static TodoEntity? nextOccurrence(TodoEntity source) {
    final rule = source.recurrence;
    if (rule == null) return null;

    final base = source.dueDate ?? source.createdAt;
    DateTime next;

    switch (rule.type) {
      case RecurrenceType.daily:
        next = base.add(Duration(days: rule.interval));
        break;
      case RecurrenceType.weekly:
        if (rule.weekdays != null && rule.weekdays!.isNotEmpty) {
          next = _nextWeekday(base, rule.weekdays!);
        } else {
          next = base.add(Duration(days: 7 * rule.interval));
        }
        break;
      case RecurrenceType.monthly:
        next = DateTime(base.year, base.month + rule.interval, base.day,
            base.hour, base.minute);
        break;
      case RecurrenceType.custom:
        next = base.add(Duration(days: rule.interval));
        break;
    }

    final now = DateTime.now();
    return source.copyWith(
      id: _uuid.v4(),
      isCompleted: false,
      isArchived: false,
      completedAt: null,
      dueDate: next,
      createdAt: now,
      updatedAt: now,
      syncStatus: SyncStatus.pendingUpload,
      subtasks: source.subtasks.map((s) => s.copyWith(isCompleted: false)).toList(),
    );
  }

  static DateTime _nextWeekday(DateTime from, List<int> weekdays) {
    var candidate = from.add(const Duration(days: 1));
    for (var i = 0; i < 7; i++) {
      if (weekdays.contains(candidate.weekday)) return candidate;
      candidate = candidate.add(const Duration(days: 1));
    }
    return from.add(const Duration(days: 7));
  }
}
