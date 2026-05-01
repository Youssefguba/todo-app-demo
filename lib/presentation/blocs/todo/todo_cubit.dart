import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/todo_entity.dart';
import '../../../domain/usecases/todo/get_active_todos.dart';
import '../../../domain/usecases/todo/save_todo.dart';
import '../../../domain/usecases/todo/delete_todo.dart';
import '../../../domain/usecases/todo/complete_todo.dart';
import 'todo_state.dart';

class TodoCubit extends Cubit<TodoState> {
  final GetActiveTodos _getActive;
  final SaveTodo _saveTodo;
  final DeleteTodo _deleteTodo;
  final CompleteTodo _completeTodo;

  StreamSubscription<List<TodoEntity>>? _sub;

  TodoCubit(this._getActive, this._saveTodo, this._deleteTodo, this._completeTodo)
      : super(TodoInitial());

  void init() {
    emit(TodoLoading());
    _sub = _getActive().listen(
      (todos) {
        final current = state is TodoLoaded ? (state as TodoLoaded).filter : const FilterOptions();
        emit(TodoLoaded(todos: todos, filter: current));
      },
      onError: (e) => emit(TodoError(e.toString())),
    );
  }

  Future<void> save(TodoEntity todo) async {
    try {
      await _saveTodo(todo);
    } catch (e) {
      emit(TodoError(e.toString()));
    }
  }

  Future<void> complete(TodoEntity todo) async {
    try {
      await _completeTodo(todo);
    } catch (e) {
      emit(TodoError(e.toString()));
    }
  }

  Future<void> delete(String id) async {
    try {
      await _deleteTodo(id);
    } catch (e) {
      emit(TodoError(e.toString()));
    }
  }

  void updateFilter(FilterOptions filter) {
    if (state is TodoLoaded) {
      emit(TodoLoaded(todos: (state as TodoLoaded).todos, filter: filter));
    }
  }

  void clearFilter() {
    if (state is TodoLoaded) {
      emit(TodoLoaded(todos: (state as TodoLoaded).todos, filter: const FilterOptions()));
    }
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
