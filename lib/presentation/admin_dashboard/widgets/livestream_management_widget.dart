import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class LivestreamManagementWidget extends StatefulWidget {
  final String? currentStreamUrl;
  final bool isStreamActive;
  final int viewerCount;
  final VoidCallback onStartStream;
  final VoidCallback onStopStream;
  final Function(String) onUpdateStreamUrl;

  const LivestreamManagementWidget({
    super.key,
    this.currentStreamUrl,
    required this.isStreamActive,
    required this.viewerCount,
    required this.onStartStream,
    required this.onStopStream,
    required this.onUpdateStreamUrl,
  });

  @override
  State<LivestreamManagementWidget> createState() =>
      _LivestreamManagementWidgetState();
}

class _LivestreamManagementWidgetState
    extends State<LivestreamManagementWidget> {
  final TextEditingController _urlController = TextEditingController();
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _urlController.text = widget.currentStreamUrl ?? '';
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(4.w),
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.2),
        ),
        boxShadow: [
          BoxShadow(
            color:
                AppTheme.lightTheme.colorScheme.shadow.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CustomIconWidget(
                iconName: 'live_tv',
                color: widget.isStreamActive
                    ? const Color(0xFFEF4444)
                    : AppTheme.lightTheme.colorScheme.primary,
                size: 20,
              ),
              SizedBox(width: 2.w),
              Text(
                'Livestream Management',
                style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              if (widget.isStreamActive)
                Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEF4444).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFFEF4444).withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Color(0xFFEF4444),
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: 1.w),
                      Text(
                        'LIVE',
                        style:
                            AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                          color: const Color(0xFFEF4444),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          SizedBox(height: 3.h),

          // Stream URL Input
          Text(
            'Facebook Live URL',
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 1.h),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _urlController,
                  enabled: _isEditing,
                  decoration: InputDecoration(
                    hintText: 'Enter Facebook Live stream URL',
                    prefixIcon: Icon(
                      Icons.link,
                      color: AppTheme.lightTheme.colorScheme.primary,
                    ),
                    suffixIcon: _isEditing
                        ? IconButton(
                            onPressed: _saveUrl,
                            icon: CustomIconWidget(
                              iconName: 'check',
                              color: const Color(0xFF10B981),
                              size: 20,
                            ),
                          )
                        : IconButton(
                            onPressed: () => setState(() => _isEditing = true),
                            icon: CustomIconWidget(
                              iconName: 'edit',
                              color: AppTheme.lightTheme.colorScheme.primary,
                              size: 20,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 3.h),

          // Stream Status and Controls
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: EdgeInsets.all(3.w),
                  decoration: BoxDecoration(
                    color: widget.isStreamActive
                        ? const Color(0xFFEF4444).withValues(alpha: 0.1)
                        : AppTheme.lightTheme.colorScheme.primary
                            .withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: widget.isStreamActive
                          ? const Color(0xFFEF4444).withValues(alpha: 0.3)
                          : AppTheme.lightTheme.colorScheme.primary
                              .withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    children: [
                      CustomIconWidget(
                        iconName: 'visibility',
                        color: widget.isStreamActive
                            ? const Color(0xFFEF4444)
                            : AppTheme.lightTheme.colorScheme.primary,
                        size: 24,
                      ),
                      SizedBox(height: 1.h),
                      Text(
                        '${widget.viewerCount}',
                        style:
                            AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: widget.isStreamActive
                              ? const Color(0xFFEF4444)
                              : AppTheme.lightTheme.colorScheme.primary,
                        ),
                      ),
                      Text(
                        'Active Viewers',
                        style:
                            AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                          color: AppTheme.lightTheme.colorScheme.onSurface
                              .withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 4.w),
              Expanded(
                child: ElevatedButton(
                  onPressed: widget.isStreamActive
                      ? widget.onStopStream
                      : widget.onStartStream,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: widget.isStreamActive
                        ? const Color(0xFFEF4444)
                        : const Color(0xFF10B981),
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 3.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Column(
                    children: [
                      CustomIconWidget(
                        iconName: widget.isStreamActive ? 'stop' : 'play_arrow',
                        color: Colors.white,
                        size: 24,
                      ),
                      SizedBox(height: 1.h),
                      Text(
                        widget.isStreamActive ? 'Stop Stream' : 'Start Stream',
                        style:
                            AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          if (widget.isStreamActive) ...[
            SizedBox(height: 2.h),
            Container(
              padding: EdgeInsets.all(3.w),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: const Color(0xFF10B981).withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  CustomIconWidget(
                    iconName: 'info',
                    color: const Color(0xFF10B981),
                    size: 16,
                  ),
                  SizedBox(width: 2.w),
                  Expanded(
                    child: Text(
                      'Stream is live and being recorded automatically',
                      style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                        color: const Color(0xFF10B981),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _saveUrl() {
    if (_urlController.text.isNotEmpty) {
      widget.onUpdateStreamUrl(_urlController.text);
    }
    setState(() => _isEditing = false);
  }
}
