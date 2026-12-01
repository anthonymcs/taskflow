import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/task_failure.dart';
import '../domain/task.dart';
import 'tasks_view_model.dart';

class TaskDetailScreen extends StatelessWidget {
  const TaskDetailScreen({super.key, required this.taskId});

  final int? taskId;

  Future<void> _updateTitle(
    BuildContext context,
    Task task,
    String newTitle,
  ) async {
    try {
      await context.read<TasksViewModel>().updateTask(
        task.copyWith(title: newTitle),
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Tarea actualizada')));
      }
    } on TaskFailure catch (failure) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(failure.message),
            action: SnackBarAction(
              label: 'Reintentar',
              onPressed: () => _updateTitle(context, task, newTitle),
            ),
          ),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo actualizar la tarea.')),
        );
      }
    }
  }

  Future<void> _deleteTask(BuildContext context, int id) async {
    try {
      await context.read<TasksViewModel>().deleteTask(id);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Tarea eliminada')));
        context.pop();
      }
    } on TaskFailure catch (failure) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(failure.message),
            action: SnackBarAction(
              label: 'Reintentar',
              onPressed: () => _deleteTask(context, id),
            ),
          ),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo eliminar la tarea.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TasksViewModel>();
    final task = viewModel.findTask(taskId);
    final isSaving = viewModel.isSaving;

    return Scaffold(
      appBar: AppBar(title: const Text('Detalle de tarea')),
      body: task == null
          ? const Center(child: Text('No se encontró esta tarea.'))
          : Column(
              children: [
                if (isSaving) const LinearProgressIndicator(),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(24),
                    children: [
                      Text(
                        task.title,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 16),
                      Text(task.description),
                      const SizedBox(height: 16),
                      Text('Prioridad: ${task.priority}'),
                      Text(
                        task.isCompleted
                            ? 'Estado: completada'
                            : 'Estado: pendiente',
                      ),
                      Text('Usuario: ${task.userId}'),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: isSaving
                            ? null
                            : () {
                                context.read<TasksViewModel>().toggleCompleted(
                                  task.id,
                                );
                              },
                        child: Text(
                          task.isCompleted
                              ? 'Marcar como pendiente'
                              : 'Marcar como completada',
                        ),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: isSaving
                            ? null
                            : () async {
                                final controller = TextEditingController(
                                  text: task.title,
                                );
                                final newTitle = await showDialog<String>(
                                  context: context,
                                  builder: (dialogContext) => AlertDialog(
                                    title: const Text('Editar título'),
                                    content: TextField(
                                      controller: controller,
                                      decoration: const InputDecoration(
                                        labelText: 'Título',
                                      ),
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(dialogContext),
                                        child: const Text('Cancelar'),
                                      ),
                                      FilledButton(
                                        onPressed: () => Navigator.pop(
                                          dialogContext,
                                          controller.text.trim(),
                                        ),
                                        child: const Text('Guardar'),
                                      ),
                                    ],
                                  ),
                                );
                                controller.dispose();
                                if (!context.mounted ||
                                    newTitle == null ||
                                    newTitle.length < 3) {
                                  return;
                                }
                                await _updateTitle(context, task, newTitle);
                              },
                        child: Text(
                          isSaving ? 'Guardando...' : 'Editar título',
                        ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Theme.of(context).colorScheme.error,
                        ),
                        onPressed: isSaving
                            ? null
                            : () async {
                                final confirmed = await showDialog<bool>(
                                  context: context,
                                  builder: (dialogContext) => AlertDialog(
                                    title: const Text('Eliminar tarea'),
                                    content: Text('¿Eliminar ${task.title}?'),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(dialogContext, false),
                                        child: const Text('Cancelar'),
                                      ),
                                      FilledButton(
                                        onPressed: () =>
                                            Navigator.pop(dialogContext, true),
                                        child: const Text('Eliminar'),
                                      ),
                                    ],
                                  ),
                                );
                                if (confirmed != true || !context.mounted) {
                                  return;
                                }
                                await _deleteTask(context, task.id);
                              },
                        child: const Text('Eliminar tarea'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
