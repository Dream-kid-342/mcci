import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class StorageManagementWidget extends StatefulWidget {
  final Map<String, dynamic> storageData;
  final VoidCallback onCleanupPressed;

  const StorageManagementWidget({
    super.key,
    required this.storageData,
    required this.onCleanupPressed,
  });

  @override
  State<StorageManagementWidget> createState() =>
      _StorageManagementWidgetState();
}

class _StorageManagementWidgetState extends State<StorageManagementWidget> {
  bool _isCleaningUp = false;

  void _performCleanup() async {
    setState(() => _isCleaningUp = true);

    // Simulate cleanup process
    await Future.delayed(Duration(seconds: 2));

    setState(() => _isCleaningUp = false);

    widget.onCleanupPressed();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Storage cleanup completed successfully"),
        backgroundColor: AppTheme.lightTheme.colorScheme.primary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalUsed = widget.storageData["totalUsed"] as double? ?? 0.0;
    final totalAvailable =
        widget.storageData["totalAvailable"] as double? ?? 1000.0;
    final usagePercentage = totalUsed / totalAvailable;

    return Container(
      height: 85.h,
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
                  "Storage Management",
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
                  // Storage Overview
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(4.w),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppTheme.lightTheme.colorScheme.primary,
                          AppTheme.lightTheme.colorScheme.primary
                              .withValues(alpha: 0.8),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Text(
                          "Storage Used",
                          style: AppTheme.lightTheme.textTheme.titleMedium
                              ?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          "${totalUsed.toStringAsFixed(1)} MB",
                          style: AppTheme.lightTheme.textTheme.headlineMedium
                              ?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 1.h),
                        Text(
                          "of ${totalAvailable.toStringAsFixed(0)} MB available",
                          style: AppTheme.lightTheme.textTheme.bodyMedium
                              ?.copyWith(
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                        SizedBox(height: 3.h),
                        LinearProgressIndicator(
                          value: usagePercentage,
                          backgroundColor: Colors.white.withValues(alpha: 0.3),
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                          minHeight: 8,
                        ),
                        SizedBox(height: 1.h),
                        Text(
                          "${(usagePercentage * 100).toStringAsFixed(1)}% used",
                          style:
                              AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 3.h),
                  // Storage Breakdown
                  Text(
                    "Storage Breakdown",
                    style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.lightTheme.colorScheme.primary,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  ..._buildStorageItems(),
                  SizedBox(height: 3.h),
                  // Cleanup Options
                  Text(
                    "Cleanup Options",
                    style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.lightTheme.colorScheme.primary,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  ..._buildCleanupOptions(),
                  SizedBox(height: 4.h),
                  // Cleanup Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isCleaningUp ? null : _performCleanup,
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 2.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isCleaningUp
                          ? Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width: 5.w,
                                  height: 5.w,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white),
                                  ),
                                ),
                                SizedBox(width: 3.w),
                                Text("Cleaning up..."),
                              ],
                            )
                          : Text(
                              "Clean Up Storage",
                              style: AppTheme.lightTheme.textTheme.bodyLarge
                                  ?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildStorageItems() {
    final storageItems = [
      StorageItem(
        title: "Downloaded Sermons",
        subtitle: "Audio and video files",
        icon: "download",
        size: widget.storageData["sermons"] as double? ?? 45.2,
        color: AppTheme.lightTheme.colorScheme.primary,
      ),
      StorageItem(
        title: "Cached Images",
        subtitle: "Profile photos and thumbnails",
        icon: "image",
        size: widget.storageData["images"] as double? ?? 12.8,
        color: Colors.green,
      ),
      StorageItem(
        title: "App Data",
        subtitle: "Settings and preferences",
        icon: "settings",
        size: widget.storageData["appData"] as double? ?? 3.5,
        color: Colors.orange,
      ),
      StorageItem(
        title: "Temporary Files",
        subtitle: "Cache and temporary data",
        icon: "folder_open",
        size: widget.storageData["temp"] as double? ?? 8.1,
        color: Colors.red,
      ),
    ];

    return storageItems.map((item) => _buildStorageItemTile(item)).toList();
  }

  List<Widget> _buildCleanupOptions() {
    final cleanupOptions = [
      CleanupOption(
        title: "Clear Cache",
        subtitle: "Remove temporary files and cached data",
        icon: "delete_sweep",
        estimatedSavings: 8.1,
      ),
      CleanupOption(
        title: "Remove Old Downloads",
        subtitle: "Delete sermons downloaded over 30 days ago",
        icon: "auto_delete",
        estimatedSavings: 15.3,
      ),
      CleanupOption(
        title: "Optimize Images",
        subtitle: "Compress cached images to save space",
        icon: "compress",
        estimatedSavings: 4.2,
      ),
    ];

    return cleanupOptions
        .map((option) => _buildCleanupOptionTile(option))
        .toList();
  }

  Widget _buildStorageItemTile(StorageItem item) {
    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 12.w,
            height: 12.w,
            decoration: BoxDecoration(
              color: item.color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: CustomIconWidget(
              iconName: item.icon,
              color: item.color,
              size: 6.w,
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
          Text(
            "${item.size.toStringAsFixed(1)} MB",
            style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: item.color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCleanupOptionTile(CleanupOption option) {
    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 12.w,
            height: 12.w,
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.primary
                  .withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: CustomIconWidget(
              iconName: option.icon,
              color: AppTheme.lightTheme.colorScheme.primary,
              size: 6.w,
            ),
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  option.title,
                  style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 0.5.h),
                Text(
                  option.subtitle,
                  style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onSurface
                        .withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
            decoration: BoxDecoration(
              color: Colors.green.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              "~${option.estimatedSavings.toStringAsFixed(1)} MB",
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: Colors.green,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class StorageItem {
  final String title;
  final String subtitle;
  final String icon;
  final double size;
  final Color color;

  const StorageItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.size,
    required this.color,
  });
}

class CleanupOption {
  final String title;
  final String subtitle;
  final String icon;
  final double estimatedSavings;

  const CleanupOption({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.estimatedSavings,
  });
}
