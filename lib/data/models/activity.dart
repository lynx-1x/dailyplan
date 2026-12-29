class Activity {
  final String id;
  final String title;
  final String date;
  final String start;
  final String end;
  final String category;
  final String location;
  final String note;
  final int reminder;
  final String status;
  final String skipReason;
  final String createdAt;

  Activity({
    required this.id,
    required this.title,
    required this.date,
    required this.start,
    required this.end,
    this.category = 'Umum',
    this.location = '',
    this.note = '',
    this.reminder = 0,
    this.status = 'pending',
    this.skipReason = '',
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'date': date,
      'start_time': start,
      'end_time': end,
      'category': category,
      'location': location,
      'note': note,
      'reminder': reminder,
      'status': status,
      'skip_reason': skipReason,
      'created_at': createdAt,
    };
  }

  factory Activity.fromMap(Map<String, dynamic> m) {
    return Activity(
      id: m['id'] as String,
      title: m['title'] as String,
      date: m['date'] as String,
      start: m['start_time'] as String,
      end: m['end_time'] as String,
      category: (m['category'] ?? 'Umum') as String,
      location: (m['location'] ?? '') as String,
      note: (m['note'] ?? '') as String,
      reminder: (m['reminder'] ?? 0) as int,
      status: (m['status'] ?? 'pending') as String,
      skipReason: (m['skip_reason'] ?? '') as String,
      createdAt: m['created_at'] as String,
    );
  }

  Activity copyWith({
    String? title,
    String? date,
    String? start,
    String? end,
    String? category,
    String? location,
    String? note,
    int? reminder,
    String? status,
    String? skipReason,
  }) {
    return Activity(
      id: id,
      title: title ?? this.title,
      date: date ?? this.date,
      start: start ?? this.start,
      end: end ?? this.end,
      category: category ?? this.category,
      location: location ?? this.location,
      note: note ?? this.note,
      reminder: reminder ?? this.reminder,
      status: status ?? this.status,
      skipReason: skipReason ?? this.skipReason,
      createdAt: createdAt,
    );
  }
}
