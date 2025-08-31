import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/app_export.dart';
import './widgets/livestream_chat_widget.dart';
import './widgets/livestream_video_player.dart';
import './widgets/service_schedule_widget.dart';
import './widgets/viewer_count_widget.dart';

class LivestreamScreen extends StatefulWidget {
  const LivestreamScreen({super.key});

  @override
  State<LivestreamScreen> createState() => _LivestreamScreenState();
}

class _LivestreamScreenState extends State<LivestreamScreen>
    with TickerProviderStateMixin {
  bool _isLive = false;
  bool _isFullscreen = false;
  int _viewerCount = 0;
  String? _streamUrl;
  int _currentBottomNavIndex = 1; // Livestream tab
  bool _isLoading = true;

  // Real data
  List<Map<String, dynamic>> _chatMessages = [];
  Map<String, dynamic>? _currentLivestream;
  RealtimeChannel? _chatSubscription;

  @override
  void initState() {
    super.initState();
    _initializeLivestream();
  }

  @override
  void dispose() {
    _chatSubscription?.unsubscribe();
    super.dispose();
  }

  Future<void> _initializeLivestream() async {
    setState(() => _isLoading = true);

    try {
      // Get current livestream
      final livestream = await LivestreamService.instance.getCurrentLivestream();
      
      if (livestream != null) {
        setState(() {
          _currentLivestream = livestream;
          _isLive = livestream['stream_status'] == 'live';
          _streamUrl = livestream['stream_url'];
          _viewerCount = livestream['viewer_count'] ?? 0;
        });

        if (_isLive) {
          _startViewerCountUpdates();
          _loadChatMessages();
          _subscribeToChat();
        }
      }
    } catch (e) {
      print('Error initializing livestream: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadChatMessages() async {
    if (_currentLivestream == null) return;

    try {
      final messages = await ChatService.instance.getChatMessages(_currentLivestream!['id']);
      setState(() {
        _chatMessages = messages;
      });
    } catch (e) {
      print('Error loading chat messages: $e');
    }
  }

  void _subscribeToChat() {
    if (_currentLivestream == null) return;

    _chatSubscription = ChatService.instance.subscribeToChat(
      _currentLivestream!['id'],
      (message) {
        setState(() {
          _chatMessages.add(message);
        });
      },
    );
  }

  void _startViewerCountUpdates() {
    if (_isLive && _currentLivestream != null) {
      Future.delayed(const Duration(seconds: 10), () {
        if (mounted && _isLive) {
          setState(() {
            // Simulate viewer count fluctuation
            final change = (DateTime.now().second % 10) - 5;
            _viewerCount = (_viewerCount + change).clamp(150, 500);
          });
          
          // Update viewer count in database
          LivestreamService.instance.updateViewerCount(_currentLivestream!['id'], _viewerCount);
          
          _startViewerCountUpdates();
        }
      });
    }
  }

  void _toggleFullscreen() {
    setState(() {
      _isFullscreen = !_isFullscreen;
    });

    if (_isFullscreen) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    } else {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
      ]);
    }
  }

  void _onQualitySelect() {
    // Handle quality selection
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Video quality updated'),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  void _onSendMessage(String message) {
    if (message.trim().isNotEmpty) {
      setState(() {
        _chatMessages.add({
          'id': _chatMessages.length + 1,
          'sender': 'You',
          'content': message,
          'timestamp': DateTime.now(),
          'isCurrentUser': true,
        });
      });
    }
  }

  void _onSetReminder() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            CustomIconWidget(
              iconName: 'notifications_active',
              color: AppTheme.lightTheme.colorScheme.primary,
              size: 24,
            ),
            SizedBox(width: 2.w),
            const Text('Reminder Set'),
          ],
        ),
        content: const Text(
          'You\'ll receive a notification 15 minutes before the service starts.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  void _onBottomNavTap(int index) {
    setState(() {
      _currentBottomNavIndex = index;
    });

    // Navigate to different screens based on index
    switch (index) {
      case 0:
        Navigator.pushNamedAndRemoveUntil(
            context, '/home-screen', (route) => false);
        break;
      case 1:
        // Already on livestream screen
        break;
      case 2:
        Navigator.pushNamedAndRemoveUntil(
            context, '/admin-dashboard', (route) => false);
        break;
      case 3:
        Navigator.pushNamedAndRemoveUntil(
            context, '/profile-screen', (route) => false);
        break;
    }
  }



  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                color: AppTheme.lightTheme.colorScheme.primary,
              ),
              SizedBox(height: 2.h),
              Text(
                'Loading livestream...',
                style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.onSurface
                      .withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_isFullscreen) {
      return _buildFullscreenView();
    }

    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'MCCI Live',
          style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        backgroundColor: AppTheme.lightTheme.colorScheme.surface,
        elevation: 0,
        scrolledUnderElevation: 1,
        actions: [
          IconButton(
            onPressed: () {
              // Share livestream
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Livestream link copied to clipboard'),
                  duration: const Duration(seconds: 2),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              );
            },
            icon: CustomIconWidget(
              iconName: 'share',
              color: AppTheme.lightTheme.colorScheme.onSurface,
              size: 24,
            ),
            tooltip: 'Share',
          ),
          IconButton(
            onPressed: () => Navigator.pushNamed(context, '/profile-screen'),
            icon: CustomIconWidget(
              iconName: 'person',
              color: AppTheme.lightTheme.colorScheme.onSurface,
              size: 24,
            ),
            tooltip: 'Profile',
          ),
        ],
      ),
      body: Column(
        children: [
          // Video player section
          Stack(
            children: [
              LivestreamVideoPlayer(
                isLive: _isLive,
                streamUrl: _streamUrl,
                onFullscreenToggle: _toggleFullscreen,
                onQualitySelect: _onQualitySelect,
              ),
              ViewerCountWidget(
                isLive: _isLive,
                viewerCount: _viewerCount,
              ),
            ],
          ),

          // Content section
          Expanded(
            child: _isLive
                ? LivestreamChatWidget(
                    isLive: _isLive,
                    messages: _chatMessages,
                    onSendMessage: _onSendMessage,
                  )
                : SingleChildScrollView(
                    child: Column(
                      children: [
                        ServiceScheduleWidget(
                          isLive: _isLive,
                          nextService: {
                            'name': 'Sunday Worship Service',
                            'description': 'Join us for powerful worship, prayer, and the Word of God. Experience His presence with the MCCI family.',
                            'dateTime': DateTime.now().add(const Duration(days: 2, hours: 3)),
                          },
                          onSetReminder: _onSetReminder,
                        ),
                        SizedBox(height: 2.h),
                        _buildOfflineFeatures(),
                      ],
                    ),
                  ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

  Widget _buildFullscreenView() {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          LivestreamVideoPlayer(
            isLive: _isLive,
            streamUrl: _streamUrl,
            onFullscreenToggle: _toggleFullscreen,
            onQualitySelect: _onQualitySelect,
          ),
          ViewerCountWidget(
            isLive: _isLive,
            viewerCount: _viewerCount,
          ),
          // Exit fullscreen button
          Positioned(
            top: MediaQuery.of(context).padding.top + 16,
            left: 16,
            child: GestureDetector(
              onTap: _toggleFullscreen,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: CustomIconWidget(
                  iconName: 'fullscreen_exit',
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOfflineFeatures() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'While You Wait',
            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 2.h),

          // Quick access cards
          Row(
            children: [
              Expanded(
                child: _buildQuickAccessCard(
                  icon: 'library_music',
                  title: 'Sermons',
                  subtitle: 'Listen to past messages',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Sermons feature coming soon')),
                    );
                  },
                ),
              ),
              SizedBox(width: 4.w),
              Expanded(
                child: _buildQuickAccessCard(
                  icon: 'volunteer_activism',
                  title: 'Give',
                  subtitle: 'Support the ministry',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Giving feature coming soon')),
                    );
                  },
                ),
              ),
            ],
          ),
          SizedBox(height: 3.h),

          Row(
            children: [
              Expanded(
                child: _buildQuickAccessCard(
                  icon: 'menu_book',
                  title: 'Devotionals',
                  subtitle: 'Daily spiritual food',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Devotionals feature coming soon')),
                    );
                  },
                ),
              ),
              SizedBox(width: 4.w),
              Expanded(
                child: _buildQuickAccessCard(
                  icon: 'campaign',
                  title: 'Announcements',
                  subtitle: 'Stay updated',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Announcements feature coming soon')),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAccessCard({
    required String icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color:
                AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.2),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.primary
                    .withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: CustomIconWidget(
                iconName: icon,
                color: AppTheme.lightTheme.colorScheme.primary,
                size: 20,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              title,
              style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 0.5.h),
            Text(
              subtitle,
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurface
                    .withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNavigation() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color:
                AppTheme.lightTheme.colorScheme.shadow.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
        border: Border(
          top: BorderSide(
            color:
                AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.2),
            width: 0.5,
          ),
        ),
      ),
      child: SafeArea(
        child: SizedBox(
          height: 80,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                icon: 'home',
                activeIcon: 'home',
                label: 'Home',
                index: 0,
                isSelected: _currentBottomNavIndex == 0,
              ),
              _buildNavItem(
                icon: 'live_tv',
                activeIcon: 'live_tv',
                label: 'Live',
                index: 1,
                isSelected: _currentBottomNavIndex == 1,
                showBadge: _isLive,
              ),
              _buildNavItem(
                icon: 'admin_panel_settings',
                activeIcon: 'admin_panel_settings',
                label: 'Admin',
                index: 2,
                isSelected: _currentBottomNavIndex == 2,
              ),
              _buildNavItem(
                icon: 'person',
                activeIcon: 'person',
                label: 'Profile',
                index: 3,
                isSelected: _currentBottomNavIndex == 3,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required String icon,
    required String activeIcon,
    required String label,
    required int index,
    required bool isSelected,
    bool showBadge = false,
  }) {
    return Expanded(
      child: InkWell(
        onTap: () => _onBottomNavTap(index),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  CustomIconWidget(
                    iconName: isSelected ? activeIcon : icon,
                    color: isSelected
                        ? AppTheme.lightTheme.colorScheme.primary
                        : AppTheme.lightTheme.colorScheme.onSurface
                            .withValues(alpha: 0.6),
                    size: 24,
                  ),
                  if (showBadge)
                    Positioned(
                      right: -2,
                      top: -2,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Color(0xFFEF4444),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                  color: isSelected
                      ? AppTheme.lightTheme.colorScheme.primary
                      : AppTheme.lightTheme.colorScheme.onSurface
                          .withValues(alpha: 0.6),
                  fontWeight: isSelected ? FontWeight.w500 : FontWeight.w400,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
