import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/routine.dart';
import '../../providers/routine_provider.dart';

class RoutineScreen extends StatelessWidget {
  const RoutineScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<RoutineProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Rutinitas')),
      body: p.items.isEmpty
          ? const Center(child: Text('Belum ada rutinitas'))
          : ListView.builder(
              itemCount: p.items.length,
              itemBuilder: (ctx, i) {
                final r = p.items[i];
                return SwitchListTile(
                  title: Text(r.title),
                  subtitle: Text('${r.start} - ${r.end} · ${r.repeatType}'),
                  value: r.active == 1,
                  onChanged: (v) => p.toggle(r.id, v),
                  secondary: IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => p.remove(r.id),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(context, p),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showForm(BuildContext context, RoutineProvider p) {
    final titleCtrl = TextEditingController();
    final startCtrl = TextEditingController(text: '05:30');
    final endCtrl = TextEditingController(text: '06:00');
    String repeat = 'daily';
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tambah Rutinitas'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Nama')),
            TextField(controller: startCtrl, decoration: const InputDecoration(labelText: 'Mulai (HH:mm)')),
            TextField(controller: endCtrl, decoration: const InputDecoration(labelText: 'Selesai (HH:mm)')),
            DropdownButton<String>(
              value: repeat,
              items: const [
                DropdownMenuItem(value: 'daily', child: Text('Harian')),
                DropdownMenuItem(value: 'weekday', child: Text('Hari kerja')),
                DropdownMenuItem(value: 'weekly', child: Text('Mingguan')),
              ],
              onChanged: (v) => repeat = v ?? 'daily',
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              p.add(Routine(
                id: '',
                title: titleCtrl.text.trim(),
                start: startCtrl.text.trim(),
                end: endCtrl.text.trim(),
                repeatType: repeat,
              ));
              Navigator.pop(ctx);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }
}
