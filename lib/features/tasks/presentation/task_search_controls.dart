import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'tasks_view_model.dart';

class TaskSearchControls extends StatefulWidget {
  const TaskSearchControls({super.key});

  @override
  State<TaskSearchControls> createState() => _TaskSearchControlsState();
}

class _TaskSearchControlsState extends State<TaskSearchControls> {
  late final TextEditingController _search;

  @override
  void initState() {
    super.initState();
    _search = TextEditingController(text: context.read<TasksViewModel>().query);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<TasksViewModel>();
    final hasActiveFilters = model.query.isNotEmpty || model.onlyPending;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        children: [
          TextField(
            controller: _search,
            decoration: InputDecoration(
              labelText: 'Buscar por título',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: model.query.isNotEmpty
                  ? IconButton(
                      tooltip: 'Borrar búsqueda',
                      onPressed: () {
                        _search.clear();
                        context.read<TasksViewModel>().setQuery('');
                      },
                      icon: const Icon(Icons.clear),
                    )
                  : null,
            ),
            onChanged: context.read<TasksViewModel>().setQuery,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Solo pendientes'),
            value: model.onlyPending,
            onChanged: context.read<TasksViewModel>().setOnlyPending,
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: hasActiveFilters
                  ? () {
                      _search.clear();
                      context.read<TasksViewModel>().clearFilters();
                    }
                  : null,
              icon: const Icon(Icons.filter_alt_off),
              label: const Text('Limpiar filtros'),
            ),
          ),
        ],
      ),
    );
  }
}
