import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../core/di/injection.dart';
import '../../../domain/entities/enums.dart';
import '../../../domain/entities/todo_entity.dart';
import '../../../domain/usecases/todo/get_archived_todos.dart';
import '../../../domain/usecases/todo/save_todo.dart';
import '../../../domain/usecases/todo/delete_todo.dart';

class _ArchiveCubit extends Cubit<List<TodoEntity>> {
  final GetArchivedTodos _get;
  final SaveTodo _save;
  final DeleteTodo _delete;

  _ArchiveCubit(this._get, this._save, this._delete) : super([]);

  void init() {
    _get().listen((todos) => emit(todos));
  }

  Future<void> restore(TodoEntity todo) => _save(
        todo.copyWith(isCompleted: false, isArchived: false, completedAt: null, updatedAt: DateTime.now(), syncStatus: SyncStatus.pendingUpload),
      );

  Future<void> delete(String id) => _delete(id);

  Future<void> clearAll(List<TodoEntity> todos) async {
    for (final t in todos) {
      await _delete(t.id);
    }
  }
}

class ArchiveScreen extends StatelessWidget {
  const ArchiveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => _ArchiveCubit(getIt(), getIt(), getIt())..init(),
      child: const _ArchiveView(),
    );
  }
}

class _ArchiveView extends StatelessWidget {
  const _ArchiveView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Archive'),
        actions: [
          BlocBuilder<_ArchiveCubit, List<TodoEntity>>(
            builder: (ctx, todos) => todos.isEmpty
                ? const SizedBox.shrink()
                : IconButton(
                    icon: const Icon(Icons.delete_sweep),
                    tooltip: 'Clear archive',
                    onPressed: () => _confirmClearAll(ctx, todos),
                  ),
          ),
        ],
      ),
      body: BlocBuilder<_ArchiveCubit, List<TodoEntity>>(
        builder: (ctx, todos) {
          if (todos.isEmpty) {
            return const Center(child: Text('No archived todos.'));
          }
          final sorted = [...todos]..sort((a, b) => (b.completedAt ?? b.updatedAt).compareTo(a.completedAt ?? a.updatedAt));
          return ListView.builder(
            itemCount: sorted.length,
            itemBuilder: (_, i) {
              final t = sorted[i];
              return ListTile(
                title: Text(t.title, style: const TextStyle(decoration: TextDecoration.lineThrough)),
                subtitle: t.completedAt != null
                    ? Text('Completed ${DateFormat('MMM d, yyyy').format(t.completedAt!)}')
                    : null,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.restore),
                      tooltip: 'Restore',
                      onPressed: () => ctx.read<_ArchiveCubit>().restore(t),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      tooltip: 'Delete permanently',
                      onPressed: () => _confirmDelete(ctx, t),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _confirmDelete(BuildContext ctx, TodoEntity todo) {
    showDialog(
      context: ctx,
      builder: (dCtx) => AlertDialog(
        title: const Text('Delete permanently?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dCtx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              ctx.read<_ArchiveCubit>().delete(todo.id);
              Navigator.pop(dCtx);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _confirmClearAll(BuildContext ctx, List<TodoEntity> todos) {
    showDialog(
      context: ctx,
      builder: (dCtx) => AlertDialog(
        title: const Text('Clear archive?'),
        content: const Text('All archived todos will be permanently deleted.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dCtx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              ctx.read<_ArchiveCubit>().clearAll(todos);
              Navigator.pop(dCtx);
            },
            child: const Text('Clear all'),
          ),
        ],
      ),
    );
  }
}
