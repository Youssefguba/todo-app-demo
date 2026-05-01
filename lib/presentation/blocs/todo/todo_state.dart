import 'package:equatable/equatable.dart';
import '../../../domain/entities/todo_entity.dart';
import '../../../domain/entities/enums.dart';

enum SortOption { dueDate, priority, createdAt, alphabetical }

class FilterOptions extends Equatable {
  final String? categoryId;
  final Set<Priority> priorities;
  final bool overdueOnly;
  final SortOption sort;
  final bool sortAscending;

  const FilterOptions({
    this.categoryId,
    this.priorities = const {},
    this.overdueOnly = false,
    this.sort = SortOption.createdAt,
    this.sortAscending = false,
  });

  int get activeCount =>
      (categoryId != null ? 1 : 0) +
      (priorities.isNotEmpty ? 1 : 0) +
      (overdueOnly ? 1 : 0);

  FilterOptions copyWith({
    Object? categoryId = _sentinel,
    Set<Priority>? priorities,
    bool? overdueOnly,
    SortOption? sort,
    bool? sortAscending,
  }) {
    return FilterOptions(
      categoryId: categoryId == _sentinel ? this.categoryId : categoryId as String?,
      priorities: priorities ?? this.priorities,
      overdueOnly: overdueOnly ?? this.overdueOnly,
      sort: sort ?? this.sort,
      sortAscending: sortAscending ?? this.sortAscending,
    );
  }

  @override
  List<Object?> get props => [categoryId, priorities, overdueOnly, sort, sortAscending];
}

const _sentinel = Object();

abstract class TodoState extends Equatable {
  const TodoState();
  @override
  List<Object?> get props => [];
}

class TodoInitial extends TodoState {}

class TodoLoading extends TodoState {}

class TodoLoaded extends TodoState {
  final List<TodoEntity> todos;
  final FilterOptions filter;

  const TodoLoaded({required this.todos, required this.filter});

  List<TodoEntity> get filtered {
    var result = todos.where((t) {
      if (filter.categoryId != null && t.categoryId != filter.categoryId) return false;
      if (filter.priorities.isNotEmpty && !filter.priorities.contains(t.priority)) return false;
      if (filter.overdueOnly && !t.isOverdue) return false;
      return true;
    }).toList();

    result.sort((a, b) {
      int cmp;
      switch (filter.sort) {
        case SortOption.dueDate:
          cmp = (a.dueDate ?? DateTime(9999)).compareTo(b.dueDate ?? DateTime(9999));
          break;
        case SortOption.priority:
          cmp = b.priority.index.compareTo(a.priority.index);
          break;
        case SortOption.createdAt:
          cmp = b.createdAt.compareTo(a.createdAt);
          break;
        case SortOption.alphabetical:
          cmp = a.title.toLowerCase().compareTo(b.title.toLowerCase());
          break;
      }
      return filter.sortAscending ? cmp : -cmp;
    });
    return result;
  }

  @override
  List<Object?> get props => [todos, filter];
}

class TodoError extends TodoState {
  final String message;
  const TodoError(this.message);
  @override
  List<Object?> get props => [message];
}
