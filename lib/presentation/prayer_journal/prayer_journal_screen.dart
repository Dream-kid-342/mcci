import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/app_export.dart';
import '../../widgets/ui.dart';

class PrayerJournalScreen extends StatefulWidget {
  const PrayerJournalScreen({super.key});

  @override
  State<PrayerJournalScreen> createState() => _PrayerJournalScreenState();
}

class _PrayerJournalScreenState extends State<PrayerJournalScreen> {
  List<Map<String, Object?>> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final rows = await LocalStore.instance
        .query('prayer_journal', orderBy: 'answered ASC, updated_at DESC');
    if (!mounted) return;
    setState(() {
      _items = rows;
      _loading = false;
    });
  }

  Future<void> _edit([Map<String, Object?>? row]) async {
    final titleCtrl =
        TextEditingController(text: (row?['title'] ?? '') as String);
    final bodyCtrl =
        TextEditingController(text: (row?['body'] ?? '') as String);
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(row == null ? 'New prayer' : 'Edit prayer',
                style: Theme.of(ctx).textTheme.titleMedium),
            const SizedBox(height: 12),
            TextField(
              controller: titleCtrl,
              autofocus: true,
              decoration:
                  const InputDecoration(labelText: 'What are you praying for?'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: bodyCtrl,
              maxLines: 4,
              decoration:
                  const InputDecoration(labelText: 'Details (optional)'),
            ),
            const SizedBox(height: 14),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (saved != true || titleCtrl.text.trim().isEmpty) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    await LocalStore.instance.upsert('prayer_journal', {
      'id': row?['id'] ?? DateTime.now().microsecondsSinceEpoch.toString(),
      'title': titleCtrl.text.trim(),
      'body': bodyCtrl.text.trim(),
      'answered': row?['answered'] ?? 0,
      'created_at': row?['created_at'] ?? now,
      'updated_at': now,
    });
    _load();
  }

  Future<void> _toggleAnswered(Map<String, Object?> row) async {
    await LocalStore.instance.upsert('prayer_journal', {
      ...row,
      'answered': (row['answered'] == 1) ? 0 : 1,
      'updated_at': DateTime.now().millisecondsSinceEpoch,
    });
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Prayer journal')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _edit(),
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
              ? EmptyState(
                  icon: Icons.favorite_border,
                  title: 'No prayers yet',
                  message: 'Kept privately on this phone.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                  itemCount: _items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final row = _items[i];
                    final answered = row['answered'] == 1;
                    return Dismissible(
                      key: ValueKey(row['id']),
                      background: Container(
                        color: theme.colorScheme.error,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      direction: DismissDirection.endToStart,
                      onDismissed: (_) async {
                        await LocalStore.instance
                            .deleteById('prayer_journal', row['id'] as String);
                        _load();
                      },
                      child: Card(
                        child: ListTile(
                          onTap: () => _edit(row),
                          leading: IconButton(
                            icon: Icon(answered
                                ? Icons.check_circle
                                : Icons.circle_outlined),
                            color: answered ? theme.colorScheme.tertiary : null,
                            onPressed: () => _toggleAnswered(row),
                          ),
                          title: Text(
                            row['title'] as String,
                            style: answered
                                ? theme.textTheme.titleSmall?.copyWith(
                                    decoration: TextDecoration.lineThrough,
                                    color: theme.colorScheme.onSurfaceVariant)
                                : theme.textTheme.titleSmall,
                          ),
                          subtitle: Text(
                            (row['body'] as String).isEmpty
                                ? DateFormat('d MMM y').format(
                                    DateTime.fromMillisecondsSinceEpoch(
                                        row['created_at'] as int))
                                : row['body'] as String,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
