import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class LivestreamStatusCard extends StatelessWidget {
  final bool isLive;
  final int viewerCount;
  final String nextServiceTime;
  final VoidCallback onJoinLive;

  const LivestreamStatusCard({
    super.key,
    required this.isLive,
    required this.viewerCount,
    required this.nextServiceTime,
    required this.onJoinLive,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      decoration: BoxDecoration(
        gradient: isLive
            ? LinearGradient(
                colors: [
                  AppTheme.lightTheme.colorScheme.primary,
                  AppTheme.lightTheme.colorScheme.primary
                      .withValues(alpha: 0.8),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : LinearGradient(
                colors: [
                  AppTheme.lightTheme.colorScheme.surface,
                  AppTheme.lightTheme.colorScheme.surface
                      .withValues(alpha: 0.9),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color:
                AppTheme.lightTheme.colorScheme.shadow.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(4.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (isLive) ...[
                  Container(
                    width: 3.w,
                    height: 3.w,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEF4444),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFEF4444).withValues(alpha: 0.3),
                          blurRadius: 4,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 2.w),
                  Text(
                    'LIVE NOW',
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const Spacer(),
                  CustomIconWidget(
                    iconName: 'visibility',
                    color: Colors.white.withValues(alpha: 0.9),
                    size: 16,
                  ),
                  SizedBox(width: 1.w),
                  Text(
                    '$viewerCount watching',
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w400,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                ] else ...[
                  CustomIconWidget(
                    iconName: 'schedule',
                    color: AppTheme.lightTheme.colorScheme.primary,
                    size: 20,
                  ),
                  SizedBox(width: 2.w),
                  Text(
                    'Next Service',
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.lightTheme.colorScheme.primary,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ],
            ),
            SizedBox(height: 3.h),
            Text(
              isLive ? 'Sunday Service - Live Worship' : 'Sunday Service',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
                color: isLive
                    ? Colors.white
                    : AppTheme.lightTheme.colorScheme.onSurface,
                height: 1.2,
              ),
            ),
            SizedBox(height: 1.h),
            Text(
              isLive
                  ? 'Join our live worship service and be part of the community'
                  : nextServiceTime,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w400,
                color: isLive
                    ? Colors.white.withValues(alpha: 0.9)
                    : AppTheme.lightTheme.colorScheme.onSurface
                        .withValues(alpha: 0.7),
                height: 1.4,
              ),
            ),
            SizedBox(height: 3.h),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onJoinLive,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isLive
                      ? Colors.white
                      : AppTheme.lightTheme.colorScheme.primary,
                  foregroundColor: isLive
                      ? AppTheme.lightTheme.colorScheme.primary
                      : Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 3.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CustomIconWidget(
                      iconName: isLive ? 'play_arrow' : 'schedule',
                      color: isLive
                          ? AppTheme.lightTheme.colorScheme.primary
                          : Colors.white,
                      size: 20,
                    ),
                    SizedBox(width: 2.w),
                    Text(
                      isLive ? 'Join Live Service' : 'Set Reminder',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
