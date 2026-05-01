import 'package:equatable/equatable.dart';

class Subtask extends Equatable {
  final String id;
  final String title;
  final bool isCompleted;
  final int order;

  const Subtask({
    required this.id,
    required this.title,
    this.isCompleted = false,
    required this.order,
  });

  Subtask copyWith({String? id, String? title, bool? isCompleted, int? order}) {
    return Subtask(
      id: id ?? this.id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      order: order ?? this.order,
    );
  }

  @override
  List<Object?> get props => [id, title, isCompleted, order];
}
