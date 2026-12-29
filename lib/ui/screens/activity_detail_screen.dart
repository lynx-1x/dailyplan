import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/activity.dart';
import '../../providers/agenda_provider.dart';
import 'activity_form_screen.dart';

class ActivityDetailScreen extends StatelessWidget {
  final Activity activity;
  const ActivityDetailScreen({super.key, required this.activity});

  @override
  Widget build(BuildContext context) {
    final p = context.read<AgendaProvider>();
    return Scaffold(
      appBar: AppBar(
        title: Text(activity.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ActivityFormScreen(activity: activity)),
            ).then((_) => p.load()),
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () async {
              await p.remove(activity.id);
              if (context.mounted) Navigator.pop(context);
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${activity.start} - ${activity.end}', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text('Kategori: ${activity.category}'),
            if (activity.location.isNotEmpty) Text('Lokasi: ${activity.location}'),
            if (activity.note.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(activity.note),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                ElevatedButton(
                  onPressed: () async {
                    await p.markDone(activity.id);
                    if (context.mounted) Navigator.pop(context);
                  },
                  child: const Text('Tandai Selesai'),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: () async {
                    final reason = await _askReason(context);
                    if (reason == null) return;
                    await p.skip(activity.id, reason);
                    if (context.mounted) Navigator.pop(context);
                  },
                  child: const Text('Lewati'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<String?> _askReason(BuildContext context) {
    final ctrl = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Alasan melewatkan'),
        content: TextField(controller: ctrl, decoration: const InputDecoration(hintText: 'Alasan')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, ctrl.text), child: const Text('Simpan')),
        ],
      ),
    );
  }
}
