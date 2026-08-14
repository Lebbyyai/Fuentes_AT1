import 'package:riverpod/riverpod.dart';

import 'providers/providers.dart';
import 'services/student_service.dart';
import 'utils/console_io.dart';

void main() {
  
  final container = ProviderContainer();
  final io = ConsoleIO();

  io.println('==================================================');
  io.println('           STUDENT GRADE MANAGER');
  io.println('==================================================');
  io.println('Built with Dart + Riverpod (Models / Services / Controllers)');

  var running = true;
  while (running) {
    _printMenu(io);
    final choice = io.promptInt('Choose an option', min: 0, max: 7);

    try {
      switch (choice) {
        case 1:
          _enrollStudent(container, io);
          break;
        case 2:
          _listStudents(container, io);
          break;
        case 3:
          _addGrade(container, io);
          break;
        case 4:
          _viewStudentDetails(container, io);
          break;
        case 5:
          _removeStudent(container, io);
          break;
        case 6:
          _rankStudents(container, io);
          break;
        case 7:
          _showClassStatistics(container, io);
          break;
        case 0:
          running = false;
          io.println('Goodbye!');
          break;
      }
    } on ValidationException catch (e) {
      io.println('⚠ $e');
    } catch (e) {
      io.println('⚠ Unexpected error: $e');
    }

    if (running) io.println('');
  }

  container.dispose();
}

void _printMenu(ConsoleIO io) {
  io.printDivider();
  io.println('1. Enroll a student');
  io.println('2. List all students');
  io.println('3. Add a grade to a student');
  io.println('4. View a student\'s full details');
  io.println('5. Remove a student');
  io.println('6. Rank students by average');
  io.println('7. Show class statistics');
  io.println('0. Exit');
  io.printDivider();
}

void _enrollStudent(ProviderContainer container, ConsoleIO io) {
  final controller = container.read(studentListControllerProvider.notifier);
  final name = io.prompt('Student name');
  final student = controller.enrollStudent(name);
  io.println('✔ Enrolled: $student');
}

void _listStudents(ProviderContainer container, ConsoleIO io) {
  final students = container.read(studentListControllerProvider);
  _printStudentList(io, students);
}

void _addGrade(ProviderContainer container, ConsoleIO io) {
  final controller = container.read(studentListControllerProvider.notifier);
  _listStudents(container, io);
  final id = io.prompt('Enter the student id');
  final subject = io.prompt('Subject name');
  final score = io.promptDouble('Score (0-100)', min: 0, max: 100);
  final updated = controller.addGrade(studentId: id, subject: subject, score: score);
  io.println('✔ Grade added. New average: ${updated.average.toStringAsFixed(1)} (${updated.overallLetter})');
}

void _viewStudentDetails(ProviderContainer container, ConsoleIO io) {
  final service = container.read(studentServiceProvider);
  _listStudents(container, io);
  final id = io.prompt('Enter the student id');
  final student = service.getStudentOrThrow(id);

  io.println(student.toString());
  if (student.grades.isEmpty) {
    io.println('  (no grades recorded yet)');
  } else {
    for (final grade in student.grades) {
      io.println('  - $grade');
    }
  }
}

void _removeStudent(ProviderContainer container, ConsoleIO io) {
  final controller = container.read(studentListControllerProvider.notifier);
  _listStudents(container, io);
  final id = io.prompt('Enter the id of the student to remove');
  controller.removeStudent(id);
  io.println('✔ Removed student "$id".');
}

void _rankStudents(ProviderContainer container, ConsoleIO io) {
  final controller = container.read(studentListControllerProvider.notifier);
  final ranked = controller.rankedByAverage();
  if (ranked.isEmpty) {
    io.println('(no students enrolled yet)');
    return;
  }
  var rank = 1;
  for (final student in ranked) {
    io.println('#$rank  $student');
    rank++;
  }
}

void _showClassStatistics(ProviderContainer container, ConsoleIO io) {
  final controller = container.read(studentListControllerProvider.notifier);
  io.println(controller.classStatistics().toString());
}

void _printStudentList(ConsoleIO io, List<dynamic> students) {
  if (students.isEmpty) {
    io.println('(no students enrolled yet)');
    return;
  }
  for (final student in students) {
    io.println(student.toString());
  }
}
