import 'package:equatable/equatable.dart';
import 'enums.dart';

class RecurrenceRule extends Equatable {
  final RecurrenceType type;
  final int interval;
  final List<int>? weekdays;

  const RecurrenceRule({
    required this.type,
    this.interval = 1,
    this.weekdays,
  });

  RecurrenceRule copyWith({RecurrenceType? type, int? interval, List<int>? weekdays}) {
    return RecurrenceRule(
      type: type ?? this.type,
      interval: interval ?? this.interval,
      weekdays: weekdays ?? this.weekdays,
    );
  }

  @override
  List<Object?> get props => [type, interval, weekdays];
}
