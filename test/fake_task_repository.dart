import 'dart:async';

import 'package:taskflow/features/tasks/data/task_repository.dart';
import 'package:taskflow/features/tasks/domain/task.dart';

class FakeTaskRepository implements TaskRepository {
  FakeTaskRepository(this.items, {this.errorToThrow, this.loadCompleter});

  final List<Task> items;
  final Object? errorToThrow;
  final Completer<List<Task>>? loadCompleter;

  @override
  Future<List<Task>> getTasks() async {
    if (loadCompleter != null) {
      return loadCompleter!.future;
    }
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    return List.of(items);
  }

  @override
  void save(Task task) {
    final index = items.indexWhere((item) => item.id == task.id);
    if (index >= 0) items[index] = task;
  }

  @override
  Future<Task> createTask(
    String title,
    String description,
    String priority,
  ) async {
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    final nextId = items.isEmpty
        ? 1
        : items.map((task) => task.id).reduce((a, b) => a > b ? a : b) + 1;
    final task = Task(
      id: nextId,
      title: title,
      description: description,
      priority: priority,
      isCompleted: false,
      userId: 1,
    );
    items.add(task);
    return task;
  }

  @override
  Future<void> updateTask(Task task) async {
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    save(task);
  }

  @override
  Future<void> deleteTask(int id) async {
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    items.removeWhere((task) => task.id == id);
  }
}
