import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/tips_provider.dart';
import '../../providers/quote_provider.dart';

class TipsScreen extends StatefulWidget {
  const TipsScreen({super.key});

  @override
  State<TipsScreen> createState() => _TipsScreenState();
}

class _TipsScreenState extends State<TipsScreen> {
  final _scroll = ScrollController();

  void _onScroll() {
    if (!_scroll.hasClients) return;
    if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 200) {
      context.read<TipsProvider>().loadMore();
    }
  }

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<TipsProvider>().loadMore();
      context.read<QuoteProvider>().load();
    });
  }

  @override
  void dispose() {
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<TipsProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Tips')),
      body: Column(
        children: [
          Consumer<QuoteProvider>(
            builder: (ctx, q, _) {
              if (q.loading && q.quote == null) {
                return const Padding(
                  padding: EdgeInsets.all(12),
                  child: LinearProgressIndicator(),
                );
              }
              if (q.quote == null) return const SizedBox.shrink();
              return Card(
                margin: const EdgeInsets.all(8),
                color: Theme.of(ctx).colorScheme.surfaceContainerHighest,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Kutipan dari internet',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(q.quote!),
                      if (q.author != null && q.author!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          '- ${q.author}',
                          style: const TextStyle(fontStyle: FontStyle.italic),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              itemCount: p.items.length + 1,
              itemBuilder: (ctx, i) {
                if (i == p.items.length) {
                  if (p.loading) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }
                  if (!p.hasMore) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Text('Selesai'),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                }
                final item = p.items[i];
                return Card(
                  margin: const EdgeInsets.all(8),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['title'].toString(),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(item['body'].toString()),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}