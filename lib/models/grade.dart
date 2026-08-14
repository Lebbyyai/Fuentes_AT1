
class Grade {
  final String subject;
  final double score; // expected range 0-100

  const Grade({required this.subject, required this.score});

  
  String get letter {
    if (score >= 90) return 'A';
    if (score >= 80) return 'B';
    if (score >= 70) return 'C';
    if (score >= 60) return 'D';
    return 'F';
  }

  @override
  String toString() => '$subject: ${score.toStringAsFixed(1)} ($letter)';
}
