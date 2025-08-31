import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class LivestreamVideoPlayer extends StatefulWidget {
  final bool isLive;
  final String? streamUrl;
  final VoidCallback? onFullscreenToggle;
  final VoidCallback? onQualitySelect;

  const LivestreamVideoPlayer({
    super.key,
    required this.isLive,
    this.streamUrl,
    this.onFullscreenToggle,
    this.onQualitySelect,
  });

  @override
  State<LivestreamVideoPlayer> createState() => _LivestreamVideoPlayerState();
}

class _LivestreamVideoPlayerState extends State<LivestreamVideoPlayer> {
  bool _showControls = true;
  bool _isPlaying = false;
  bool _isBuffering = false;
  String _selectedQuality = 'Auto';

  @override
  void initState() {
    super.initState();
    if (widget.isLive && widget.streamUrl != null) {
      _initializePlayer();
    }
  }

  void _initializePlayer() {
    setState(() {
      _isBuffering = true;
    });

    // Simulate player initialization
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isBuffering = false;
          _isPlaying = true;
        });
      }
    });
  }

  void _togglePlayPause() {
    setState(() {
      _isPlaying = !_isPlaying;
    });
  }

  void _toggleControls() {
    setState(() {
      _showControls = !_showControls;
    });
  }

  void _showQualitySelector() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.outline,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Video Quality',
                style: AppTheme.lightTheme.textTheme.titleMedium,
              ),
            ),
            ...['Auto', '1080p', '720p', '480p', '360p'].map(
              (quality) => ListTile(
                title: Text(quality),
                trailing: _selectedQuality == quality
                    ? CustomIconWidget(
                        iconName: 'check',
                        color: AppTheme.lightTheme.colorScheme.primary,
                        size: 20,
                      )
                    : null,
                onTap: () {
                  setState(() {
                    _selectedQuality = quality;
                  });
                  Navigator.pop(context);
                  widget.onQualitySelect?.call();
                },
              ),
            ),
            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: widget.isLive ? 56.h : 30.h,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          children: [
            // Video content area
            Positioned.fill(
              child: widget.isLive && widget.streamUrl != null
                  ? _buildLiveVideo()
                  : _buildOfflineContent(),
            ),

            // Controls overlay
            if (widget.isLive && _showControls)
              Positioned.fill(
                child: _buildControlsOverlay(),
              ),

            // Buffering indicator
            if (_isBuffering)
              Positioned.fill(
                child: Container(
                  color: Colors.black.withValues(alpha: 0.5),
                  child: const Center(
                    child: CircularProgressIndicator(
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLiveVideo() {
    return GestureDetector(
      onTap: _toggleControls,
      onDoubleTap: _togglePlayPause,
      child: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1a1a1a),
              Color(0xFF2d2d2d),
              Color(0xFF1a1a1a),
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CustomIconWidget(
                iconName: 'live_tv',
                color: Colors.white.withValues(alpha: 0.8),
                size: 48,
              ),
              SizedBox(height: 2.h),
              Text(
                'Live Stream Active',
                style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 1.h),
              Text(
                'Facebook Live Integration',
                style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOfflineContent() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.1),
            AppTheme.lightTheme.colorScheme.secondary.withValues(alpha: 0.1),
          ],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomIconWidget(
              iconName: 'tv_off',
              color: AppTheme.lightTheme.colorScheme.onSurface
                  .withValues(alpha: 0.6),
              size: 48,
            ),
            SizedBox(height: 2.h),
            Text(
              'No Live Stream',
              style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurface
                    .withValues(alpha: 0.8),
              ),
            ),
            SizedBox(height: 1.h),
            Text(
              'Check back during service times',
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

  Widget _buildControlsOverlay() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black.withValues(alpha: 0.7),
            Colors.transparent,
            Colors.black.withValues(alpha: 0.7),
          ],
        ),
      ),
      child: Stack(
        children: [
          // Top controls
          Positioned(
            top: 16,
            right: 16,
            child: Row(
              children: [
                _buildControlButton(
                  icon: 'hd',
                  label: _selectedQuality,
                  onTap: _showQualitySelector,
                ),
                SizedBox(width: 2.w),
                _buildControlButton(
                  icon: 'fullscreen',
                  onTap: widget.onFullscreenToggle,
                ),
              ],
            ),
          ),

          // Center play/pause button
          Center(
            child: _buildControlButton(
              icon: _isPlaying ? 'pause' : 'play_arrow',
              size: 56,
              onTap: _togglePlayPause,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required String icon,
    String? label,
    double size = 40,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(label != null ? 8 : 12),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(8),
        ),
        child: label != null
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomIconWidget(
                    iconName: icon,
                    color: Colors.white,
                    size: 16,
                  ),
                  SizedBox(width: 1.w),
                  Text(
                    label,
                    style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              )
            : CustomIconWidget(
                iconName: icon,
                color: Colors.white,
                size: size == 56 ? 32 : 20,
              ),
      ),
    );
  }
}
