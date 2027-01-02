part of 'main.dart';

class Editor extends StatefulWidget {
  final Planner planner;
  final Agenda? original;
  const Editor(this.planner, this.original, {super.key});
  @override
  State<Editor> createState() => _Editor();
}

class _Editor extends State<Editor> {
  late final a = widget.original;
  late final p = widget.planner;
  late DateTime date = a?.date ?? p.day;
  late DateTime until = shift(date, 27);
  late int start = a?.start ?? (DateTime.now().hour + 1).clamp(7, 22) * 60;
  late int end = a?.end ?? start + 60;
  late int reminder = a?.reminder ?? 10, priority = a?.priority ?? 1;
  late String title = a?.title ?? '',
      place = a?.place ?? '',
      note = a?.note ?? '',
      category = a?.category ?? 'Kuliah',
      items = a?.items.keys.join(', ') ?? '';
  bool busy = false;
  Set<int> days = {};
  String repeat = 'Sekali';
  Future<void> time(bool from) async {
    final n = from ? start : end;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: n ~/ 60, minute: n % 60),
    );
    if (t == null || !mounted) return;
    setState(() {
      final v = t.hour * 60 + t.minute;
      if (from) {
        start = v;
        if (start >= end) end = (v + 60).clamp(0, 1439);
      } else {
        end = v;
      }
    });
  }

  Future<void> pick(bool last) async {
    final d = await showDatePicker(
      context: context,
      initialDate: last ? until : date,
      firstDate: last ? date : DateTime(2000),
      lastDate: last ? shift(date, 365) : DateTime(2100, 12, 31),
    );
    if (d == null || !mounted) return;
    setState(() {
      if (last) {
        until = d;
      } else {
        date = d;
        until = shift(d, 27);
      }
    });
  }

  Future<void> save() async {
    if (busy) return;
    setState(() => busy = true);
    try {
      if (repeat == 'Pilih hari' && days.isEmpty)
        throw 'Pilih minimal satu hari.';
      final t = Agenda(
        id: a?.id,
        date: date,
        start: start,
        end: end,
        title: title.trim(),
        note: note.trim(),
        place: place.trim(),
        priority: priority,
        category: category,
        reminder: reminder,
        series: a?.series ?? '',
        state: a?.state ?? StateOfTask.pending,
        reason: a?.reason ?? '',
        items: {
          for (final k
              in items
                  .split(',')
                  .map((v) => v.trim())
                  .where((v) => v.isNotEmpty))
            k: a?.items[k] ?? false,
        },
      );
      await p.save(t, days: days, until: until, ask: true);
      if (mounted) {
        message(
          context,
          reminder >= 0 && !p.enabled
              ? 'Tersimpan. Periksa izin notifikasi di Profil.'
              : 'Agenda tersimpan.',
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) message(context, e);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> remove() async {
    final value = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Hapus kegiatan?'),
        content: Text(a!.title),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Batal'),
          ),
          if (a!.series != '')
            TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Ini dan selanjutnya'),
            ),
          FilledButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Hapus kegiatan ini'),
          ),
        ],
      ),
    );
    if (value != null && mounted)
      await guard(context, () async {
        await p.remove(a!, value);
        if (mounted) Navigator.pop(context);
      });
  }

  Widget field(
    String label,
    String value,
    ValueChanged<String> change,
    int max, {
    int lines = 1,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      initialValue: value,
      maxLength: max,
      maxLines: lines,
      onChanged: change,
      decoration: InputDecoration(labelText: label, counterText: ''),
    ),
  );
  Widget options<T>(
    String label,
    T value,
    Map<T, String> choices,
    ValueChanged<T> changed,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: DropdownButtonFormField<T>(
      isExpanded: true,
      initialValue: value,
      decoration: InputDecoration(labelText: label),
      items: [
        for (final k in choices.keys)
          DropdownMenuItem(value: k, child: Text(choices[k]!)),
      ],
      onChanged: (v) => setState(() => changed(v as T)),
    ),
  );
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(a == null ? 'Kegiatan baru' : 'Ubah kegiatan'),
      actions: [
        if (a != null)
          IconButton(
            onPressed: busy ? null : remove,
            tooltip: 'Hapus',
            icon: const Icon(Icons.delete_outline),
          ),
      ],
    ),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              if (a?.series.isNotEmpty == true)
                const Text('Perubahan hanya berlaku untuk kegiatan ini.'),
              field('Nama kegiatan', title, (s) => title = s, 90),
              OutlinedButton.icon(
                onPressed: () => pick(false),
                icon: const Icon(Icons.calendar_today_outlined),
                label: Text(dateLabel(date, 'EEE, d MMMM yyyy')),
              ),
              Row(
                children: [
                  for (final from in [true, false])
                    Expanded(
                      child: TextButton(
                        onPressed: () => time(from),
                        child: Text(
                          '${from ? "Mulai" : "Selesai"}\n${clock(from ? start : end)}',
                          textAlign: TextAlign.center,
                          style: type(19),
                        ),
                      ),
                    ),
                ],
              ),
              gap,
              options('Kategori', category, {
                for (final c in categories) c: c,
              }, (v) => category = v),
              options('Prioritas', priority, {
                0: 'Rendah',
                1: 'Normal',
                2: 'Tinggi',
              }, (v) => priority = v),
              field('Lokasi', place, (s) => place = s, 120),
              options('Pengingat', reminder, {
                -1: 'Nonaktif',
                0: 'Saat mulai',
                for (final n in [5, 10, 15, 30, 60]) n: '$n menit sebelumnya',
              }, (v) => reminder = v),
              if (a == null) ...[
                options(
                  'Pengulangan',
                  repeat,
                  {
                    for (final v in [
                      'Sekali',
                      'Setiap hari',
                      'Senin–Jumat',
                      'Pilih hari',
                    ])
                      v: v,
                  },
                  (v) {
                    repeat = v;
                    days = switch (v) {
                      'Setiap hari' => {1, 2, 3, 4, 5, 6, 7},
                      'Senin–Jumat' => {1, 2, 3, 4, 5},
                      _ => <int>{},
                    };
                  },
                ),
                if (repeat == 'Pilih hari')
                  Wrap(
                    spacing: 5,
                    children: [
                      for (int i = 1; i <= 7; i++)
                        FilterChip(
                          label: Text(
                            [
                              'Sen',
                              'Sel',
                              'Rab',
                              'Kam',
                              'Jum',
                              'Sab',
                              'Min',
                            ][i - 1],
                          ),
                          selected: days.contains(i),
                          onSelected: (v) => setState(() {
                            if (v) {
                              days.add(i);
                            } else {
                              days.remove(i);
                            }
                          }),
                        ),
                    ],
                  ),
                if (repeat != 'Sekali')
                  TextButton(
                    onPressed: () => pick(true),
                    child: Text(
                      'Ulangi sampai ${dateLabel(until, 'd MMM yyyy')}',
                    ),
                  ),
              ],
              field(
                'Barang bawaan, pisahkan dengan koma',
                items,
                (s) => items = s,
                500,
                lines: 2,
              ),
              field('Catatan', note, (s) => note = s, 500, lines: 3),
              FilledButton(
                onPressed: busy ? null : save,
                child: Text(busy ? 'Menyimpan…' : 'Simpan kegiatan'),
              ),
              gap,
            ],
          ),
        ),
      ),
    ),
  );
}
