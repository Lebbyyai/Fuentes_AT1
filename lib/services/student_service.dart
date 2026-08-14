import '../models/grade.dart';
import '../models/student.dart';
import 'student_repository.dart';

/// Summary of the whole class, returned by [StudentService.getClassStatistics].
class ClassStatistics {
  final int studentCount;
  final double classAverage;
  final Student? topStudent;
  final Student? lowestStudent;

  const ClassStatistics({
    required this.studentCount,
    required this.classAverage,
    required this.topStudent,
    required this.lowestStudent,
  });

  @override
  String toString() {
    if (studentCount == 0) return 'No students enrolled yet.';
    final top = topStudent == null
        ? 'N/A'
        : '${topStudent!.name} (${topStudent!.average.toStringAsFixed(1)})';
    final low = lowestStudent == null
        ? 'N/A'
        : '${lowestStudent!.name} (${lowestStudent!.average.toStringAsFixed(1)})';
    return 'Students: $studentCount | Class average: '
        '${classAverage.toStringAsFixed(1)} | Top: $top | Lowest: $low';
  }
}

/// Thrown when a business rule is violated (e.g. empty name, score out of
/// range, duplicate enrolment).
class ValidationException implements Exception {
  final String message;
  ValidationException(this.message);

  @override
  String toString() => message;
}

/// Business logic layer: validation, grade calculations, sorting, class
/// statistics. Depends only on the [StudentRepository] abstraction, which
/// is handed to it via constructor injection (wired up by Riverpod in
/// `providers.dart`), so it is fully unit-testable in isolation.
class StudentService {
  final StudentRepository _repository;
  int _idCounter = 0;

  StudentService(this._repository);

  String _generateId() {
    _idCounter++;
    return 'S${_idCounter.toString().padLeft(3, '0')}';
  }

  Student enrollStudent(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ValidationException('Student name cannot be empty.');
    }
    final student = Student(id: _generateId(), name: trimmed);
    _repository.add(student);
    return student;
  }

  List<Student> getAllStudents() => _repository.getAll();

  Student getStudentOrThrow(String id) {
    final student = _repository.getById(id);
    if (student == null) {
      throw ValidationException('No student found with id "$id".');
    }
    return student;
  }

  Student addGrade({
    required String studentId,
    required String subject,
    required double score,
  }) {
    if (subject.trim().isEmpty) {
      throw ValidationException('Subject cannot be empty.');
    }
    if (score < 0 || score > 100) {
      throw ValidationException('Score must be between 0 and 100.');
    }
    final student = getStudentOrThrow(studentId);
    final updated = student.addingGrade(
      Grade(subject: subject.trim(), score: score),
    );
    _repository.update(updated);
    return updated;
  }

  void removeStudent(String id) {
    getStudentOrThrow(id); // throws if missing
    _repository.delete(id);
  }

  /// Students sorted by average score, highest first.
  List<Student> getStudentsRankedByAverage() {
    final students = _repository.getAll().toList();
    students.sort((a, b) => b.average.compareTo(a.average));
    return students;
  }

  List<Student> getStudentsByLetterGrade(String letter) {
    return _repository
        .getAll()
        .where((s) => s.grades.isNotEmpty && s.overallLetter == letter.toUpperCase())
        .toList();
  }

  ClassStatistics getClassStatistics() {
    final students = _repository.getAll();
    if (students.isEmpty) {
      return const ClassStatistics(
        studentCount: 0,
        classAverage: 0,
        topStudent: null,
        lowestStudent: null,
      );
    }

    final withGrades = students.where((s) => s.grades.isNotEmpty).toList();
    if (withGrades.isEmpty) {
      return ClassStatistics(
        studentCount: students.length,
        classAverage: 0,
        topStudent: null,
        lowestStudent: null,
      );
    }

    final classAverage =
        withGrades.fold<double>(0, (sum, s) => sum + s.average) / withGrades.length;

    var top = withGrades.first;
    var lowest = withGrades.first;
    for (final s in withGrades) {
      if (s.average > top.average) top = s;
      if (s.average < lowest.average) lowest = s;
    }

    return ClassStatistics(
      studentCount: students.length,
      classAverage: classAverage,
      topStudent: top,
      lowestStudent: lowest,
    );
  }
}
