import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:task_goat_app/models/task.dart';
import 'package:task_goat_app/screens/task_form_screen.dart';

void main() {
  test('Task model serializes and validates', () {
    final now = DateTime(2026, 1, 2, 9);
    final task = Task(
      id: 7,
      title: 'Review tasks',
      description: 'Plan tomorrow',
      isCompleted: true,
      createdAt: now,
      updatedAt: now,
    );

    expect(task.isValid, isTrue);
    expect(Task.fromMap(task.toMap()).title, 'Review tasks');
    expect(Task(title: '  ', createdAt: now, updatedAt: now).isValid, isFalse);
  });

  testWidgets('Task form requires a title', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: TaskFormScreen()));

    await tester.tap(find.byKey(const Key('saveTaskButton')));
    await tester.pump();

    expect(find.text('Enter a task title'), findsOneWidget);
  });

  testWidgets('Task form pre-fills an existing task', (tester) async {
    final now = DateTime(2026, 1, 2, 9);
    await tester.pumpWidget(
      MaterialApp(
        home: TaskFormScreen(
          task: Task(
            id: 1,
            title: 'Existing task',
            description: 'Existing description',
            createdAt: now,
            updatedAt: now,
          ),
        ),
      ),
    );

    expect(find.text('Existing task'), findsOneWidget);
    expect(find.text('Existing description'), findsOneWidget);
    expect(find.text('Update'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);
  });
}
