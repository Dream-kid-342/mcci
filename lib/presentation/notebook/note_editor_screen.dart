import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/app_export.dart';
import 'note.dart';

enum EditorMode { write, preview, focus }

class NoteEditorScreen extends StatefulWidget {
  const NoteEditorScreen({
    super.key,
    this.note,
    this.initialTitle,
    this.initialScriptureRef,
  });

  final Note? note;
  final String? initialTitle;
  final String? initialScriptureRef;

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  late final Note _note;
  late final TextEditingController _title;
  late final TextEditingController _body;
  Timer? _autosave;
  EditorMode _mode = EditorMode.write;
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    _note = widget.note ??
        Note(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          title: widget.initialTitle ?? '',
          scriptureRef: widget.initialScriptureRef,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
    _title = TextEditingController(text: _note.title)..addListener(_touch);
    _body = TextEditingController(text: _note.body)..addListener(_touch);
  }

  void _touch() {
    _dirty = true;
    _autosave?.cancel();
    _autosave = Timer(const Duration(seconds: 2), _persist);
  }

  Future<void> _persist() async {
    if (!_dirty) return;
    _note
      ..title = _title.text.trim()
      ..body = _body.text;
    if (_note.title.isEmpty && _note.body.trim().isEmpty) return;
    await NotesRepo.instance.save(_note);
    _dirty = false;
  }

  @override
  void dispose() {
    _autosave?.cancel();
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<bool> _onLeave() async {
    await _persist();
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = _note.color == 0
        ? theme.scaffoldBackgroundColor
        : Color(noteColors[_note.color])
            .withValues(alpha: theme.brightness == Brightness.dark ? 0.16 : 1);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        await _onLeave();
        if (mounted) Navigator.pop(context);
      },
      child: Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          backgroundColor: bg,
          title: Text(widget.note == null ? 'New note' : 'Note'),
          actions: [
            IconButton(
              tooltip: 'Light / dark',
              icon: Icon(theme.brightness == Brightness.dark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined),
              onPressed: () => AppScope.of(context).toggle(context),
            ),
            IconButton(
              tooltip: 'Note colour',
              icon: const Icon(Icons.palette_outlined),
              onPressed: _pickColor,
            ),
            PopupMenuButton<String>(
              onSelected: (v) async {
                if (v == 'share') {
                  await _persist();
                  await Share.share(
                    '${_note.title}\n\n${_note.body}'
                    '${_note.scriptureRef != null ? '\n\n(${_note.scriptureRef})' : ''}',
                  );
                } else if (v == 'delete') {
                  await NotesRepo.instance.delete(_note.id);
                  if (mounted) Navigator.pop(context);
                }
              },
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'share', child: Text('Share')),
                if (widget.note != null)
                  const PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(46),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: SegmentedButton<EditorMode>(
                segments: const [
                  ButtonSegment(
                      value: EditorMode.write,
                      label: Text('Write'),
                      icon: Icon(Icons.edit_outlined, size: 16)),
                  ButtonSegment(
                      value: EditorMode.preview,
                      label: Text('Preview'),
                      icon: Icon(Icons.visibility_outlined, size: 16)),
                  ButtonSegment(
                      value: EditorMode.focus,
                      label: Text('Focus'),
                      icon: Icon(Icons.center_focus_strong, size: 16)),
                ],
                selected: {_mode},
                showSelectedIcon: false,
                onSelectionChanged: (v) => setState(() => _mode = v.first),
              ),
            ),
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(
                horizontal: _mode == EditorMode.focus ? 28 : 16, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_mode != EditorMode.focus)
                  TextField(
                    controller: _title,
                    readOnly: _mode == EditorMode.preview,
                    style: theme.textTheme.headlineSmall,
                    decoration: const InputDecoration(
                      hintText: 'Title',
                      border: InputBorder.none,
                      isCollapsed: true,
                    ),
                  ),
                if (_note.scriptureRef != null && _mode != EditorMode.focus)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Chip(
                      avatar: const Icon(Icons.menu_book, size: 15),
                      label: Text(_note.scriptureRef!),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                const SizedBox(height: 4),
                Expanded(
                  child: _mode == EditorMode.preview
                      ? SingleChildScrollView(
                          child: SelectableText(
                            _body.text.isEmpty
                                ? 'Nothing written yet.'
                                : _body.text,
                            style: theme.textTheme.bodyLarge
                                ?.copyWith(height: 1.55),
                          ),
                        )
                      : TextField(
                          controller: _body,
                          autofocus: widget.note == null,
                          maxLines: null,
                          expands: true,
                          textAlignVertical: TextAlignVertical.top,
                          keyboardType: TextInputType.multiline,
                          // Explicit full-contrast colour so typed text is
                          // never the muted grey it used to be.
                          style: theme.textTheme.bodyLarge?.copyWith(
                            height: 1.55,
                            color: theme.colorScheme.onSurface,
                          ),
                          decoration: const InputDecoration(
                            hintText: 'Start writing…',
                            border: InputBorder.none,
                            isCollapsed: true,
                          ),
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 6, bottom: 4),
                  child: Text(
                    '${_wordCount()} words · saved ${DateFormat('h:mm a').format(_note.updatedAt)}',
                    style: theme.textTheme.labelSmall,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  int _wordCount() => _body.text.trim().isEmpty
      ? 0
      : _body.text.trim().split(RegExp(r'\s+')).length;

  Future<void> _pickColor() async {
    final picked = await showModalBottomSheet<int>(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Wrap(
          spacing: 14,
          runSpacing: 14,
          children: List.generate(noteColors.length, (i) {
            return GestureDetector(
              onTap: () => Navigator.pop(context, i),
              child: CircleAvatar(
                radius: 20,
                backgroundColor: i == 0
                    ? Theme.of(context).colorScheme.surfaceContainerHighest
                    : Color(noteColors[i]),
                child: i == _note.color ? const Icon(Icons.check) : null,
              ),
            );
          }),
        ),
      ),
    );
    if (picked != null) {
      setState(() => _note.color = picked);
      _touch();
    }
  }
}
