import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/app_export.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key, required this.gate});
  final AdminGateService gate;

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final _catalog = CatalogService.instance;
  bool _loading = true;
  LiveConfig _live = const LiveConfig();
  List<Sermon> _sermons = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    _live = await _catalog.getLiveConfig();
    _sermons = await _catalog.getSermons();
    if (mounted) setState(() => _loading = false);
  }

  Future<String?> _ensureKey() async {
    if (widget.gate.hasAdminKey) return widget.gate.adminKey;
    final controller = TextEditingController();
    final key = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Admin key'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Enter the shared admin key that was set when the church '
              'Supabase project was configured. It is stored on this device only.',
              style: Theme.of(ctx).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              decoration: const InputDecoration(labelText: 'Admin key'),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, controller.text.trim()),
              child: const Text('Save')),
        ],
      ),
    );
    if (key == null || key.isEmpty) return null;
    await widget.gate.setAdminKey(key);
    return key;
  }

  void _toast(String msg, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: error ? Theme.of(context).colorScheme.error : null,
    ));
  }

  Future<void> _editLive() async {
    final key = await _ensureKey();
    if (key == null) return;
    final result = await showModalBottomSheet<LiveConfig>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _LiveEditor(current: _live),
    );
    if (result == null) return;
    try {
      final updated = await _catalog.setLive(result, key);
      setState(() => _live = updated);
      _toast('Livestream updated');
    } catch (e) {
      _toast('Failed: $e', error: true);
    }
  }

  Future<void> _editSermon([Sermon? sermon]) async {
    final key = await _ensureKey();
    if (key == null) return;
    final result = await showModalBottomSheet<Sermon>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _SermonEditor(current: sermon),
    );
    if (result == null) return;
    try {
      await _catalog.upsertSermon(result, key);
      _toast('Sermon saved');
      _load();
    } catch (e) {
      _toast('Failed: $e', error: true);
    }
  }

  Future<void> _deleteSermon(Sermon sermon) async {
    final key = await _ensureKey();
    if (key == null) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete sermon?'),
        content: Text('"${sermon.title}" will be removed for everyone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Delete')),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      await _catalog.deleteSermon(sermon.id, key);
      _toast('Deleted');
      _load();
    } catch (e) {
      _toast('Failed: $e', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin'),
        actions: [
          IconButton(
            tooltip: 'Change admin key',
            icon: const Icon(Icons.vpn_key_outlined),
            onPressed: () async {
              await widget.gate.setAdminKey('');
              await _ensureKey();
            },
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _card(
                    theme,
                    title: 'Livestream',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _kv('Status', _live.status.toUpperCase()),
                        _kv('Facebook URL', _live.liveUrl ?? '—'),
                        _kv(
                          'Next service',
                          _live.nextService == null
                              ? '—'
                              : DateFormat('EEE d MMM, h:mm a')
                                  .format(_live.nextService!.toLocal()),
                        ),
                        const SizedBox(height: 8),
                        FilledButton.tonalIcon(
                          onPressed: _editLive,
                          icon: const Icon(Icons.edit),
                          label: const Text('Edit livestream'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Text('Sermons (${_sermons.length})',
                          style: theme.textTheme.titleMedium),
                      const Spacer(),
                      FilledButton.icon(
                        onPressed: () => _editSermon(),
                        icon: const Icon(Icons.add),
                        label: const Text('Add'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (_sermons.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text('No sermons yet. Tap Add to post one.',
                          style: theme.textTheme.bodyMedium),
                    ),
                  ..._sermons.map((s) => Card(
                        child: ListTile(
                          title: Text(s.title),
                          subtitle: Text([
                            if (s.speaker != null) s.speaker,
                            if (s.servedOn != null)
                              DateFormat('d MMM y').format(s.servedOn!),
                            if (s.hasAudio) 'audio',
                            if (s.hasVideo) 'video',
                          ].whereType<String>().join(' · ')),
                          trailing: PopupMenuButton<String>(
                            onSelected: (v) =>
                                v == 'edit' ? _editSermon(s) : _deleteSermon(s),
                            itemBuilder: (_) => const [
                              PopupMenuItem(value: 'edit', child: Text('Edit')),
                              PopupMenuItem(
                                  value: 'delete', child: Text('Delete')),
                            ],
                          ),
                        ),
                      )),
                  const SizedBox(height: 40),
                ],
              ),
            ),
    );
  }

  Widget _card(ThemeData theme,
          {required String title, required Widget child}) =>
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.titleMedium),
              const SizedBox(height: 10),
              child,
            ],
          ),
        ),
      );

  Widget _kv(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
                width: 110,
                child: Text(k, style: Theme.of(context).textTheme.bodySmall)),
            Expanded(
                child: Text(v, style: Theme.of(context).textTheme.bodyMedium)),
          ],
        ),
      );
}

