import '../models/student.dart';

/// Abstracts *where* students are stored. The service layer depends only
/// on this interface, never on a concrete storage type — so storage could
/// be swapped later (file, database, etc.) without touching business logic.
abstract class StudentRepository {
  List<Student> getAll();
  Student? getById(String id);
  void add(Student student);
  void update(Student student);
  void delete(String id);
}

/// In-memory implementation. Data lives only for the lifetime of the
/// running process — fine for a console demo.
class InMemoryStudentRepository implements StudentRepository {
  final List<Student> _students = [];

  @override
  List<Student> getAll() => List.unmodifiable(_students);

  @override
  Student? getById(String id) {
    for (final s in _students) {
      if (s.id == id) return s;
    }
    return null;
  }

  @override
  void add(Student student) => _students.add(student);

  @override
  void update(Student student) {
    final index = _students.indexWhere((s) => s.id == student.id);
    if (index == -1) {
      throw StateError('Cannot update student "${student.id}": not found.');
    }
    _students[index] = student;
  }

  @override
  void delete(String id) {
    final exists = _students.any((s) => s.id == id);
    if (!exists) {
      throw StateError('Cannot delete student "$id": not found.');
    }
    _students.removeWhere((s) => s.id == id);
  }
}
