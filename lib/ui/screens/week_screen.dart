import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/activity_repository.dart';
import '../../providers/agenda_provider.dart';

class WeekScreen extends StatefulWidget {
  const WeekScreen({super.key});

  @override
  State<WeekScreen> createState() => _WeekScreenState();
}

class _WeekScreenState extends State<WeekScreen> {
  final ActivityRepository _repo = ActivityRepository();
  DateTime _weekStart = _startOfWeek(DateTime.now());
  String? _selected;
  Map<String, int> _counts = {};

  static DateTime _startOfWeek(DateTime d) {
    return d.subtract(Duration(days: d.weekday - 1));
  }

  @override
  void initState() {
    super.initState();
    _selected = _fmt(DateTime.now());
    _loadCounts();
  }

  String _fmt(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _loadCounts() async {
    final map = <String, int>{};
    for (int i = 0; i < 7; i++) {
      final d = _weekStart.add(Duration(days: i));
      final list = await _repo.getByDate(_fmt(d));
      map[_fmt(d)] = list.length;
    }
    if (mounted) setState(() => _counts = map);
  }

  @override
  Widget build(BuildContext context) {
    final agenda = context.read<AgendaProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Minggu'),
        actions: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () {
              setState(() => _weekStart = _weekStart.subtract(const Duration(days: 7)));
              _loadCounts();
            },
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () {
              setState(() => _weekStart = _weekStart.add(const Duration(days: 7)));
              _loadCounts();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: List.generate(7, (i) {
                final d = _weekStart.add(Duration(days: i));
                final key = _fmt(d);
                final selected = key == _selected;
                return Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() => _selected = key);
                      agenda.setDate(key);
                    },
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: selected ? Theme.of(context).colorScheme.primary : null,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        children: [
                          Text(['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'][i], style: TextStyle(color: selected ? Colors.white : null, fontSize: 12)),
                          Text('${d.day}', style: TextStyle(color: selected ? Colors.white : null, fontWeight: FontWeight.bold)),
                          Text('${_counts[key] ?? 0}', style: TextStyle(color: selected ? Colors.white : null, fontSize: 11)),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          Expanded(
            child: Consumer<AgendaProvider>(
              builder: (ctx, p, _) {
                if (p.items.isEmpty) return const Center(child: Text('Tidak ada kegiatan'));
                return ListView.builder(
                  itemCount: p.items.length,
                  itemBuilder: (ctx, i) {
                    final a = p.items[i];
                    return ListTile(
                      title: Text(a.title),
                      subtitle: Text('${a.start} - ${a.end}'),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
