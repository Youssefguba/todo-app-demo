import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/di/injection.dart';
import '../../blocs/category/category_cubit.dart';
import '../../blocs/todo/todo_cubit.dart';
import '../../blocs/todo/todo_state.dart';
import '../../widgets/todo_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<TodoCubit>()..init()),
        BlocProvider(create: (_) => getIt<CategoryCubit>()..init()),
      ],
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Todos'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => context.push('/search'),
          ),
          BlocBuilder<TodoCubit, TodoState>(
            builder: (ctx, state) {
              final count = state is TodoLoaded ? state.filter.activeCount : 0;
              return Badge(
                isLabelVisible: count > 0,
                label: Text('$count'),
                child: IconButton(
                  icon: const Icon(Icons.filter_list),
                  onPressed: () => _showFilterSheet(ctx),
                ),
              );
            },
          ),
          PopupMenuButton(
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'archive', child: Text('Archive')),
              const PopupMenuItem(value: 'categories', child: Text('Categories')),
              const PopupMenuItem(value: 'settings', child: Text('Settings')),
            ],
            onSelected: (v) {
              if (v == 'archive') context.push('/archive');
              if (v == 'categories') context.push('/categories');
              if (v == 'settings') context.push('/settings');
            },
          ),
        ],
      ),
      body: Column(
        children: [
          _CategoryBar(),
          Expanded(
            child: BlocBuilder<TodoCubit, TodoState>(
              builder: (ctx, state) {
                if (state is TodoLoading) return const Center(child: CircularProgressIndicator());
                if (state is TodoError) return Center(child: Text(state.message));
                if (state is TodoLoaded) {
                  final todos = state.filtered;
                  if (todos.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check_circle_outline, size: 64, color: Theme.of(ctx).colorScheme.primary.withValues(alpha: 0.3)),
                          const SizedBox(height: 16),
                          Text('No todos here!', style: Theme.of(ctx).textTheme.titleMedium),
                          const SizedBox(height: 8),
                          const Text('Tap + to add your first todo.'),
                        ],
                      ),
                    );
                  }
                  return ListView.builder(
                    itemCount: todos.length,
                    itemBuilder: (_, i) {
                      final todo = todos[i];
                      return TodoCard(
                        todo: todo,
                        onTap: () => ctx.push('/todo/${todo.id}'),
                        onComplete: () => ctx.read<TodoCubit>().complete(todo),
                        onDelete: () => ctx.read<TodoCubit>().delete(todo.id),
                      );
                    },
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/todo/new'),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showFilterSheet(BuildContext ctx) {
    showModalBottomSheet(
      context: ctx,
      builder: (_) => BlocProvider.value(
        value: ctx.read<TodoCubit>(),
        child: _FilterSheet(),
      ),
    );
  }
}

class _CategoryBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CategoryCubit, CategoryState>(
      builder: (ctx, catState) {
        return BlocBuilder<TodoCubit, TodoState>(
          builder: (ctx2, todoState) {
            final selectedId = todoState is TodoLoaded ? todoState.filter.categoryId : null;
            final categories = catState.categories;
            if (categories.isEmpty) return const SizedBox.shrink();

            return SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                children: [
                  _chip(ctx2, null, 'All', selectedId == null),
                  ...categories.map((c) => _chip(ctx2, c.id, c.name, selectedId == c.id)),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _chip(BuildContext ctx, String? id, String label, bool selected) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) {
          final cubit = ctx.read<TodoCubit>();
          if (cubit.state is TodoLoaded) {
            final current = (cubit.state as TodoLoaded).filter;
            cubit.updateFilter(current.copyWith(categoryId: selected ? null : id));
          }
        },
      ),
    );
  }
}

class _FilterSheet extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Sort & Filter', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          BlocBuilder<TodoCubit, TodoState>(
            builder: (ctx, state) {
              if (state is! TodoLoaded) return const SizedBox.shrink();
              final filter = state.filter;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Sort by'),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final opt in SortOption.values)
                        ChoiceChip(
                          label: Text(opt.name),
                          selected: filter.sort == opt,
                          onSelected: (_) => ctx.read<TodoCubit>().updateFilter(filter.copyWith(sort: opt)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  CheckboxListTile(
                    title: const Text('Overdue only'),
                    value: filter.overdueOnly,
                    onChanged: (v) => ctx.read<TodoCubit>().updateFilter(filter.copyWith(overdueOnly: v ?? false)),
                    contentPadding: EdgeInsets.zero,
                  ),
                  const SizedBox(height: 8),
                  FilledButton.tonal(
                    onPressed: () {
                      ctx.read<TodoCubit>().clearFilter();
                      Navigator.pop(ctx);
                    },
                    child: const Text('Clear all filters'),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
