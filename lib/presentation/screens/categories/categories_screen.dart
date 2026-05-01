import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../../core/di/injection.dart';
import '../../../domain/entities/category_entity.dart';
import '../../../domain/entities/enums.dart';
import '../../blocs/category/category_cubit.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<CategoryCubit>()..init(),
      child: const _CategoriesView(),
    );
  }
}

const _kColors = [
  Colors.red, Colors.pink, Colors.purple, Colors.indigo,
  Colors.blue, Colors.teal, Colors.green, Colors.lime,
  Colors.orange, Colors.brown,
];

class _CategoriesView extends StatelessWidget {
  const _CategoriesView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Categories')),
      body: BlocBuilder<CategoryCubit, CategoryState>(
        builder: (ctx, state) {
          if (state.categories.isEmpty) {
            return const Center(child: Text('No categories yet.'));
          }
          return ListView.builder(
            itemCount: state.categories.length,
            itemBuilder: (_, i) {
              final cat = state.categories[i];
              return ListTile(
                leading: CircleAvatar(backgroundColor: Color(cat.colorValue), radius: 10),
                title: Text(cat.name),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () => _showDialog(ctx, existing: cat),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _confirmDelete(ctx, cat),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: Builder(
        builder: (ctx) => FloatingActionButton(
          onPressed: () => _showDialog(ctx),
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  void _showDialog(BuildContext ctx, {CategoryEntity? existing}) {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    int selectedColor = existing?.colorValue ?? _kColors[0].toARGB32();

    showDialog(
      context: ctx,
      builder: (dCtx) => StatefulBuilder(
        builder: (_, setState) => AlertDialog(
          title: Text(existing == null ? 'New category' : 'Edit category'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: _kColors.map((c) {
                  final val = c.toARGB32();
                  return GestureDetector(
                    onTap: () => setState(() => selectedColor = val),
                    child: CircleAvatar(
                      backgroundColor: c,
                      radius: 14,
                      child: selectedColor == val ? const Icon(Icons.check, size: 14, color: Colors.white) : null,
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dCtx), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                if (nameCtrl.text.trim().isEmpty) return;
                final cat = CategoryEntity(
                  id: existing?.id ?? const Uuid().v4(),
                  name: nameCtrl.text.trim(),
                  colorValue: selectedColor,
                  createdAt: existing?.createdAt ?? DateTime.now(),
                  syncStatus: SyncStatus.pendingUpload,
                );
                ctx.read<CategoryCubit>().save(cat);
                Navigator.pop(dCtx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext ctx, CategoryEntity cat) {
    showDialog(
      context: ctx,
      builder: (dCtx) => AlertDialog(
        title: Text('Delete "${cat.name}"?'),
        content: const Text('Todos in this category will move to Uncategorized.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dCtx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              ctx.read<CategoryCubit>().delete(cat.id);
              Navigator.pop(dCtx);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
