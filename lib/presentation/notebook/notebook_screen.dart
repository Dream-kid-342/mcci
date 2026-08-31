import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/app_export.dart';
import '../../widgets/ui.dart';
import 'note.dart';
import 'note_editor_screen.dart';

class NotebookScreen extends StatefulWidget {
  const NotebookScreen({super.key});

  @override
  State<NotebookScreen> createState() => _NotebookScreenState();
}

class _NotebookScreenState extends State<NotebookScreen> {
  List<Note> _notes = [];
  bool _loading = true;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final notes = await NotesRepo.instance.all();
    if (!mounted) return;
    setState(() {
      _notes = notes;
      _loading = false;
    });
  }

  List<Note> get _visible {
    if (_query.isEmpty) return _notes;
    final q = _query.toLowerCase();
    return _notes
        .where((n) =>
            n.title.toLowerCase().contains(q) ||
            n.body.toLowerCase().contains(q) ||
            (n.scriptureRef ?? '').toLowerCase().contains(q))
        .toList();
  }

  Future<void> _open([Note? note]) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => NoteEditorScreen(note: note)),
    );
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notebook'),
        actions: [
          IconButton(
            icon: Icon(theme.brightness == Brightness.dark
                ? Icons.light_mode_outlined
                : Icons.dark_mode_outlined),
            tooltip: 'Light / dark',
            onPressed: () => AppScope.of(context).toggle(context),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _open(),
        icon: const Icon(Icons.add),
        label: const Text('New note'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                if (_notes.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                    child: TextField(
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search),
                        hintText: 'Search notes',
                        isDense: true,
                      ),
                      onChanged: (v) => setState(() => _query = v.trim()),
                    ),
                  ),
                Expanded(
                  child: _visible.isEmpty
                      ? EmptyState(
                          icon: Icons.edit_note,
                          title: _notes.isEmpty
                              ? 'Your notebook is empty'
                              : 'No matching notes',
                          message: _notes.isEmpty
                              ? 'Notes are saved on this phone only.'
                              : null,
                          action: _notes.isEmpty
                              ? FilledButton.icon(
                                  onPressed: () => _open(),
                                  icon: const Icon(Icons.add),
                                  label: const Text('Write your first note'),
                                )
                              : null,
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                            childAspectRatio: 0.82,
                          ),
                          itemCount: _visible.length,
                          itemBuilder: (_, i) {
                            final n = _visible[i];
                            return _NoteCard(
                              note: n,
                              onTap: () => _open(n),
                              onDelete: () async {
                                await NotesRepo.instance.delete(n.id);
                                _load();
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text('Note deleted')),
                                  );
                                }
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

class _NoteCard extends StatelessWidget {
  const _NoteCard(
      {required this.note, required this.onTap, required this.onDelete});
  final Note note;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tinted = note.color != 0;
    final bg = tinted
        ? Color(noteColors[note.color])
            .withValues(alpha: theme.brightness == Brightness.dark ? 0.20 : 1)
        : theme.colorScheme.surface;

    return Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: theme.colorScheme.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onDelete,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (note.title.isNotEmpty)
                Text(note.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall),
              const SizedBox(height: 6),
              Expanded(
                child: Text(
                  note.body.isEmpty ? '(empty)' : note.body,
                  maxLines: 7,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.colorScheme.onSurface),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  if (note.scriptureRef != null) ...[
                    Icon(Icons.menu_book,
                        size: 12, color: theme.colorScheme.primary),
                    const SizedBox(width: 4),
                  ],
                  Expanded(
                    child: Text(
                      note.scriptureRef ??
                          DateFormat('d MMM').format(note.updatedAt),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
