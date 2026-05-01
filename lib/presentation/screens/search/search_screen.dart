import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/di/injection.dart';
import '../../blocs/search/search_cubit.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _ctrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<SearchCubit>(),
      child: BlocBuilder<SearchCubit, SearchState>(
        builder: (ctx, state) => Scaffold(
          appBar: AppBar(
            title: TextField(
              controller: _ctrl,
              autofocus: true,
              decoration: const InputDecoration(hintText: 'Search todos...', border: InputBorder.none),
              onChanged: ctx.read<SearchCubit>().onQueryChanged,
            ),
            actions: [
              IconButton(
                icon: Icon(state.includeArchived ? Icons.archive : Icons.archive_outlined),
                tooltip: state.includeArchived ? 'Exclude archive' : 'Include archive',
                onPressed: ctx.read<SearchCubit>().toggleArchived,
              ),
            ],
          ),
          body: state.query.isEmpty
              ? const Center(child: Text('Type to search todos...'))
              : state.results.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.search_off, size: 48),
                          const SizedBox(height: 8),
                          Text('No results for "${state.query}"'),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: state.results.length,
                      itemBuilder: (_, i) {
                        final t = state.results[i];
                        return ListTile(
                          title: Text(t.title),
                          subtitle: t.notes != null ? Text(t.notes!, maxLines: 1, overflow: TextOverflow.ellipsis) : null,
                          onTap: () => ctx.push('/todo/${t.id}'),
                        );
                      },
                    ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }
}
