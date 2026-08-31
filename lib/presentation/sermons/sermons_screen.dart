import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/app_export.dart';
import '../../widgets/ui.dart';
import 'sermon_detail_screen.dart';

class SermonsScreen extends StatefulWidget {
  const SermonsScreen({super.key});

  @override
  State<SermonsScreen> createState() => _SermonsScreenState();
}

enum _Filter { all, audio, video, downloaded }

class _SermonsScreenState extends State<SermonsScreen> {
  bool _loading = true;
  List<Sermon> _all = [];
  Set<String> _downloadedIds = {};
  _Filter _filter = _Filter.all;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final sermons = await CatalogService.instance.getSermons();
    final downloads = await MediaDownloadService.instance.all();
    if (!mounted) return;
    setState(() {
      _all = sermons;
      _downloadedIds = downloads.map((d) => d.id.split('::').first).toSet();
      _loading = false;
    });
  }

  List<Sermon> get _visible {
    return _all.where((s) {
      if (_query.isNotEmpty) {
        final q = _query.toLowerCase();
        if (!s.title.toLowerCase().contains(q) &&
            !(s.speaker ?? '').toLowerCase().contains(q) &&
            !(s.scripture ?? '').toLowerCase().contains(q)) {
          return false;
        }
      }
      return switch (_filter) {
        _Filter.all => true,
        _Filter.audio => s.hasAudio,
        _Filter.video => s.hasVideo,
        _Filter.downloaded => _downloadedIds.contains(s.id),
      };
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text('Sermons'), automaticallyImplyLeading: false),
      body: RefreshIndicator(
        onRefresh: _load,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: TextField(
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: 'Search title, speaker, scripture',
                  isDense: true,
                ),
                onChanged: (v) => setState(() => _query = v.trim()),
              ),
            ),
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  for (final f in _Filter.values)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ChoiceChip(
                        label: Text(switch (f) {
                          _Filter.all => 'All',
                          _Filter.audio => 'Audio',
                          _Filter.video => 'Video',
                          _Filter.downloaded => 'Downloaded',
                        }),
                        selected: _filter == f,
                        onSelected: (_) => setState(() => _filter = f),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _visible.isEmpty
                      ? ListView(children: [
                          const SizedBox(height: 80),
                          EmptyState(
                            icon: Icons.headphones_outlined,
                            title: _all.isEmpty
                                ? 'No sermons yet'
                                : 'Nothing matches',
                            message: _all.isEmpty
                                ? 'Sermons the church posts will appear here.'
                                : 'Try a different search or filter.',
                          ),
                        ])
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                          itemCount: _visible.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (_, i) {
                            final s = _visible[i];
                            return _SermonTile(
                              sermon: s,
                              downloaded: _downloadedIds.contains(s.id),
                              onTap: () async {
                                await Navigator.of(context).push(
                                  MaterialPageRoute(
                                      builder: (_) =>
                                          SermonDetailScreen(sermon: s)),
                                );
                                _load();
                              },
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SermonTile extends StatelessWidget {
  const _SermonTile({
    required this.sermon,
    required this.downloaded,
    required this.onTap,
  });
  final Sermon sermon;
  final bool downloaded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: CustomImageWidget(
                  imageUrl: sermon.thumbnailUrl,
                  width: 96,
                  height: 72,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(sermon.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall),
                    const SizedBox(height: 3),
                    Text(
                      [
                        if (sermon.speaker != null) sermon.speaker!,
                        if (sermon.servedOn != null)
                          DateFormat('d MMM y').format(sermon.servedOn!),
                      ].join(' · '),
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        if (sermon.hasAudio)
                          _pill(theme, Icons.headphones, 'Audio'),
                        if (sermon.hasVideo)
                          _pill(theme, Icons.play_circle_outline, 'Video'),
                        if (downloaded)
                          _pill(theme, Icons.download_done, 'Offline'),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pill(ThemeData theme, IconData icon, String label) => Container(
        margin: const EdgeInsets.only(right: 6),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: theme.colorScheme.outline),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 13, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 4),
          Text(label, style: theme.textTheme.labelSmall),
        ]),
      );
}