class _LiveEditor extends StatefulWidget {
  const _LiveEditor({required this.current});
  final LiveConfig current;
  @override
  State<_LiveEditor> createState() => _LiveEditorState();
}

class _LiveEditorState extends State<_LiveEditor> {
  late final _url = TextEditingController(text: widget.current.liveUrl ?? '');
  late final _title = TextEditingController(text: widget.current.title ?? '');
  late String _status = widget.current.status;
  late DateTime? _next = widget.current.nextService;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Livestream', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          TextField(
            controller: _url,
            decoration: const InputDecoration(
              labelText: 'Facebook Live / video URL',
              hintText: 'https://www.facebook.com/…/videos/…',
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _title,
            decoration: const InputDecoration(labelText: 'Service title'),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: _status,
            decoration: const InputDecoration(labelText: 'Status'),
            items: const [
              DropdownMenuItem(value: 'offline', child: Text('Offline')),
              DropdownMenuItem(value: 'scheduled', child: Text('Scheduled')),
              DropdownMenuItem(value: 'live', child: Text('Live now')),
            ],
            onChanged: (v) => setState(() => _status = v ?? 'offline'),
          ),
          const SizedBox(height: 10),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Next service'),
            subtitle: Text(_next == null
                ? 'Not set'
                : DateFormat('EEE d MMM, h:mm a').format(_next!.toLocal())),
            trailing: const Icon(Icons.event),
            onTap: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: _next ?? DateTime.now(),
                firstDate: DateTime.now().subtract(const Duration(days: 1)),
                lastDate: DateTime.now().add(const Duration(days: 365)),
              );
              if (date == null) return;
              if (!context.mounted) return;
              final time = await showTimePicker(
                context: context,
                initialTime: const TimeOfDay(hour: 10, minute: 0),
              );
              setState(() => _next = DateTime(date.year, date.month, date.day,
                  time?.hour ?? 10, time?.minute ?? 0));
            },
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () => Navigator.pop(
              context,
              LiveConfig(
                liveUrl: _url.text.trim().isEmpty ? null : _url.text.trim(),
                status: _status,
                title: _title.text.trim().isEmpty ? null : _title.text.trim(),
                nextService: _next,
              ),
            ),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

class _SermonEditor extends StatefulWidget {
  const _SermonEditor({this.current});
  final Sermon? current;
  @override
  State<_SermonEditor> createState() => _SermonEditorState();
}

class _SermonEditorState extends State<_SermonEditor> {
  late final _title = TextEditingController(text: widget.current?.title ?? '');
  late final _speaker =
      TextEditingController(text: widget.current?.speaker ?? '');
  late final _scripture =
      TextEditingController(text: widget.current?.scripture ?? '');
  late final _desc =
      TextEditingController(text: widget.current?.description ?? '');
  late final _audio =
      TextEditingController(text: widget.current?.audioUrl ?? '');
  late final _video =
      TextEditingController(text: widget.current?.videoUrl ?? '');
  late final _thumb =
      TextEditingController(text: widget.current?.thumbnailUrl ?? '');
  late DateTime _date = widget.current?.servedOn ?? DateTime.now();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.current == null ? 'Add sermon' : 'Edit sermon',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            _field(_title, 'Title'),
            _field(_speaker, 'Speaker'),
            _field(_scripture, 'Scripture (e.g. John 3:16)'),
            _field(_desc, 'Description', lines: 3),
            _field(_audio, 'Audio URL (mp3)'),
            _field(_video, 'Video URL (mp4 / direct link)'),
            _field(_thumb, 'Thumbnail image URL'),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Date preached'),
              subtitle: Text(DateFormat('d MMM y').format(_date)),
              trailing: const Icon(Icons.event),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: DateTime(2015),
                  lastDate: DateTime.now().add(const Duration(days: 7)),
                );
                if (picked != null) setState(() => _date = picked);
              },
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                if (_title.text.trim().isEmpty) return;
                Navigator.pop(
                  context,
                  Sermon(
                    id: widget.current?.id ?? '',
                    title: _title.text.trim(),
                    speaker: _speaker.text.trim().isEmpty
                        ? null
                        : _speaker.text.trim(),
                    servedOn: _date,
                    scripture: _scripture.text.trim().isEmpty
                        ? null
                        : _scripture.text.trim(),
                    description:
                        _desc.text.trim().isEmpty ? null : _desc.text.trim(),
                    audioUrl:
                        _audio.text.trim().isEmpty ? null : _audio.text.trim(),
                    videoUrl:
                        _video.text.trim().isEmpty ? null : _video.text.trim(),
                    thumbnailUrl:
                        _thumb.text.trim().isEmpty ? null : _thumb.text.trim(),
                  ),
                );
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String label, {int lines = 1}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: TextField(
          controller: c,
          maxLines: lines,
          decoration: InputDecoration(labelText: label),
        ),
      );
}
