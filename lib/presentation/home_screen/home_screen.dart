import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_bottom_bar.dart';
import './widgets/announcement_item.dart';
import './widgets/church_header.dart';
import './widgets/devotional_card.dart';
import './widgets/livestream_status_card.dart';
import './widgets/section_header.dart';
import './widgets/sermon_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  bool _isLoading = true;

  // Real-time data
  List<Map<String, dynamic>> _sermons = [];
  List<Map<String, dynamic>> _devotionals = [];
  List<Map<String, dynamic>> _announcements = [];
  Map<String, dynamic>? _currentLivestream;

  @override
  void initState() {
    super.initState();
    _loadHomeData();
  }

  Future<void> _loadHomeData() async {
    setState(() => _isLoading = true);

    try {
      // Load content from Supabase
      final sermons = await ContentService.instance.getContentByType('sermon');
      final devotionals =
          await ContentService.instance.getContentByType('devotional');
      final announcements =
          await ContentService.instance.getContentByType('announcement');
      final livestream =
          await LivestreamService.instance.getCurrentLivestream();

      setState(() {
        _sermons = sermons.take(3).toList();
        _devotionals = devotionals.take(1).toList();
        _announcements = announcements.take(5).toList();
        _currentLivestream = livestream;
      });
    } catch (e) {
      print('Error loading home data: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      body: _isLoading
          ? Center(
              child: CircularProgressIndicator(
                color: AppTheme.lightTheme.colorScheme.primary,
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadHomeData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    // Header
                    ChurchHeader(
                      notificationCount: 0,
                      onNotificationTap: () {
                        // Navigate to notifications screen
                      },
                    ),

                    // Livestream Status
                    if (_currentLivestream != null)
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4.w),
                        child: LivestreamStatusCard(
                          isLive:
                              _currentLivestream!['stream_status'] == 'live',
                          viewerCount: _currentLivestream!['viewer_count'] ?? 0,
                          nextServiceTime: 'Sunday 10:00 AM',
                          onJoinLive: () {
                            // Navigate to livestream screen
                            Navigator.pushNamed(context, '/livestream-screen');
                          },
                        ),
                      ),
                    SizedBox(height: 2.h),

                    // Today's Devotional
                    if (_devotionals.isNotEmpty) ...[
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4.w),
                        child: SectionHeader(
                          title: "Today's Devotional",
                          showSeeAll: false,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4.w),
                        child: DevotionalCard(
                          devotional: _devotionals.first,
                          onTap: () {
                            // Navigate to devotional details
                          },
                        ),
                      ),
                      SizedBox(height: 3.h),
                    ],

                    // Recent Sermons
                    if (_sermons.isNotEmpty) ...[
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4.w),
                        child: SectionHeader(
                          title: "Recent Sermons",
                          showSeeAll: true,
                          onSeeAll: () {
                            // Navigate to all sermons
                          },
                        ),
                      ),
                      SizedBox(height: 2.h),
                      SizedBox(
                        height: 25.h,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: EdgeInsets.symmetric(horizontal: 4.w),
                          itemCount: _sermons.length,
                          itemBuilder: (context, index) {
                            final sermon = _sermons[index];
                            return Padding(
                              padding: EdgeInsets.only(right: 3.w),
                              child: SermonCard(
                                sermon: sermon,
                                onTap: () {
                                  // Navigate to sermon details
                                },
                                onDownload: () {
                                  // Download sermon
                                },
                              ),
                            );
                          },
                        ),
                      ),
                      SizedBox(height: 3.h),
                    ],

                    // Church Announcements
                    if (_announcements.isNotEmpty) ...[
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4.w),
                        child: SectionHeader(
                          title: "Church Announcements",
                          showSeeAll: true,
                          onSeeAll: () {
                            // Navigate to all announcements
                          },
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4.w),
                        child: Column(
                          children: _announcements.map((announcement) {
                            return Padding(
                              padding: EdgeInsets.only(bottom: 2.h),
                              child: AnnouncementItem(
                                announcement: announcement,
                                onTap: () {
                                  // Navigate to announcement details
                                },
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],

                    SizedBox(height: 10.h),
                  ],
                ),
              ),
            ),
      bottomNavigationBar: CustomBottomBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });

    switch (index) {
      case 0:
        // Already on home
        break;
      case 1:
        Navigator.pushNamed(context, '/livestream-screen');
        break;
      case 2:
        // Navigate to donations/giving
        break;
      case 3:
        Navigator.pushNamed(context, '/profile-screen');
        break;
    }
  }
}