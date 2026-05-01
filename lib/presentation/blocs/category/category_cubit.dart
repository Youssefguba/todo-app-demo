import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/category_entity.dart';
import '../../../domain/usecases/category/get_categories.dart';
import '../../../domain/usecases/category/save_category.dart';
import '../../../domain/usecases/category/delete_category.dart';

class CategoryState extends Equatable {
  final List<CategoryEntity> categories;
  final bool isLoading;
  const CategoryState({this.categories = const [], this.isLoading = false});
  @override
  List<Object?> get props => [categories, isLoading];
}

class CategoryCubit extends Cubit<CategoryState> {
  final GetCategories _get;
  final SaveCategory _save;
  final DeleteCategory _delete;
  StreamSubscription<List<CategoryEntity>>? _sub;

  CategoryCubit(this._get, this._save, this._delete) : super(const CategoryState());

  void init() {
    _sub = _get().listen((cats) => emit(CategoryState(categories: cats)));
  }

  Future<void> save(CategoryEntity category) => _save(category);
  Future<void> delete(String id) => _delete(id);

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
