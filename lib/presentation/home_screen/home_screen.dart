import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/app_export.dart';
import '../../main.dart' show ProfileScope;
import '../../widgets/ui.dart';
import '../admin/admin_pin_screen.dart';
import '../notebook/notebook_screen.dart';
import '../prayer_journal/prayer_journal_screen.dart';
import '../profile_screen/profile_screen.dart';
import '../sermons/sermon_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.onOpenTab,
    required this.onRefreshLive,
  });

  final ValueChanged<int> onOpenTab;
  final Future<void> Function() onRefreshLive;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _loading = true;
  List<Sermon> _sermons = [];
  LiveConfig _live = const LiveConfig();

  final _logoTaps = <DateTime>[];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final results = await Future.wait([
      CatalogService.instance.getSermons(),
      CatalogService.instance.getLiveConfig(),
    ]);
    if (!mounted) return;
    setState(() {
      _sermons = (results[0] as List<Sermon>).take(6).toList();
      _live = results[1] as LiveConfig;
      _loading = false;
    });
  }

  void _onLogoTap() {
    final now = DateTime.now();
    _logoTaps.add(now);
    _logoTaps
        .removeWhere((t) => now.difference(t) > const Duration(seconds: 3));
    if (_logoTaps.length >= 5) {
      _logoTaps.clear();
      openAdmin(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final profile = ProfileScope.of(context).profile;
    final greetingName =
        profile.name.trim().isEmpty ? 'friend' : profile.name.split(' ').first;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () async {
            await _load();
            await widget.onRefreshLive();
          },
          child: ListView(
            padding: const EdgeInsets.only(bottom: 28),
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: _onLogoTap,
                      child: Image.asset('assets/images/logo.png',
                          width: 40, height: 40),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_greeting(), style: theme.textTheme.bodySmall),
                          Text('Hi, $greetingName',
                              style: theme.textTheme.titleMedium),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const ProfileScreen()),
                      ),
                      icon: Avatar(
                        name: profile.name,
                        radius: 18,
                        imageProvider: profile.photo != null
                            ? FileImage(profile.photo!)
                            : null,
                      ),
                    ),
                  ],
                ),
              ),

              if (_loading)
                const Padding(
                  padding: EdgeInsets.only(top: 80),
                  child: Center(child: CircularProgressIndicator()),
                )
              else ...[
                _liveCard(theme),
                SectionHeader(
                  'Recent sermons',
                  onSeeAll: () => widget.onOpenTab(2),
                ),
                if (_sermons.isEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: Text('No sermons posted yet.',
                        style: theme.textTheme.bodyMedium),
                  )
                else
                  SizedBox(
                    height: 186,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _sermons.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (_, i) => _sermonCard(theme, _sermons[i]),
                    ),
                  ),
                const SectionHeader('Quick access'),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 2.6,
                    children: [
                      _quick(theme, Icons.menu_book_rounded, 'Bible',
                          () => widget.onOpenTab(3)),
                      _quick(theme, Icons.edit_note_rounded, 'Notebook', () {
                        Navigator.of(context).push(MaterialPageRoute(
                            builder: (_) => const NotebookScreen()));
                      }),
                      _quick(theme, Icons.favorite_rounded, 'Prayer journal',
                          () {
                        Navigator.of(context).push(MaterialPageRoute(
                            builder: (_) => const PrayerJournalScreen()));
                      }),
                      _quick(theme, Icons.volunteer_activism_rounded, 'Give',
                          () => widget.onOpenTab(4)),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  Widget _liveCard(ThemeData theme) {
    final live = _live.isLive;
    final next = _live.nextService;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Material(
        color: live
            ? theme.colorScheme.primary
            : theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => widget.onOpenTab(1),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  live ? Icons.sensors_rounded : Icons.live_tv_outlined,
                  color: live
                      ? theme.colorScheme.onPrimary
                      : theme.colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        live ? 'We are live now' : 'Next service',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: live ? theme.colorScheme.onPrimary : null,
                        ),
                      ),
                      Text(
                        live
                            ? (_live.title ?? 'Tap to watch inside the app')
                            : (next != null
                                ? DateFormat('EEEE d MMM • h:mm a')
                                    .format(next.toLocal())
                                : 'Check back at service time'),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: live
                              ? theme.colorScheme.onPrimary
                                  .withValues(alpha: 0.85)
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right,
                    color: live
                        ? theme.colorScheme.onPrimary
                        : theme.colorScheme.onSurfaceVariant),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sermonCard(ThemeData theme, Sermon s) {
    return SizedBox(
      width: 250,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => SermonDetailScreen(sermon: s))),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: CustomImageWidget(
                  imageUrl: s.thumbnailUrl,
                  width: 250,
                  fit: BoxFit.cover,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall),
                    const SizedBox(height: 2),
                    Text(
                      [
                        if (s.speaker != null) s.speaker!,
                        if (s.servedOn != null)
                          DateFormat('d MMM y').format(s.servedOn!)
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    Row(children: [
                      if (s.hasAudio)
                        const Padding(
                          padding: EdgeInsets.only(right: 6),
                          child: Icon(Icons.headphones, size: 15),
                        ),
                      if (s.hasVideo)
                        const Icon(Icons.play_circle_outline, size: 15),
                    ]),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _quick(
      ThemeData theme, IconData icon, String label, VoidCallback onTap) {
    return Material(
      color: theme.colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              Icon(icon, color: theme.colorScheme.primary, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(label,
                    style: theme.textTheme.titleSmall,
                    overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
