import 'package:riverpod/riverpod.dart';
import 'package:test/test.dart';

import 'package:student_grade_manager/providers/providers.dart';
import 'package:student_grade_manager/services/student_service.dart';

void main() {
  group('StudentService via Riverpod providers', () {
    late ProviderContainer container;

    setUp(() {
      // A fresh container (and therefore a fresh in-memory repository) for
      // every test, so tests never leak state into one another.
      container = ProviderContainer();
    });

    tearDown(() => container.dispose());

    test('enrolling a student makes it show up in the controller state', () {
      final controller = container.read(studentListControllerProvider.notifier);

      controller.enrollStudent('Ada Lovelace');

      final students = container.read(studentListControllerProvider);
      expect(students, hasLength(1));
      expect(students.first.name, 'Ada Lovelace');
      expect(students.first.grades, isEmpty);
    });

    test('enrolling with an empty name throws ValidationException', () {
      final controller = container.read(studentListControllerProvider.notifier);

      expect(
        () => controller.enrollStudent('   '),
        throwsA(isA<ValidationException>()),
      );
    });

    test('adding a grade updates the student average', () {
      final controller = container.read(studentListControllerProvider.notifier);
      final student = controller.enrollStudent('Alan Turing');

      controller.addGrade(studentId: student.id, subject: 'Math', score: 90);
      final updated = controller.addGrade(studentId: student.id, subject: 'CS', score: 100);

      expect(updated.average, 95);
      expect(updated.overallLetter, 'A');
    });

    test('a score outside 0-100 is rejected', () {
      final controller = container.read(studentListControllerProvider.notifier);
      final student = controller.enrollStudent('Grace Hopper');

      expect(
        () => controller.addGrade(studentId: student.id, subject: 'Math', score: 150),
        throwsA(isA<ValidationException>()),
      );
    });

    test('removing a student removes them from state', () {
      final controller = container.read(studentListControllerProvider.notifier);
      final student = controller.enrollStudent('Temp Student');

      controller.removeStudent(student.id);

      expect(container.read(studentListControllerProvider), isEmpty);
    });

    test('class statistics reflect the top and lowest performers', () {
      final controller = container.read(studentListControllerProvider.notifier);
      final s1 = controller.enrollStudent('High Scorer');
      final s2 = controller.enrollStudent('Low Scorer');
      controller.addGrade(studentId: s1.id, subject: 'Math', score: 95);
      controller.addGrade(studentId: s2.id, subject: 'Math', score: 55);

      final stats = controller.classStatistics();

      expect(stats.studentCount, 2);
      expect(stats.topStudent?.name, 'High Scorer');
      expect(stats.lowestStudent?.name, 'Low Scorer');
    });
  });
}
