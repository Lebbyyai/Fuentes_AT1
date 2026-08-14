import 'grade.dart';


class Student {
  final String id;
  final String name;
  final List<Grade> grades;

  Student({
    required this.id,
    required this.name,
    List<Grade>? grades,
  }) : grades = grades ?? const [];

  Student copyWith({String? name, List<Grade>? grades}) {
    return Student(
      id: id,
      name: name ?? this.name,
      grades: grades ?? this.grades,
    );
  }

 
  Student addingGrade(Grade grade) {
    return copyWith(grades: [...grades, grade]);
  }

 
  double get average {
    if (grades.isEmpty) return 0;
    final total = grades.fold<double>(0, (sum, g) => sum + g.score);
    return total / grades.length;
  }

  
  String get overallLetter {
    final avg = average;
    if (avg >= 90) return 'A';
    if (avg >= 80) return 'B';
    if (avg >= 70) return 'C';
    if (avg >= 60) return 'D';
    return 'F';
  }

  @override
  String toString() {
    final avgText = grades.isEmpty ? 'N/A' : average.toStringAsFixed(1);
    return '($id) $name — ${grades.length} grade(s), avg: $avgText'
        '${grades.isEmpty ? '' : ' ($overallLetter)'}';
  }

  @override
  bool operator ==(Object other) => other is Student && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
