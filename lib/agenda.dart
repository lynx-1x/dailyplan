import 'dart:convert';

String keyOf(DateTime d) => d.toIso8601String().substring(0, 10);
DateTime shift(DateTime d, int days) => DateTime(d.year, d.month, d.day + days);
String clock(int n) =>
    '${(n ~/ 60).toString().padLeft(2, "0")}:${(n % 60).toString().padLeft(2, "0")}';
const categories = [
  'Kuliah',
  'Tugas',
  'Organisasi',
  'Pribadi',
  'Ibadah',
  'Olahraga',
];

enum StateOfTask { pending, done, missed }

class Agenda {
  final int? id;
  final String title, category, place, note, reason, series;
  final int start, end, reminder, priority;
  final DateTime date;
  final StateOfTask state;
  final Map<String, bool> items;
  Agenda({
    this.id,
    required this.date,
    required this.title,
    required this.start,
    required this.end,
    this.category = 'Kuliah',
    this.place = '',
    this.note = '',
    this.reason = '',
    this.series = '',
    this.reminder = 10,
    this.priority = 1,
    this.state = StateOfTask.pending,
    this.items = const {},
  });
  DateTime get begin =>
      DateTime(date.year, date.month, date.day, start ~/ 60, start % 60);
  DateTime get finish =>
      DateTime(date.year, date.month, date.day, end ~/ 60, end % 60);
  bool overlaps(Agenda b) =>
      keyOf(date) == keyOf(b.date) && start < b.end && end > b.start;
  void validate() {
    if (title.trim().isEmpty || title.length > 90)
      throw 'Isi judul kegiatan, maksimal 90 karakter.';
    if (start < 0 || end > 1439 || end <= start)
      throw 'Waktu selesai harus setelah waktu mulai pada hari yang sama.';
    if (!categories.contains(category) ||
        priority < 0 ||
        priority > 2 ||
        ![-1, 0, 5, 10, 15, 30, 60].contains(reminder))
      throw 'Pilihan agenda tidak valid.';
    if (state == StateOfTask.missed && reason.trim().isEmpty)
      throw 'Isi alasan kegiatan terlewat.';
    if (place.length > 120 ||
        note.length > 500 ||
        reason.length > 250 ||
        items.length > 20 ||
        items.keys.any((x) => x.trim().isEmpty || x.length > 60))
      throw 'Periksa panjang catatan atau daftar barang (maksimal 20 barang, 60 karakter per barang).';
  }

  Map<String, Object?> get row => {
    'id': id,
    'day': keyOf(date),
    'title': title.trim(),
    'category': category,
    'place': place,
    'note': note,
    'reason': reason,
    'series': series,
    'start': start,
    'finish': end,
    'reminder': reminder,
    'priority': priority,
    'status': state.index,
    'items': jsonEncode(items),
  };
  factory Agenda.read(Map<String, Object?> r) => Agenda(
    id: r['id'] as int?,
    date: DateTime.parse(r['day'] as String),
    title: r['title'] as String,
    start: r['start'] as int,
    end: r['finish'] as int,
    category: r['category'] as String,
    place: r['place'] as String,
    note: r['note'] as String,
    reason: r['reason'] as String,
    series: r['series'] as String,
    reminder: r['reminder'] as int,
    priority: r['priority'] as int,
    state: StateOfTask.values[r['status'] as int],
    items: Map<String, bool>.from(jsonDecode(r['items'] as String)),
  );
  Agenda change(Map<String, Object?> fields) =>
      Agenda.read({...row, ...fields});
  List<Agenda> repeat(Set<int> weekdays, DateTime until) {
    if (weekdays.isEmpty) return [this];
    if (id != null ||
        until.isBefore(date) ||
        until.isAfter(shift(date, 365)) ||
        weekdays.any((i) => i < 1 || i > 7))
      throw 'Pilih periode pengulangan hingga satu tahun.';
    final code = DateTime.now().microsecondsSinceEpoch.toString();
    final list = [
      for (var d = date; !d.isAfter(until); d = shift(d, 1))
        if (weekdays.contains(d.weekday))
          change({'day': keyOf(d), 'series': code}),
    ];
    if (list.isEmpty) throw 'Tidak ada hari pilihan dalam periode itu.';
    return list;
  }
}
