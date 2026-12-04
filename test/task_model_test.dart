import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/features/tasks/domain/task.dart';

void main() {
  test('convierte completed y completa campos ausentes', () {
    final task = Task.fromJson({
      'id': 7,
      'title': 'Preparar demo',
      'completed': true,
      'userId': 1,
    });

    expect(task.id, 7);
    expect(task.title, 'Preparar demo');
    expect(task.isCompleted, isTrue);
    expect(task.description, 'Sin descripción (API)');
    expect(task.priority, 'Sin prioridad (API)');
    expect(task.userId, 1);
  });

  test('toJson y copyWith conservan y actualizan los campos', () {
    const task = Task(
      id: 3,
      title: 'Estudiar pruebas',
      description: 'Repasar unitarias y de widgets',
      priority: 'Alta',
      isCompleted: false,
      userId: 1,
    );

    final updated = task.copyWith(title: 'Ejecutar pruebas', isCompleted: true);

    expect(updated.id, 3);
    expect(updated.title, 'Ejecutar pruebas');
    expect(updated.isCompleted, isTrue);
    expect(updated.priority, 'Alta');
    expect(updated.toJson(), {
      'title': 'Ejecutar pruebas',
      'completed': true,
      'userId': 1,
    });
  });
}
