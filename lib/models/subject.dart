class Subject {
  final String name;
  final int score;
  final double credit;
  final int point;
  final String grade;

  Subject({
    required this.name,
    required this.score,
    required this.credit,
    required this.point,
    required this.grade,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'score': score,
      'credit': credit,
      'point': point,
      'grade': grade,
    };
  }

  static Subject fromMap(Map<String, dynamic> map) {
    return Subject(
      name: map['name'] as String,
      score: map['score'] as int,
      credit: map['credit'] as double,
      point: map['point'] as int,
      grade: map['grade'] as String,
    );
  }
}
