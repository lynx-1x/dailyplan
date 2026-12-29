import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../providers/agenda_provider.dart';
import 'activity_detail_screen.dart';
import 'activity_form_screen.dart';
import 'settings_screen.dart';

class AgendaScreen extends StatelessWidget {
  const AgendaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AgendaProvider>();
    final date = p.date;
    final dt = DateTime.parse(date);
    return Scaffold(
      appBar: AppBar(
        title: Text(DateFormat('EEEE, d MMM', 'id_ID').format(dt)),
        actions: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () {
              final d = dt.subtract(const Duration(days: 1));
              p.setDate(_fmt(d));
            },
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () {
              final d = dt.add(const Duration(days: 1));
              p.setDate(_fmt(d));
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
        ],
      ),
      body: p.loading
          ? const Center(child: CircularProgressIndicator())
          : p.items.isEmpty
              ? const Center(child: Text('Belum ada kegiatan'))
              : ListView.builder(
                  itemCount: p.items.length,
                  itemBuilder: (ctx, i) {
                    final a = p.items[i];
                    return ListTile(
                      leading: CircleAvatar(child: Text(a.start)),
                      title: Text(a.title),
                      subtitle: Text('${a.start} - ${a.end} · ${a.category}'),
                      trailing: Icon(
                        a.status == 'done'
                            ? Icons.check_circle
                            : a.status == 'skipped'
                                ? Icons.cancel
                                : Icons.radio_button_unchecked,
                        color: a.status == 'done' ? Colors.green : null,
                      ),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => ActivityDetailScreen(activity: a)),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ActivityFormScreen(date: date)),
        ).then((_) => p.load()),
        child: const Icon(Icons.add),
      ),
    );
  }

  String _fmt(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
