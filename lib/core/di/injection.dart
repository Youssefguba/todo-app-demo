import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';

import '../../data/datasources/local/category_local_datasource.dart';
import '../../data/datasources/local/todo_local_datasource.dart';
import '../../data/datasources/remote/category_remote_datasource.dart';
import '../../data/datasources/remote/sync_service.dart';
import '../../data/datasources/remote/todo_remote_datasource.dart';
import '../../data/repositories/category_repository_impl.dart';
import '../../data/repositories/todo_repository_impl.dart';
import '../../domain/repositories/category_repository.dart';
import '../../domain/repositories/todo_repository.dart';
import '../../domain/usecases/category/delete_category.dart';
import '../../domain/usecases/category/get_categories.dart';
import '../../domain/usecases/category/save_category.dart';
import '../../domain/usecases/todo/complete_todo.dart';
import '../../domain/usecases/todo/delete_todo.dart';
import '../../domain/usecases/todo/get_active_todos.dart';
import '../../domain/usecases/todo/get_archived_todos.dart';
import '../../domain/usecases/todo/save_todo.dart';
import '../../domain/usecases/todo/search_todos.dart';
import '../../presentation/blocs/category/category_cubit.dart';
import '../../presentation/blocs/search/search_cubit.dart';
import '../../presentation/blocs/settings/settings_cubit.dart';
import '../../presentation/blocs/todo/todo_cubit.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies() async {
  // Firebase
  getIt.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  getIt.registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance);

  // Local data sources
  final todoLocal = TodoLocalDataSource();
  await todoLocal.init();
  final categoryLocal = CategoryLocalDataSource();
  await categoryLocal.init();
  getIt.registerSingleton<TodoLocalDataSource>(todoLocal);
  getIt.registerSingleton<CategoryLocalDataSource>(categoryLocal);

  // Remote data sources
  getIt.registerLazySingleton<TodoRemoteDataSource>(
      () => TodoRemoteDataSource(getIt()));
  getIt.registerLazySingleton<CategoryRemoteDataSource>(
      () => CategoryRemoteDataSource(getIt()));

  // Sync service
  getIt.registerLazySingleton<SyncService>(() => SyncService(
        getIt<FirebaseAuth>(),
        getIt<TodoLocalDataSource>(),
        getIt<CategoryLocalDataSource>(),
        getIt<TodoRemoteDataSource>(),
        getIt<CategoryRemoteDataSource>(),
      ));

  // Repositories
  getIt.registerLazySingleton<TodoRepository>(
      () => TodoRepositoryImpl(getIt()));
  getIt.registerLazySingleton<CategoryRepository>(
      () => CategoryRepositoryImpl(getIt()));

  // Use cases
  getIt.registerLazySingleton(() => GetActiveTodos(getIt()));
  getIt.registerLazySingleton(() => GetArchivedTodos(getIt()));
  getIt.registerLazySingleton(() => SaveTodo(getIt()));
  getIt.registerLazySingleton(() => DeleteTodo(getIt()));
  getIt.registerLazySingleton(() => CompleteTodo(getIt()));
  getIt.registerLazySingleton(() => SearchTodos(getIt()));
  getIt.registerLazySingleton(() => GetCategories(getIt()));
  getIt.registerLazySingleton(() => SaveCategory(getIt()));
  getIt.registerLazySingleton(() => DeleteCategory(getIt(), getIt()));

  // Cubits (factory — new instance per screen)
  getIt.registerFactory(() => TodoCubit(getIt(), getIt(), getIt(), getIt()));
  getIt.registerFactory(() => CategoryCubit(getIt(), getIt(), getIt()));
  getIt.registerFactory(() => SearchCubit(getIt()));
  getIt.registerLazySingleton(() => SettingsCubit());
}
