class DailyNote {
  final String id;
  final String date;
  final String good;
  final String improve;
  final String tomorrow;
  final String createdAt;

  DailyNote({
    required this.id,
    required this.date,
    this.good = '',
    this.improve = '',
    this.tomorrow = '',
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date,
      'good': good,
      'improve': improve,
      'tomorrow': tomorrow,
      'created_at': createdAt,
    };
  }

  factory DailyNote.fromMap(Map<String, dynamic> m) {
    return DailyNote(
      id: m['id'] as String,
      date: m['date'] as String,
      good: (m['good'] ?? '') as String,
      improve: (m['improve'] ?? '') as String,
      tomorrow: (m['tomorrow'] ?? '') as String,
      createdAt: m['created_at'] as String,
    );
  }
}
