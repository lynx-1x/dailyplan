import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/activity.dart';
import '../../providers/agenda_provider.dart';

class ActivityFormScreen extends StatefulWidget {
  final String? date;
  final Activity? activity;
  const ActivityFormScreen({super.key, this.date, this.activity});

  @override
  State<ActivityFormScreen> createState() => _ActivityFormScreenState();
}

class _ActivityFormScreenState extends State<ActivityFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _title;
  late TextEditingController _location;
  late TextEditingController _note;
  late String _date;
  TimeOfDay _start = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay _end = const TimeOfDay(hour: 9, minute: 0);
  String _category = 'Umum';
  int _reminder = 15;
  String? _error;

  @override
  void initState() {
    super.initState();
    final a = widget.activity;
    _title = TextEditingController(text: a?.title ?? '');
    _location = TextEditingController(text: a?.location ?? '');
    _note = TextEditingController(text: a?.note ?? '');
    _date = a?.date ?? widget.date ?? _today();
    if (a != null) {
      _start = _parse(a.start);
      _end = _parse(a.end);
      _category = a.category;
      _reminder = a.reminder;
    }
  }

  String _today() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  TimeOfDay _parse(String s) {
    final parts = s.split(':');
    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }

  String _fmtTime(TimeOfDay t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final p = context.read<AgendaProvider>();
    final editing = widget.activity != null;
    return Scaffold(
      appBar: AppBar(title: Text(editing ? 'Ubah Kegiatan' : 'Tambah Kegiatan')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'Nama kegiatan'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () async {
                      final d = await showDatePicker(
                        context: context,
                        initialDate: DateTime.parse(_date),
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2030),
                      );
                      if (d != null) setState(() => _date = '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}');
                    },
                    child: Text(_date),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () async {
                      final t = await showTimePicker(context: context, initialTime: _start);
                      if (t != null) setState(() => _start = t);
                    },
                    child: Text('Mulai ${_fmtTime(_start)}'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () async {
                      final t = await showTimePicker(context: context, initialTime: _end);
                      if (t != null) setState(() => _end = t);
                    },
                    child: Text('Selesai ${_fmtTime(_end)}'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _category,
              items: ['Umum', 'Kuliah', 'Tugas', 'Rapat', 'Pribadi', 'Lainnya']
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => setState(() => _category = v ?? 'Umum'),
              decoration: const InputDecoration(labelText: 'Kategori'),
            ),
            const SizedBox(height: 12),
            TextFormField(controller: _location, decoration: const InputDecoration(labelText: 'Lokasi')),
            const SizedBox(height: 12),
            TextFormField(controller: _note, decoration: const InputDecoration(labelText: 'Catatan')),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              initialValue: _reminder,
              items: [0, 5, 10, 15, 30, 60]
                  .map((m) => DropdownMenuItem(value: m, child: Text(m == 0 ? 'Tanpa pengingat' : '$m menit sebelum')))
                  .toList(),
              onChanged: (v) => setState(() => _reminder = v ?? 0),
              decoration: const InputDecoration(labelText: 'Pengingat'),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: const TextStyle(color: Colors.red)),
            ],
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () async {
                if (!_formKey.currentState!.validate()) return;
                final start = _fmtTime(_start);
                final end = _fmtTime(_end);
                if (start.compareTo(end) >= 0) {
                  setState(() => _error = 'Jam selesai harus setelah jam mulai');
                  return;
                }
                final a = Activity(
                  id: widget.activity?.id ?? '',
                  title: _title.text.trim(),
                  date: _date,
                  start: start,
                  end: end,
                  category: _category,
                  location: _location.text.trim(),
                  note: _note.text.trim(),
                  reminder: _reminder,
                  createdAt: widget.activity?.createdAt ?? DateTime.now().toIso8601String(),
                );
                String? err;
                if (editing) {
                  err = await p.update(a);
                } else {
                  err = await p.add(a);
                }
                if (err != null) {
                  setState(() => _error = err);
                  return;
                }
                if (context.mounted) Navigator.pop(context);
              },
              child: Text(editing ? 'Simpan' : 'Tambah'),
            ),
          ],
        ),
      ),
    );
  }
}
