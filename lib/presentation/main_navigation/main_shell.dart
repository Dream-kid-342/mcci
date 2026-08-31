import 'package:flutter/material.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_bottom_bar.dart';
import '../bible/bible_screen.dart';
import '../giving/giving_screen.dart';
import '../home_screen/home_screen.dart';
import '../livestream_screen/livestream_screen.dart';
import '../sermons/sermons_screen.dart';

/// Root of the app after splash. Holds the five primary destinations in an
/// [IndexedStack] so switching tabs never touches a Navigator — the back
/// button therefore always behaves.
class MainShell extends StatefulWidget {
  const MainShell({super.key, this.initialIndex = 0});

  final int initialIndex;

  static _MainShellState? of(BuildContext context) =>
      context.findAncestorStateOfType<_MainShellState>();

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _index = widget.initialIndex;
  LiveConfig _live = const LiveConfig();

  @override
  void initState() {
    super.initState();
    _refreshLive();
  }

  Future<void> _refreshLive() async {
    final live = await CatalogService.instance.getLiveConfig();
    if (mounted) setState(() => _live = live);
  }

  /// Lets child screens jump to another tab (e.g. Home → Sermons).
  void goToTab(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    final items = <BottomNavItem>[
      const BottomNavItem(
          icon: Icons.home_outlined,
          activeIcon: Icons.home_rounded,
          label: 'Home'),
      BottomNavItem(
        icon: Icons.live_tv_outlined,
        activeIcon: Icons.live_tv_rounded,
        label: 'Live',
        showDot: _live.isLive,
      ),
      const BottomNavItem(
          icon: Icons.headphones_outlined,
          activeIcon: Icons.headphones_rounded,
          label: 'Sermons'),
      const BottomNavItem(
          icon: Icons.menu_book_outlined,
          activeIcon: Icons.menu_book_rounded,
          label: 'Bible'),
      const BottomNavItem(
          icon: Icons.volunteer_activism_outlined,
          activeIcon: Icons.volunteer_activism_rounded,
          label: 'Give'),
    ];

    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _index = 0);
      },
      child: Scaffold(
        body: IndexedStack(
          index: _index,
          children: [
            HomeScreen(onOpenTab: goToTab, onRefreshLive: _refreshLive),
            LivestreamScreen(onBack: () => goToTab(0), onChanged: _refreshLive),
            const SermonsScreen(),
            const BibleScreen(),
            const GivingScreen(),
          ],
        ),
        bottomNavigationBar: CustomBottomBar(
          currentIndex: _index,
          onTap: (i) => setState(() => _index = i),
          items: items,
        ),
      ),
    );
  }
}
