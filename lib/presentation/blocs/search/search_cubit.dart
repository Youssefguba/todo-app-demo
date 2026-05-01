import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/todo_entity.dart';
import '../../../domain/usecases/todo/search_todos.dart';

class SearchState extends Equatable {
  final String query;
  final List<TodoEntity> results;
  final bool includeArchived;
  const SearchState({this.query = '', this.results = const [], this.includeArchived = false});
  @override
  List<Object?> get props => [query, results, includeArchived];
}

class SearchCubit extends Cubit<SearchState> {
  final SearchTodos _search;
  Timer? _debounce;

  SearchCubit(this._search) : super(const SearchState());

  void onQueryChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () => _run(query));
  }

  void toggleArchived() {
    final s = state;
    emit(SearchState(query: s.query, results: s.results, includeArchived: !s.includeArchived));
    _run(s.query);
  }

  Future<void> _run(String query) async {
    final results = await _search(query, includeArchived: state.includeArchived);
    emit(SearchState(query: query, results: results, includeArchived: state.includeArchived));
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
