import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../../../core/di/injection.dart';
import '../../../domain/entities/enums.dart';
import '../../../domain/entities/subtask.dart';
import '../../../domain/entities/todo_entity.dart';
import '../../blocs/category/category_cubit.dart';
import '../../blocs/todo/todo_cubit.dart';
import '../../blocs/todo/todo_state.dart';
import '../../widgets/priority_badge.dart';

class TodoDetailScreen extends StatefulWidget {
  final String? todoId;
  const TodoDetailScreen({super.key, required this.todoId});

  @override
  State<TodoDetailScreen> createState() => _TodoDetailScreenState();
}

class _TodoDetailScreenState extends State<TodoDetailScreen> {
  final _uuid = const Uuid();
  final _titleCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  Priority _priority = Priority.none;
  String? _categoryId;
  DateTime? _dueDate;
  List<Subtask> _subtasks = [];
  bool _isNew = true;
  String? _id;
  DateTime? _createdAt;

  late TodoCubit _todoCubit;
  late CategoryCubit _categoryCubit;

  @override
  void initState() {
    super.initState();
    _todoCubit = getIt<TodoCubit>()..init();
    _categoryCubit = getIt<CategoryCubit>()..init();
    _isNew = widget.todoId == null;
    _id = widget.todoId ?? _uuid.v4();
  }

  void _loadTodo(TodoEntity todo) {
    if (_titleCtrl.text.isEmpty) {
      _titleCtrl.text = todo.title;
      _notesCtrl.text = todo.notes ?? '';
      setState(() {
        _priority = todo.priority;
        _categoryId = todo.categoryId;
        _dueDate = todo.dueDate;
        _subtasks = List.from(todo.subtasks);
        _createdAt = todo.createdAt;
      });
    }
  }

  Future<void> _save() async {
    if (_titleCtrl.text.trim().isEmpty) return;
    final now = DateTime.now();
    final todo = TodoEntity(
      id: _id!,
      title: _titleCtrl.text.trim(),
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      categoryId: _categoryId,
      priority: _priority,
      dueDate: _dueDate,
      subtasks: _subtasks,
      createdAt: _createdAt ?? now,
      updatedAt: now,
    );
    await _todoCubit.save(todo);
    if (mounted) context.pop();
  }

  Future<void> _pickDueDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_dueDate ?? DateTime.now()),
    );
    if (time == null) return;
    setState(() {
      _dueDate = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  void _addSubtask() {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add subtask'),
        content: TextField(controller: ctrl, autofocus: true, decoration: const InputDecoration(hintText: 'Subtask title')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              if (ctrl.text.trim().isNotEmpty) {
                setState(() {
                  _subtasks.add(Subtask(id: _uuid.v4(), title: ctrl.text.trim(), order: _subtasks.length));
                });
              }
              Navigator.pop(ctx);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _todoCubit),
        BlocProvider.value(value: _categoryCubit),
      ],
      child: BlocListener<TodoCubit, TodoState>(
        listener: (ctx, state) {
          if (!_isNew && state is TodoLoaded) {
            final todo = state.todos.where((t) => t.id == _id).firstOrNull;
            if (todo != null) _loadTodo(todo);
          }
        },
        child: Scaffold(
          appBar: AppBar(
            title: Text(_isNew ? 'New Todo' : 'Edit Todo'),
            actions: [
              TextButton(onPressed: _save, child: const Text('Save')),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _titleCtrl,
                  autofocus: _isNew,
                  style: const TextStyle(fontSize: 18),
                  decoration: const InputDecoration(hintText: 'What needs to be done?', border: InputBorder.none),
                ),
                const Divider(),
                TextField(
                  controller: _notesCtrl,
                  maxLines: null,
                  decoration: const InputDecoration(hintText: 'Notes...', border: InputBorder.none),
                ),
                const Divider(),
                _SectionHeader('Priority'),
                _PrioritySelector(
                  selected: _priority,
                  onChanged: (p) => setState(() => _priority = p),
                ),
                const SizedBox(height: 12),
                _SectionHeader('Due Date'),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.calendar_today),
                  title: Text(_dueDate == null ? 'No due date' : DateFormat('MMM d, yyyy · h:mm a').format(_dueDate!)),
                  trailing: _dueDate != null
                      ? IconButton(icon: const Icon(Icons.clear), onPressed: () => setState(() => _dueDate = null))
                      : null,
                  onTap: _pickDueDate,
                ),
                const Divider(),
                _SectionHeader('Category'),
                BlocBuilder<CategoryCubit, CategoryState>(
                  builder: (_, catState) => _CategorySelector(
                    categories: catState.categories,
                    selectedId: _categoryId,
                    onChanged: (id) => setState(() => _categoryId = id),
                  ),
                ),
                const Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _SectionHeader('Subtasks'),
                    TextButton.icon(
                      onPressed: _addSubtask,
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text('Add'),
                    ),
                  ],
                ),
                ..._subtasks.map((s) => CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(s.title),
                      value: s.isCompleted,
                      onChanged: (v) => setState(() {
                        final i = _subtasks.indexWhere((x) => x.id == s.id);
                        _subtasks[i] = s.copyWith(isCompleted: v ?? false);
                      }),
                      secondary: IconButton(
                        icon: const Icon(Icons.delete_outline, size: 16),
                        onPressed: () => setState(() => _subtasks.removeWhere((x) => x.id == s.id)),
                      ),
                    )),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _notesCtrl.dispose();
    _todoCubit.close();
    _categoryCubit.close();
    super.dispose();
  }
}

class _SectionHeader extends StatelessWidget {
  final String text;
  const _SectionHeader(this.text);
  @override
  Widget build(BuildContext context) =>
      Text(text, style: Theme.of(context).textTheme.labelLarge);
}

class _PrioritySelector extends StatelessWidget {
  final Priority selected;
  final ValueChanged<Priority> onChanged;
  const _PrioritySelector({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: Priority.values.map((p) {
        return ChoiceChip(
          label: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              PriorityBadge(priority: p),
              const SizedBox(width: 4),
              Text(PriorityBadge.labelFor(p)),
            ],
          ),
          selected: selected == p,
          onSelected: (_) => onChanged(p),
        );
      }).toList(),
    );
  }
}

class _CategorySelector extends StatelessWidget {
  final List categories;
  final String? selectedId;
  final ValueChanged<String?> onChanged;

  const _CategorySelector({required this.categories, required this.selectedId, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String?>(
      initialValue: selectedId,
      decoration: const InputDecoration(border: InputBorder.none),
      items: [
        const DropdownMenuItem(value: null, child: Text('Uncategorized')),
        ...categories.map((c) => DropdownMenuItem(value: c.id as String, child: Text(c.name as String))),
      ],
      onChanged: onChanged,
    );
  }
}
