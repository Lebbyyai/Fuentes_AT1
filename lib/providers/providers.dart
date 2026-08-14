import 'package:riverpod/riverpod.dart';

import '../models/student.dart';
import '../services/student_repository.dart';
import '../services/student_service.dart';


final studentRepositoryProvider = Provider<StudentRepository>((ref) {
  return InMemoryStudentRepository();
});

final studentServiceProvider = Provider<StudentService>((ref) {
  final repository = ref.watch(studentRepositoryProvider);
  return StudentService(repository);
});

final studentListControllerProvider =
    StateNotifierProvider<StudentListController, List<Student>>((ref) {
  final service = ref.watch(studentServiceProvider);
  return StudentListController(service);
});


class StudentListController extends StateNotifier<List<Student>> {
  final StudentService _service;

  StudentListController(this._service) : super(_service.getAllStudents());

  void _refresh() => state = _service.getAllStudents();

  Student enrollStudent(String name) {
    final student = _service.enrollStudent(name);
    _refresh();
    return student;
  }

  Student addGrade({
    required String studentId,
    required String subject,
    required double score,
  }) {
    final updated = _service.addGrade(
      studentId: studentId,
      subject: subject,
      score: score,
    );
    _refresh();
    return updated;
  }

  void removeStudent(String id) {
    _service.removeStudent(id);
    _refresh();
  }

  List<Student> rankedByAverage() => _service.getStudentsRankedByAverage();

  List<Student> byLetterGrade(String letter) =>
      _service.getStudentsByLetterGrade(letter);

  ClassStatistics classStatistics() => _service.getClassStatistics();
}
