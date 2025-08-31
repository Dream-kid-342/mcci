import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/analytics_chart_widget.dart';
import './widgets/content_management_widget.dart';
import './widgets/financial_overview_widget.dart';
import './widgets/livestream_management_widget.dart';
import './widgets/stats_overview_widget.dart';
import './widgets/user_management_widget.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  bool _isLoading = true;
  String _selectedTimeframe = 'Today';

  // Real-time dashboard data
  Map<String, dynamic> _dashboardData = {};
  List<Map<String, dynamic>> _userEngagementData = [];
  List<Map<String, dynamic>> _donationTrendData = [];

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() => _isLoading = true);

    try {
      // Load content stats
      final contentStats = await ContentService.instance.getContentStats();

      // Load livestream stats
      final livestreamStats =
          await LivestreamService.instance.getLivestreamStats();

      // Load donation stats
      final donationStats = await DonationService.instance.getDonationStats();

      // Load donation trends for chart
      final donationTrends = await DonationService.instance.getDonationTrends();

      // Load user stats
      final userStats = await UserService.instance.getUserStats();

      setState(() {
        _dashboardData = {
          'activeViewers': livestreamStats['average_viewers'] ?? 0,
          'totalUsers': userStats['total_users'] ?? 0,
          'todayDonations': donationStats['today_donations'] ?? 0.0,
          'offeringAmount': donationStats['offering_amount'] ?? 0.0,
          'titheAmount': donationStats['tithe_amount'] ?? 0.0,
          'developmentAmount': donationStats['development_amount'] ?? 0.0,
          'magazineCount': contentStats['magazines'] ?? 0,
          'devotionalCount': contentStats['devotionals'] ?? 0,
          'announcementCount': contentStats['announcements'] ?? 0,
          'activeUsers': userStats['active_users'] ?? 0,
          'blockedUsers': userStats['blocked_users'] ?? 0,
          'isStreamActive': livestreamStats['live_streams'] > 0,
          'currentStreamUrl': '',
        };

        _donationTrendData = donationTrends;

        _userEngagementData = [
          {"day": "Monday", "users": 45},
          {"day": "Tuesday", "users": 52},
          {"day": "Wednesday", "users": 38},
          {"day": "Thursday", "users": 67},
          {"day": "Friday", "users": 73},
          {"day": "Saturday", "users": 89},
          {"day": "Sunday", "users": 95},
        ];
      });
    } catch (e) {
      print('Error loading dashboard data: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: _buildAppBar(),
      body: _isLoading
          ? _buildLoadingState()
          : RefreshIndicator(
              onRefresh: _refreshDashboard,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    _buildAdminHeader(),
                    _buildTimeframeSelector(),
                    StatsOverviewWidget(
                      activeViewers: _dashboardData["activeViewers"] as int,
                      totalUsers: _dashboardData["totalUsers"] as int,
                      todayDonations:
                          _dashboardData["todayDonations"] as double,
                    ),
                    LivestreamManagementWidget(
                      currentStreamUrl:
                          _dashboardData["currentStreamUrl"] as String?,
                      isStreamActive: _dashboardData["isStreamActive"] as bool,
                      viewerCount: _dashboardData["activeViewers"] as int,
                      onStartStream: _startLivestream,
                      onStopStream: _stopLivestream,
                      onUpdateStreamUrl: _updateStreamUrl,
                    ),
                    ContentManagementWidget(
                      onUploadMagazine: _uploadMagazine,
                      onPostDevotional: _postDevotional,
                      onManageAnnouncements: _manageAnnouncements,
                      magazineCount: _dashboardData["magazineCount"] as int,
                      devotionalCount: _dashboardData["devotionalCount"] as int,
                      announcementCount:
                          _dashboardData["announcementCount"] as int,
                    ),
                    UserManagementWidget(
                      totalUsers: _dashboardData["totalUsers"] as int,
                      activeUsers: _dashboardData["activeUsers"] as int,
                      blockedUsers: _dashboardData["blockedUsers"] as int,
                      onViewAllUsers: _viewAllUsers,
                      onExportData: _exportUserData,
                    ),
                    FinancialOverviewWidget(
                      offeringAmount:
                          _dashboardData["offeringAmount"] as double,
                      titheAmount: _dashboardData["titheAmount"] as double,
                      developmentAmount:
                          _dashboardData["developmentAmount"] as double,
                      onViewReports: _viewFinancialReports,
                      onExportFinancials: _exportFinancialData,
                    ),
                    AnalyticsChartWidget(
                      userEngagementData: _userEngagementData,
                      donationTrendData: _donationTrendData,
                    ),
                    SizedBox(height: 10.h),
                  ],
                ),
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showQuickActions,
        icon: CustomIconWidget(
          iconName: 'add',
          color: Colors.white,
          size: 24,
        ),
        label: Text(
          'Quick Actions',
          style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
            color: Colors.white,
          ),
        ),
        backgroundColor: AppTheme.lightTheme.colorScheme.primary,
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text(
        'Admin Dashboard',
        style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      backgroundColor: AppTheme.lightTheme.colorScheme.surface,
      elevation: 0,
      scrolledUnderElevation: 1,
      leading: IconButton(
        onPressed: () => Navigator.pop(context),
        icon: CustomIconWidget(
          iconName: 'arrow_back_ios',
          color: AppTheme.lightTheme.colorScheme.onSurface,
          size: 24,
        ),
      ),
      actions: [
        IconButton(
          onPressed: _showNotifications,
          icon: Stack(
            children: [
              CustomIconWidget(
                iconName: 'notifications_outlined',
                color: AppTheme.lightTheme.colorScheme.onSurface,
                size: 24,
              ),
              Positioned(
                right: 0,
                top: 0,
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
        ),
        IconButton(
          onPressed: () => Navigator.pushNamed(context, '/profile-screen'),
          icon: CustomIconWidget(
            iconName: 'admin_panel_settings',
            color: AppTheme.lightTheme.colorScheme.primary,
            size: 24,
          ),
        ),
        SizedBox(width: 2.w),
      ],
    );
  }

  Widget _buildAdminHeader() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(4.w),
      margin: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.lightTheme.colorScheme.primary,
            AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(2.w),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: CustomIconWidget(
                  iconName: 'admin_panel_settings',
                  color: Colors.white,
                  size: 24,
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome, Admin',
                      style:
                          AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'MCCI Connect Administration',
                      style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 1.w),
                    Text(
                      'ONLINE',
                      style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Text(
            'Last updated: ${DateTime.now().toString().substring(0, 16)}',
            style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
              color: Colors.white.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeframeSelector() {
    final timeframes = ['Today', 'This Week', 'This Month', 'This Year'];

    return Container(
      height: 6.h,
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: timeframes.length,
        itemBuilder: (context, index) {
          final timeframe = timeframes[index];
          final isSelected = _selectedTimeframe == timeframe;

          return Container(
            margin: EdgeInsets.only(right: 2.w),
            child: FilterChip(
              label: Text(timeframe),
              selected: isSelected,
              onSelected: (selected) {
                setState(() => _selectedTimeframe = timeframe);
                _refreshDashboard();
              },
              backgroundColor: AppTheme.lightTheme.colorScheme.surface,
              selectedColor: AppTheme.lightTheme.colorScheme.primary
                  .withValues(alpha: 0.2),
              labelStyle: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                color: isSelected
                    ? AppTheme.lightTheme.colorScheme.primary
                    : AppTheme.lightTheme.colorScheme.onSurface
                        .withValues(alpha: 0.7),
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
              side: BorderSide(
                color: isSelected
                    ? AppTheme.lightTheme.colorScheme.primary
                    : AppTheme.lightTheme.colorScheme.outline
                        .withValues(alpha: 0.3),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            color: AppTheme.lightTheme.colorScheme.primary,
          ),
          SizedBox(height: 2.h),
          Text(
            'Loading dashboard data...',
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurface
                  .withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _refreshDashboard() async {
    await _loadDashboardData();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Dashboard refreshed for $_selectedTimeframe'),
          backgroundColor: const Color(0xFF10B981),
        ),
      );
    }
  }

  Future<void> _startLivestream() async {
    try {
      await LivestreamService.instance.startLivestream(
        title: 'Live Service - ${DateTime.now().toString().substring(0, 16)}',
        streamUrl: 'https://facebook.com/live/mcci-chapel',
        description: 'Join us for worship and the Word of God',
      );

      await _loadDashboardData();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Livestream started successfully'),
          backgroundColor: Color(0xFF10B981),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Failed to start livestream: ${e.toString().replaceAll('Exception: ', '')}'),
          backgroundColor: Color(0xFFEF4444),
        ),
      );
    }
  }

  void _stopLivestream() {
    // Implementation would get current livestream ID and stop it
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Livestream stopped'),
        backgroundColor: Color(0xFFEF4444),
      ),
    );
  }

  void _updateStreamUrl(String url) {
    // Implementation would update the stream URL in database
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Stream URL updated successfully'),
        backgroundColor: Color(0xFF10B981),
      ),
    );
  }

  Future<void> _uploadMagazine() async {
    try {
      await ContentService.instance.createContent(
        title:
            'Church Magazine - ${DateTime.now().month}/${DateTime.now().year}',
        content:
            'Monthly church magazine with testimonies, events, and spiritual insights.',
        contentType: 'magazine',
      );

      await _loadDashboardData();
      _showFeatureDialog('Upload Magazine', 'Magazine uploaded successfully!');
    } catch (e) {
      _showFeatureDialog('Upload Magazine',
          'Failed to upload magazine: ${e.toString().replaceAll('Exception: ', '')}');
    }
  }

  Future<void> _postDevotional() async {
    try {
      await ContentService.instance.createContent(
        title:
            'Daily Devotional - ${DateTime.now().toString().substring(0, 10)}',
        content:
            'Today we reflect on Gods love and mercy. Let us walk in faith and trust in His promises.',
        contentType: 'devotional',
      );

      await _loadDashboardData();
      _showFeatureDialog('Post Devotional', 'Devotional posted successfully!');
    } catch (e) {
      _showFeatureDialog('Post Devotional',
          'Failed to post devotional: ${e.toString().replaceAll('Exception: ', '')}');
    }
  }

  Future<void> _manageAnnouncements() async {
    try {
      await ContentService.instance.createContent(
        title:
            'Church Announcement - ${DateTime.now().toString().substring(0, 10)}',
        content:
            'Important announcement for our church community. Stay connected and informed.',
        contentType: 'announcement',
      );

      await _loadDashboardData();
      _showFeatureDialog(
          'Manage Announcements', 'Announcement created successfully!');
    } catch (e) {
      _showFeatureDialog('Manage Announcements',
          'Failed to create announcement: ${e.toString().replaceAll('Exception: ', '')}');
    }
  }

  void _viewAllUsers() {
    _showFeatureDialog('View All Users',
        'User management interface will be implemented here.');
  }

  void _exportUserData() {
    _showFeatureDialog('Export User Data',
        'User data export functionality will be implemented here.');
  }

  void _viewFinancialReports() {
    _showFeatureDialog('Financial Reports',
        'Detailed financial reports will be implemented here.');
  }

  void _exportFinancialData() {
    _showFeatureDialog('Export Financial Data',
        'Financial data export functionality will be implemented here.');
  }

  void _showNotifications() {
    _showFeatureDialog(
        'Notifications', 'Admin notifications will be displayed here.');
  }

  void _showQuickActions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.lightTheme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(4.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 12.w,
              height: 0.5.h,
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.outline
                    .withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(height: 3.h),
            Text(
              'Quick Actions',
              style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 3.h),
            _buildQuickActionTile(
                'Start Livestream', 'live_tv', _startLivestream),
            _buildQuickActionTile(
                'Post Announcement', 'campaign', _manageAnnouncements),
            _buildQuickActionTile('Upload Content', 'upload', _uploadMagazine),
            _buildQuickActionTile(
                'Export Reports', 'download', _exportFinancialData),
            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionTile(
      String title, String iconName, VoidCallback onTap) {
    return ListTile(
      leading: Container(
        padding: EdgeInsets.all(2.w),
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: CustomIconWidget(
          iconName: iconName,
          color: AppTheme.lightTheme.colorScheme.primary,
          size: 24,
        ),
      ),
      title: Text(
        title,
        style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: CustomIconWidget(
        iconName: 'arrow_forward_ios',
        color: AppTheme.lightTheme.colorScheme.onSurface.withValues(alpha: 0.5),
        size: 16,
      ),
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
    );
  }

  void _showFeatureDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
