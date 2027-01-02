part of 'main.dart';

class Dashboard extends StatefulWidget {
  final Planner model;
  final VoidCallback logout;
  final ValueChanged<bool> theme;
  const Dashboard(this.model, this.logout, this.theme, {super.key});
  @override
  State<Dashboard> createState() => _Home();
}

class _Home extends State<Dashboard> with WidgetsBindingObserver {
  Planner get p => widget.model;
  int tab = 0;
  String filter = 'Semua';
  final labels = ['Agenda', 'Minggu', 'Refleksi', 'Fokus', 'Profil'];
  final icons = [
    Icons.today_rounded,
    Icons.view_week_rounded,
    Icons.auto_stories_outlined,
    Icons.timelapse_rounded,
    Icons.person_outline,
  ];
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      p.tick();
      unawaited(p.schedule());
    }
  }

  void select(int i) => setState(() => tab = i);
  void choose(DateTime d, {bool open = false}) => guard(context, () async {
    await p.reload(d);
    if (mounted) {
      setState(() {
        filter = 'Semua';
        if (open) tab = 0;
      });
    }
  });
  Future<void> calendar() async {
    final d = await showDatePicker(
      context: context,
      initialDate: p.day,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100, 12, 31),
    );
    if (d != null && mounted) choose(d);
  }

  Future<void> edit([Agenda? a]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => Editor(p, a)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 720;
    return ListenableBuilder(
      listenable: p,
      builder: (context, _) {
        final content = Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 790),
            child: ListView(
              key: ValueKey(tab),
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 110),
              children: [
                Row(
                  children: [
                    const Icon(Icons.event_available_rounded),
                    const SizedBox(width: 8),
                    Text('DailyPlan+', style: type(23)),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Profil',
                      onPressed: () => select(4),
                      icon: CircleAvatar(
                        backgroundColor: lime,
                        child: Text(
                          p.name.characters.first.toUpperCase(),
                          style: type(17, forest),
                        ),
                      ),
                    ),
                  ],
                ),
                gap,
                if (tab < 3) ...[
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: calendar,
                          child: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  dateLabel(p.day, 'd MMMM yyyy'),
                                  style: type(24),
                                ),
                              ),
                              const Icon(Icons.expand_more),
                            ],
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => choose(shift(p.day, -7)),
                        tooltip: 'Minggu lalu',
                        icon: const Icon(Icons.chevron_left),
                      ),
                      IconButton(
                        onPressed: () => choose(shift(p.day, 7)),
                        tooltip: 'Minggu depan',
                        icon: const Icon(Icons.chevron_right),
                      ),
                    ],
                  ),
                  gap,
                  Row(
                    children: List.generate(7, (i) {
                      final d = shift(p.monday, i),
                          selected = keyOf(d) == keyOf(p.day),
                          now = keyOf(d) == keyOf(DateTime.now());
                      return Expanded(
                        child: InkWell(
                          onTap: () => choose(d),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            decoration: BoxDecoration(
                              color: selected ? forest : null,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: now
                                    ? const Color(0xff50AD91)
                                    : Colors.transparent,
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  ['Sn', 'Sl', 'Rb', 'Km', 'Jm', 'Sb', 'Mg'][i],
                                  style: TextStyle(
                                    color: selected ? Colors.white70 : null,
                                    fontSize: 12,
                                  ),
                                ),
                                Text(
                                  '${d.day}',
                                  style: type(17, selected ? lime : null),
                                ),
                                const SizedBox(height: 4),
                                Icon(
                                  Icons.circle,
                                  size: 6,
                                  color: p.on(d).isEmpty
                                      ? Colors.transparent
                                      : selected
                                      ? lime
                                      : coral,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () => choose(shift(DateTime.now(), 0)),
                      icon: const Icon(Icons.today, size: 17),
                      label: const Text('Hari ini'),
                    ),
                  ),
                  if (p.holidays[p.day.year]?[keyOf(p.day)]
                      case final String holiday)
                    ListTile(
                      leading: const Icon(Icons.flag_outlined),
                      title: Text(holiday),
                    ),
                ],
                ...switch (tab) {
                  0 => timeline(),
                  1 => weekly(),
                  2 => journal(),
                  3 => focus(),
                  _ => profile(),
                },
              ],
            ),
          ),
        );
        return Scaffold(
          body: SafeArea(
            child: Row(
              children: [
                if (wide)
                  NavigationRail(
                    labelType: NavigationRailLabelType.all,
                    selectedIndex: tab,
                    onDestinationSelected: select,
                    destinations: List.generate(
                      5,
                      (i) => NavigationRailDestination(
                        icon: Icon(icons[i]),
                        label: Text(labels[i]),
                      ),
                    ),
                  ),
                Expanded(child: content),
              ],
            ),
          ),
          floatingActionButton: tab == 0
              ? FloatingActionButton.extended(
                  backgroundColor: lime,
                  foregroundColor: forest,
                  onPressed: () => edit(),
                  icon: const Icon(Icons.add),
                  label: const Text('Kegiatan'),
                )
              : null,
          bottomNavigationBar: wide
              ? null
              : NavigationBar(
                  selectedIndex: tab,
                  onDestinationSelected: select,
                  height: 72,
                  destinations: List.generate(
                    5,
                    (i) => NavigationDestination(
                      icon: Icon(icons[i]),
                      label: labels[i],
                    ),
                  ),
                ),
        );
      },
    );
  }

  Widget panel(List<Widget> kids, {bool hero = false}) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: hero ? forest : Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(26),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: kids,
    ),
  );
  Widget progress(List<Agenda> list, String title, String details) {
    final count = list.where((a) => a.state == StateOfTask.done).length;
    final ratio = list.isEmpty ? 0.0 : count / list.length;
    return panel([
      Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: type(13, lime)),
                const SizedBox(height: 7),
                Text(details, style: type(21, Colors.white)),
                gap,
                Text(
                  '$count dari ${list.length} selesai',
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          SizedBox.square(
            dimension: 74,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: ratio,
                    strokeCap: StrokeCap.round,
                    strokeWidth: 7,
                    color: lime,
                    backgroundColor: Colors.white24,
                  ),
                ),
                Text(
                  '${(100 * ratio).round()}%',
                  style: type(18, Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    ], hero: true);
  }

  List<Widget> timeline() {
    final now = DateTime.now(), list = p.today;
    final next = list
        .where((a) => a.finish.isAfter(now) && a.state == StateOfTask.pending)
        .firstOrNull;
    final filtered = list
        .where((a) => filter == 'Semua' || a.category == filter)
        .toList();
    return [
      progress(
        list,
        next == null
            ? 'AGENDA HARIAN'
            : next.begin.isAfter(now)
            ? 'BERIKUTNYA'
            : 'BERLANGSUNG',
        next == null
            ? (list.isEmpty
                  ? 'Hari ini masih kosong'
                  : 'Tidak ada agenda berikutnya')
            : '${clock(next.start)}  ${next.title}',
      ),
      if (list.isEmpty)
        panel([
          const Icon(Icons.wb_sunny_outlined, size: 44),
          gap,
          Text(
            'Mulai dari satu kegiatan',
            textAlign: TextAlign.center,
            style: type(20),
          ),
          const Text(
            'Tekan + Kegiatan untuk mengisi jadwal.',
            textAlign: TextAlign.center,
          ),
        ])
      else ...[
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final label in ['Semua', ...categories])
                Padding(
                  padding: const EdgeInsets.only(right: 7),
                  child: ChoiceChip(
                    label: Text(label),
                    selected: filter == label,
                    onSelected: (_) => setState(() => filter = label),
                  ),
                ),
            ],
          ),
        ),
        gap,
        if (filtered.isEmpty)
          const Text('Belum ada kegiatan untuk kategori ini.'),
        for (final t in filtered) task(t),
      ],
    ];
  }

  Widget task(Agenda t) {
    final done = t.state == StateOfTask.done,
        missed = t.state == StateOfTask.missed;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 16, right: 12),
          child: Column(
            children: [
              Text(clock(t.start), style: type(16)),
              Text(clock(t.end), style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
        Expanded(
          child: panel([
            InkWell(
              onTap: () => edit(t),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          t.category,
                          style: type(
                            13,
                            Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                      if (t.series != '') const Icon(Icons.repeat, size: 17),
                      if (t.priority == 2)
                        const Icon(
                          Icons.flag,
                          color: Color(0xffDB653B),
                          size: 18,
                        ),
                      const Icon(Icons.edit_outlined, size: 17),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    t.title,
                    style: type(18).copyWith(
                      decoration: done ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  if (t.place.isNotEmpty) Text(t.place),
                  if (t.note.isNotEmpty) Text(t.note),
                  if (missed) Text('Terlewat • ${t.reason}'),
                ],
              ),
            ),
            for (final x in t.items.entries)
              CheckboxListTile(
                dense: true,
                value: x.value,
                title: Text(x.key),
                contentPadding: EdgeInsets.zero,
                onChanged: (v) => guard(context, () => p.pack(t, x.key, v!)),
              ),
            Wrap(
              children: [
                TextButton.icon(
                  onPressed: () => guard(
                    context,
                    () => p.mark(
                      t,
                      done || missed ? StateOfTask.pending : StateOfTask.done,
                    ),
                  ),
                  icon: Icon(
                    done
                        ? Icons.check_circle
                        : missed
                        ? Icons.undo
                        : Icons.radio_button_unchecked,
                    size: 18,
                  ),
                  label: Text(
                    done
                        ? 'Selesai'
                        : missed
                        ? 'Buka kembali'
                        : 'Tandai selesai',
                  ),
                ),
                if (!done && !missed)
                  TextButton(
                    onPressed: () => skip(t),
                    child: const Text('Terlewat'),
                  ),
              ],
            ),
          ]),
        ),
      ],
    );
  }

  Future<void> skip(Agenda t) async {
    String reason = '';
    final value = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Alasan terlewat'),
        content: TextField(
          maxLength: 250,
          autofocus: true,
          onChanged: (v) => reason = v,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, reason),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (value != null && mounted)
      await guard(context, () => p.mark(t, StateOfTask.missed, value));
  }

  List<Widget> weekly() => [
    progress(
      p.week,
      'TUJUH HARI',
      '${p.week.where((a) => a.state == StateOfTask.missed).length} terlewat',
    ),
    for (int j = 0; j < 7; j++) dayRow(shift(p.monday, j)),
  ];
  Widget dayRow(DateTime d) {
    final tasks = p.on(d),
        total = tasks.fold<int>(0, (sum, a) => sum + a.end - a.start);
    return InkWell(
      onTap: () => choose(d, open: true),
      child: panel([
        Text(dateLabel(d), style: type(17)),
        Text('${tasks.length} agenda • ${total ~/ 60} jam ${total % 60} menit'),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: total / 1440,
          borderRadius: BorderRadius.circular(10),
          minHeight: 7,
        ),
        for (final a in tasks) Text('${clock(a.start)}   ${a.title}'),
      ]),
    );
  }

  static const questions = [
    'Apa yang berjalan baik?',
    'Apa yang perlu diperbaiki?',
    'Apa prioritas besok?',
  ];
  List<Widget> journal() => [
    progress(
      p.today,
      'REFLEKSI',
      '${p.today.where((t) => t.state == StateOfTask.missed).length} kegiatan terlewat',
    ),
    for (final a in p.today.where((t) => t.state == StateOfTask.missed))
      ListTile(title: Text(a.title), subtitle: Text(a.reason)),
    panel([
      for (int i = 0; i < 3; i++) ...[
        Text(questions[i], style: type(17)),
        Text(p.answers[i].isEmpty ? 'Belum diisi' : p.answers[i]),
        gap,
      ],
      FilledButton(onPressed: write, child: const Text('Tulis refleksi')),
    ]),
  ];
  Future<void> write() async {
    final data = [...p.answers];
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        scrollable: true,
        title: const Text('Refleksi harian'),
        content: Column(
          children: [
            for (int i = 0; i < 3; i++)
              TextFormField(
                initialValue: data[i],
                maxLines: 3,
                maxLength: 500,
                decoration: InputDecoration(
                  labelText: questions[i],
                  alignLabelWithHint: true,
                ),
                onChanged: (v) => data[i] = v.trim(),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) await guard(context, () => p.reflect(data));
  }

  List<Widget> focus() => [
    Text('Waktu fokus', style: type(30)),
    gap,
    panel([
      gap,
      Center(
        child: SizedBox.square(
          dimension: 210,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox.expand(
                child: CircularProgressIndicator(
                  value: p.seconds / 1500,
                  strokeCap: StrokeCap.round,
                  strokeWidth: 12,
                  color: lime,
                  backgroundColor: Colors.white24,
                ),
              ),
              Text(clock(p.seconds), style: type(48, Colors.white)),
            ],
          ),
        ),
      ),
      gap,
      gap,
      Text(
        p.seconds == 0
            ? 'Sesi selesai. Saatnya istirahat.'
            : '25 menit untuk satu tugas',
        textAlign: TextAlign.center,
        style: type(18, Colors.white),
      ),
      gap,
      FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: lime,
          foregroundColor: forest,
        ),
        onPressed: p.toggle,
        child: Text(
          p.target != null
              ? 'Jeda'
              : p.seconds == 1500
              ? 'Mulai'
              : 'Lanjutkan',
        ),
      ),
      TextButton(
        onPressed: p.reset,
        child: const Text('Atur ulang', style: TextStyle(color: Colors.white)),
      ),
    ], hero: true),
  ];
  List<Widget> profile() => [
    Text('Halo, ${p.name}', style: type(28)),
    gap,
    panel([
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Mode gelap'),
        value: Theme.of(context).brightness == Brightness.dark,
        onChanged: widget.theme,
      ),
      ListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Pengingat lokal'),
        subtitle: Text(
          p.enabled ? 'Notifikasi aktif' : 'Ketuk untuk memberi izin',
        ),
        trailing: const Icon(Icons.notifications_outlined),
        onTap: () => p.schedule(ask: true),
      ),
      TextButton(
        onPressed: () => guard(context, () async {
          await p.alarms.exact();
          await p.schedule();
        }),
        child: const Text('Izin alarm tepat waktu'),
      ),
      const Text(
        'Tanpa izin alarm tepat waktu, Android dapat menunda notifikasi. Pengingat tetap aktif setelah keluar.',
      ),
      gap,
      Text('Libur nasional Indonesia', style: type(17)),
      Text(
        'API Hari Libur • ${p.holidays[p.day.year]?.length ?? 0} tanggal tersimpan untuk ${p.day.year}',
      ),
      TextButton(
        onPressed: () => p.loadHolidays(p.day.year),
        child: const Text('Muat hari libur'),
      ),
      gap,
      OutlinedButton.icon(
        onPressed: widget.logout,
        icon: const Icon(Icons.logout),
        label: const Text('Keluar'),
      ),
    ]),
    const Center(
      child: Text('DailyPlan+   •   Kelompok 12   /   UNIDA Gontor'),
    ),
  ];
}
