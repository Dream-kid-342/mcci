import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class RegistrationHeaderWidget extends StatelessWidget {
  const RegistrationHeaderWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLogo(),
        SizedBox(height: 4.h),
        _buildWelcomeText(),
        SizedBox(height: 1.h),
        _buildSubtitleText(),
      ],
    );
  }

  Widget _buildLogo() {
    return Center(
      child: Container(
        width: 20.w,
        height: 20.w,
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(4.w),
          boxShadow: [
            BoxShadow(
              color: AppTheme.lightTheme.colorScheme.primary
                  .withValues(alpha: 0.2),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(4.w),
          child: Image.asset(
            'assets/images/logo.png',
            width: 20.w,
            height: 20.w,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeText() {
    return Text(
      'Join Our Community',
      style: AppTheme.lightTheme.textTheme.headlineMedium?.copyWith(
        color: AppTheme.lightTheme.colorScheme.onSurface,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  Widget _buildSubtitleText() {
    return Text(
      'Create your account to connect with Maranatha Christians Chapel Int\'l and access live services, sermons, and community features.',
      style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
        color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
        height: 1.5,
      ),
    );
  }
}
