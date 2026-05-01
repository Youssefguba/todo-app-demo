import 'package:equatable/equatable.dart';

class Reminder extends Equatable {
  final String id;
  final DateTime scheduledAt;
  final bool isSnoozed;

  const Reminder({
    required this.id,
    required this.scheduledAt,
    this.isSnoozed = false,
  });

  Reminder copyWith({String? id, DateTime? scheduledAt, bool? isSnoozed}) {
    return Reminder(
      id: id ?? this.id,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      isSnoozed: isSnoozed ?? this.isSnoozed,
    );
  }

  @override
  List<Object?> get props => [id, scheduledAt, isSnoozed];
}
