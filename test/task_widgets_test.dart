import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:taskflow/core/task_failure.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/presentation/task_form_screen.dart';
import 'package:taskflow/features/tasks/presentation/task_list_screen.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

void main() {
  testWidgets('formulario pide un título válido', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: TaskFormScreen()));

    await tester.tap(find.text('Guardar'));
    await tester.pump();
    expect(find.text('Por favor escribe un título.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'Ab');
    await tester.tap(find.text('Guardar'));
    await tester.pump();
    expect(
      find.text('El título debe tener al menos 3 caracteres.'),
      findsOneWidget,
    );
  });

  testWidgets('lista muestra estado vacío', (tester) async {
    final model = TasksViewModel(FakeTaskRepository([]));
    await model.loadTasks();

    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: model,
        child: const MaterialApp(home: TaskListScreen()),
      ),
    );

    expect(find.text('Todavía no hay tareas para mostrar.'), findsOneWidget);
  });

  testWidgets('lista muestra indicador de carga mientras espera', (
    tester,
  ) async {
    final completer = Completer<List<Task>>();
    final model = TasksViewModel(
      FakeTaskRepository([], loadCompleter: completer),
    );

    final loadFuture = model.loadTasks();
    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: model,
        child: const MaterialApp(home: TaskListScreen()),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete([]);
    await loadFuture;
    await tester.pump();
    expect(find.text('Todavía no hay tareas para mostrar.'), findsOneWidget);
  });

  testWidgets('lista muestra error y botón Reintentar cuando falla la carga', (
    tester,
  ) async {
    final model = TasksViewModel(
      FakeTaskRepository(
        [],
        errorToThrow: const TaskFailure('Revisa tu conexión a internet.'),
      ),
    );
    await model.loadTasks();

    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: model,
        child: const MaterialApp(home: TaskListScreen()),
      ),
    );

    expect(find.byIcon(Icons.error_outline), findsOneWidget);
    expect(find.text('Revisa tu conexión a internet.'), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);
  });

  testWidgets('lista filtra por texto, estado y limpia filtros', (
    tester,
  ) async {
    final model = TasksViewModel(
      FakeTaskRepository(const [
        Task(
          id: 1,
          title: 'Preparar demo',
          description: 'Revisar flujo completo',
          priority: 'Alta',
          isCompleted: false,
          userId: 1,
        ),
        Task(
          id: 2,
          title: 'Demo terminada',
          description: 'Ya completada',
          priority: 'Media',
          isCompleted: true,
          userId: 1,
        ),
      ]),
    );
    await model.loadTasks();

    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: model,
        child: const MaterialApp(home: TaskListScreen()),
      ),
    );

    expect(find.text('Preparar demo'), findsOneWidget);
    expect(find.text('Demo terminada'), findsOneWidget);

    await tester.tap(find.text('Solo pendientes'));
    await tester.pump();
    expect(find.text('Preparar demo'), findsOneWidget);
    expect(find.text('Demo terminada'), findsNothing);

    await tester.enterText(find.byType(TextField), 'no-existe');
    await tester.pump();
    expect(find.text('No hay resultados para estos filtros.'), findsOneWidget);

    await tester.tap(find.text('Limpiar filtros'));
    await tester.pump();
    expect(find.text('Preparar demo'), findsOneWidget);
    expect(find.text('Demo terminada'), findsOneWidget);
  });
}
