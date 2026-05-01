import 'package:go_router/go_router.dart';
import '../../presentation/screens/home/home_screen.dart';
import '../../presentation/screens/todo_detail/todo_detail_screen.dart';
import '../../presentation/screens/archive/archive_screen.dart';
import '../../presentation/screens/search/search_screen.dart';
import '../../presentation/screens/categories/categories_screen.dart';
import '../../presentation/screens/settings/settings_screen.dart';

final appRouter = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (ctx, _) => const HomeScreen()),
    GoRoute(
      path: '/todo/new',
      builder: (ctx, _) => const TodoDetailScreen(todoId: null),
    ),
    GoRoute(
      path: '/todo/:id',
      builder: (ctx, state) => TodoDetailScreen(todoId: state.pathParameters['id']),
    ),
    GoRoute(path: '/archive', builder: (ctx, _) => const ArchiveScreen()),
    GoRoute(path: '/search', builder: (ctx, _) => const SearchScreen()),
    GoRoute(path: '/categories', builder: (ctx, _) => const CategoriesScreen()),
    GoRoute(path: '/settings', builder: (ctx, _) => const SettingsScreen()),
  ],
);
