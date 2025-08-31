import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class NotificationPreferencesWidget extends StatefulWidget {
  final Map<String, bool> preferences;
  final Function(Map<String, bool>) onPreferencesChanged;

  const NotificationPreferencesWidget({
    super.key,
    required this.preferences,
    required this.onPreferencesChanged,
  });

  @override
  State<NotificationPreferencesWidget> createState() =>
      _NotificationPreferencesWidgetState();
}

class _NotificationPreferencesWidgetState
    extends State<NotificationPreferencesWidget> {
  late Map<String, bool> _preferences;

  @override
  void initState() {
    super.initState();
    _preferences = Map.from(widget.preferences);
  }

  void _updatePreference(String key, bool value) {
    setState(() {
      _preferences[key] = value;
    });
    widget.onPreferencesChanged(_preferences);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80.h,
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: AppTheme.lightTheme.colorScheme.outline
                      .withValues(alpha: 0.2),
                ),
              ),
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: CustomIconWidget(
                    iconName: 'arrow_back',
                    color: AppTheme.lightTheme.colorScheme.onSurface,
                    size: 6.w,
                  ),
                ),
                SizedBox(width: 4.w),
                Text(
                  "Notification Preferences",
                  style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(4.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Choose what notifications you'd like to receive",
                    style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.onSurface
                          .withValues(alpha: 0.7),
                    ),
                  ),
                  SizedBox(height: 3.h),
                  _buildNotificationSection(
                    title: "Church Services",
                    items: [
                      NotificationItem(
                        key: "livestreams",
                        title: "Live Services",
                        subtitle: "Get notified when services go live",
                        icon: "live_tv",
                        value: _preferences["livestreams"] ?? true,
                      ),
                      NotificationItem(
                        key: "sermons",
                        title: "New Sermons",
                        subtitle: "When new sermon recordings are available",
                        icon: "play_circle",
                        value: _preferences["sermons"] ?? true,
                      ),
                    ],
                  ),
                  SizedBox(height: 3.h),
                  _buildNotificationSection(
                    title: "Community Updates",
                    items: [
                      NotificationItem(
                        key: "announcements",
                        title: "Announcements",
                        subtitle: "Important church announcements",
                        icon: "campaign",
                        value: _preferences["announcements"] ?? true,
                      ),
                      NotificationItem(
                        key: "devotionals",
                        title: "Daily Devotionals",
                        subtitle: "New devotional content",
                        icon: "menu_book",
                        value: _preferences["devotionals"] ?? true,
                      ),
                      NotificationItem(
                        key: "magazines",
                        title: "Magazines & Posters",
                        subtitle: "New publications and materials",
                        icon: "library_books",
                        value: _preferences["magazines"] ?? true,
                      ),
                    ],
                  ),
                  SizedBox(height: 3.h),
                  _buildNotificationSection(
                    title: "Prayer & Community",
                    items: [
                      NotificationItem(
                        key: "prayer_requests",
                        title: "Prayer Request Updates",
                        subtitle: "Updates on your prayer requests",
                        icon: "favorite",
                        value: _preferences["prayer_requests"] ?? true,
                      ),
                      NotificationItem(
                        key: "testimonies",
                        title: "Testimony Responses",
                        subtitle: "Responses to your shared testimonies",
                        icon: "star",
                        value: _preferences["testimonies"] ?? false,
                      ),
                    ],
                  ),
                  SizedBox(height: 3.h),
                  _buildNotificationSection(
                    title: "System Notifications",
                    items: [
                      NotificationItem(
                        key: "app_updates",
                        title: "App Updates",
                        subtitle: "New features and improvements",
                        icon: "system_update",
                        value: _preferences["app_updates"] ?? true,
                      ),
                      NotificationItem(
                        key: "security",
                        title: "Security Alerts",
                        subtitle: "Account security notifications",
                        icon: "security",
                        value: _preferences["security"] ?? true,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationSection({
    required String title,
    required List<NotificationItem> items,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: AppTheme.lightTheme.colorScheme.primary,
          ),
        ),
        SizedBox(height: 1.h),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.lightTheme.colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppTheme.lightTheme.colorScheme.outline
                  .withValues(alpha: 0.2),
            ),
          ),
          child: Column(
            children: items.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              final isLast = index == items.length - 1;

              return Column(
                children: [
                  _buildNotificationTile(item),
                  if (!isLast)
                    Divider(
                      height: 1,
                      color: AppTheme.lightTheme.colorScheme.outline
                          .withValues(alpha: 0.1),
                      indent: 4.w,
                      endIndent: 4.w,
                    ),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildNotificationTile(NotificationItem item) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      child: Row(
        children: [
          Container(
            width: 10.w,
            height: 10.w,
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.primary
                  .withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: CustomIconWidget(
              iconName: item.icon,
              color: AppTheme.lightTheme.colorScheme.primary,
              size: 5.w,
            ),
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 0.5.h),
                Text(
                  item.subtitle,
                  style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onSurface
                        .withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: item.value,
            onChanged: (value) => _updatePreference(item.key, value),
            activeColor: AppTheme.lightTheme.colorScheme.primary,
          ),
        ],
      ),
    );
  }
}

class NotificationItem {
  final String key;
  final String title;
  final String subtitle;
  final String icon;
  final bool value;

  const NotificationItem({
    required this.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.value,
  });
}
