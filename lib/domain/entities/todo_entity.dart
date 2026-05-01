import 'package:equatable/equatable.dart';
import 'enums.dart';
import 'subtask.dart';
import 'reminder.dart';
import 'recurrence_rule.dart';

class TodoEntity extends Equatable {
  final String id;
  final String title;
  final String? notes;
  final String? categoryId;
  final Priority priority;
  final DateTime? dueDate;
  final bool isCompleted;
  final DateTime? completedAt;
  final List<Subtask> subtasks;
  final List<Reminder> reminders;
  final RecurrenceRule? recurrence;
  final bool isArchived;
  final DateTime createdAt;
  final DateTime updatedAt;
  final SyncStatus syncStatus;

  const TodoEntity({
    required this.id,
    required this.title,
    this.notes,
    this.categoryId,
    this.priority = Priority.none,
    this.dueDate,
    this.isCompleted = false,
    this.completedAt,
    this.subtasks = const [],
    this.reminders = const [],
    this.recurrence,
    this.isArchived = false,
    required this.createdAt,
    required this.updatedAt,
    this.syncStatus = SyncStatus.pendingUpload,
  });

  bool get isOverdue =>
      dueDate != null && dueDate!.isBefore(DateTime.now()) && !isCompleted;

  TodoEntity copyWith({
    String? id,
    String? title,
    Object? notes = _sentinel,
    Object? categoryId = _sentinel,
    Priority? priority,
    Object? dueDate = _sentinel,
    bool? isCompleted,
    Object? completedAt = _sentinel,
    List<Subtask>? subtasks,
    List<Reminder>? reminders,
    Object? recurrence = _sentinel,
    bool? isArchived,
    DateTime? createdAt,
    DateTime? updatedAt,
    SyncStatus? syncStatus,
  }) {
    return TodoEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      notes: notes == _sentinel ? this.notes : notes as String?,
      categoryId: categoryId == _sentinel ? this.categoryId : categoryId as String?,
      priority: priority ?? this.priority,
      dueDate: dueDate == _sentinel ? this.dueDate : dueDate as DateTime?,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt == _sentinel ? this.completedAt : completedAt as DateTime?,
      subtasks: subtasks ?? this.subtasks,
      reminders: reminders ?? this.reminders,
      recurrence: recurrence == _sentinel ? this.recurrence : recurrence as RecurrenceRule?,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }

  @override
  List<Object?> get props => [
        id, title, notes, categoryId, priority, dueDate,
        isCompleted, completedAt, subtasks, reminders,
        recurrence, isArchived, createdAt, updatedAt, syncStatus,
      ];
}

const _sentinel = Object();
