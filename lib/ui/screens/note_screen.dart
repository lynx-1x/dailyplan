import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/note_provider.dart';
import '../../providers/agenda_provider.dart';

class NoteScreen extends StatefulWidget {
  const NoteScreen({super.key});

  @override
  State<NoteScreen> createState() => _NoteScreenState();
}

class _NoteScreenState extends State<NoteScreen> {
  final _good = TextEditingController();
  final _improve = TextEditingController();
  final _tomorrow = TextEditingController();

  @override
  void initState() {
    super.initState();
    final date = context.read<AgendaProvider>().date;
    context.read<NoteProvider>().load(date).then((_) {
      if (!mounted) return;
      final n = context.read<NoteProvider>().note;
      if (n != null) {
        _good.text = n.good;
        _improve.text = n.improve;
        _tomorrow.text = n.tomorrow;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final noteP = context.watch<NoteProvider>();
    final agendaP = context.watch<AgendaProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Catatan Harian')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Ringkasan: ${noteP.done} dari ${noteP.total} selesai'),
          const SizedBox(height: 12),
          TextField(controller: _good, decoration: const InputDecoration(labelText: 'Apa yang berjalan baik?', border: OutlineInputBorder())),
          const SizedBox(height: 12),
          TextField(controller: _improve, decoration: const InputDecoration(labelText: 'Apa yang perlu diperbaiki?', border: OutlineInputBorder())),
          const SizedBox(height: 12),
          TextField(controller: _tomorrow, decoration: const InputDecoration(labelText: 'Rencana besok', border: OutlineInputBorder())),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () async {
              await noteP.save(agendaP.date, _good.text, _improve.text, _tomorrow.text);
              if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tersimpan')));
            },
            child: const Text('Simpan dan Tutup Hari'),
          ),
        ],
      ),
    );
  }
}
