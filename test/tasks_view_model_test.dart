import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/task_failure.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

void main() {
  test('lista vacía después de cargar cero tareas', () async {
    final model = TasksViewModel(FakeTaskRepository([]));

    await model.loadTasks();

    expect(model.isEmpty, isTrue);
    expect(model.errorMessage, isNull);
    expect(model.isLoading, isFalse);
  });

  test('carga tareas correctamente desde el repositorio fake', () async {
    const sample = Task(
      id: 1,
      title: 'Revisar arquitectura',
      description: 'Validar capas MVVM',
      priority: 'Alta',
      isCompleted: false,
      userId: 1,
    );
    final model = TasksViewModel(FakeTaskRepository([sample]));

    await model.loadTasks();

    expect(model.tasks, hasLength(1));
    expect(model.tasks.first.title, 'Revisar arquitectura');
    expect(model.isEmpty, isFalse);
    expect(model.errorMessage, isNull);
  });

  test('muestra mensaje de TaskFailure cuando getTasks falla', () async {
    final model = TasksViewModel(
      FakeTaskRepository(
        [],
        errorToThrow: const TaskFailure('Revisa tu conexión a internet.'),
      ),
    );

    await model.loadTasks();

    expect(model.tasks, isEmpty);
    expect(model.errorMessage, 'Revisa tu conexión a internet.');
    expect(model.isLoading, isFalse);
  });

  test('crea, actualiza y elimina tareas liberando isSaving', () async {
    final model = TasksViewModel(FakeTaskRepository([]));

    await model.createTask('Nueva tarea', 'Detalle', 'Media');
    expect(model.tasks, hasLength(1));
    expect(model.isSaving, isFalse);

    final created = model.tasks.first;
    await model.updateTask(created.copyWith(title: 'Tarea editada'));
    expect(model.tasks.first.title, 'Tarea editada');
    expect(model.isSaving, isFalse);

    await model.deleteTask(created.id);
    expect(model.tasks, isEmpty);
    expect(model.isSaving, isFalse);
  });

  test(
    'filtra por título sin distinguir mayúsculas, estado y limpia filtros',
    () async {
      final model = TasksViewModel(
        FakeTaskRepository(const [
          Task(
            id: 1,
            title: 'Estudiar Flutter',
            description: 'Repasar widgets',
            priority: 'Alta',
            isCompleted: false,
            userId: 1,
          ),
          Task(
            id: 2,
            title: 'Entregar Flutter demo',
            description: 'Subir a GitHub',
            priority: 'Media',
            isCompleted: true,
            userId: 1,
          ),
          Task(
            id: 3,
            title: 'Leer documentación',
            description: 'Revisar pruebas',
            priority: 'Baja',
            isCompleted: false,
            userId: 1,
          ),
        ]),
      );

      await model.loadTasks();
      expect(model.visibleTasks, hasLength(3));

      model.setQuery('FLUTTER');
      expect(model.visibleTasks, hasLength(2));

      model.setOnlyPending(true);
      expect(model.visibleTasks, hasLength(1));
      expect(model.visibleTasks.first.id, 1);

      model.setQuery('inexistente');
      expect(model.visibleTasks, isEmpty);
      expect(model.tasks, hasLength(3));

      model.clearFilters();
      expect(model.query, isEmpty);
      expect(model.onlyPending, isFalse);
      expect(model.visibleTasks, hasLength(3));
    },
  );

  test(
    'filtra por título sin distinguir mayúsculas, estado y limpia filtros',
    () async {
      final model = TasksViewModel(
        FakeTaskRepository(const [
          Task(
            id: 1,
            title: 'Estudiar Flutter',
            description: 'Repasar widgets',
            priority: 'Alta',
            isCompleted: false,
            userId: 1,
          ),
          Task(
            id: 2,
            title: 'Entregar Flutter demo',
            description: 'Subir a GitHub',
            priority: 'Media',
            isCompleted: true,
            userId: 1,
          ),
          Task(
            id: 3,
            title: 'Leer documentación',
            description: 'Revisar pruebas',
            priority: 'Baja',
            isCompleted: false,
            userId: 1,
          ),
        ]),
      );

      await model.loadTasks();
      expect(model.visibleTasks, hasLength(3));

      model.setQuery('FLUTTER');
      expect(model.visibleTasks, hasLength(2));

      model.setOnlyPending(true);
      expect(model.visibleTasks, hasLength(1));
      expect(model.visibleTasks.first.id, 1);

      model.setQuery('inexistente');
      expect(model.visibleTasks, isEmpty);
      expect(model.tasks, hasLength(3));

      model.clearFilters();
      expect(model.query, isEmpty);
      expect(model.onlyPending, isFalse);
      expect(model.visibleTasks, hasLength(3));
    },
  );
}
