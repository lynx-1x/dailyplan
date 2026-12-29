class Routine {
  final String id;
  final String title;
  final String start;
  final String end;
  final String category;
  final String location;
  final String repeatType;
  final String days;
  final int active;
  final int reminder;

  Routine({
    required this.id,
    required this.title,
    required this.start,
    required this.end,
    this.category = 'Umum',
    this.location = '',
    this.repeatType = 'daily',
    this.days = '',
    this.active = 1,
    this.reminder = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'start_time': start,
      'end_time': end,
      'category': category,
      'location': location,
      'repeat_type': repeatType,
      'days': days,
      'active': active,
      'reminder': reminder,
    };
  }

  factory Routine.fromMap(Map<String, dynamic> m) {
    return Routine(
      id: m['id'] as String,
      title: m['title'] as String,
      start: m['start_time'] as String,
      end: m['end_time'] as String,
      category: (m['category'] ?? 'Umum') as String,
      location: (m['location'] ?? '') as String,
      repeatType: (m['repeat_type'] ?? 'daily') as String,
      days: (m['days'] ?? '') as String,
      active: (m['active'] ?? 1) as int,
      reminder: (m['reminder'] ?? 0) as int,
    );
  }
}
