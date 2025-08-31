import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class FinancialOverviewWidget extends StatelessWidget {
  final double offeringAmount;
  final double titheAmount;
  final double developmentAmount;
  final VoidCallback onViewReports;
  final VoidCallback onExportFinancials;

  const FinancialOverviewWidget({
    super.key,
    required this.offeringAmount,
    required this.titheAmount,
    required this.developmentAmount,
    required this.onViewReports,
    required this.onExportFinancials,
  });

  @override
  Widget build(BuildContext context) {
    final totalAmount = offeringAmount + titheAmount + developmentAmount;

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
                iconName: 'account_balance_wallet',
                color: const Color(0xFF10B981),
                size: 20,
              ),
              SizedBox(width: 2.w),
              Text(
                'Financial Overview',
                style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: 3.h),

          // Total Amount Card
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF10B981),
                  const Color(0xFF10B981).withValues(alpha: 0.8),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text(
                  'Total Donations Today',
                  style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
                SizedBox(height: 1.h),
                Text(
                  'KES ${totalAmount.toStringAsFixed(2)}',
                  style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 3.h),

          // Donation Categories
          Row(
            children: [
              Expanded(
                child: _buildDonationCard(
                  'Offering',
                  offeringAmount,
                  'volunteer_activism',
                  const Color(0xFF3B82F6),
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: _buildDonationCard(
                  'Tithe',
                  titheAmount,
                  'church',
                  const Color(0xFF8B5CF6),
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: _buildDonationCard(
                  'Development',
                  developmentAmount,
                  'construction',
                  const Color(0xFFF59E0B),
                ),
              ),
            ],
          ),

          SizedBox(height: 3.h),

          // Pie Chart
          if (totalAmount > 0) ...[
            Text(
              'Donation Distribution',
              style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 2.h),
            SizedBox(
              height: 25.h,
              child: PieChart(
                PieChartData(
                  sections: _buildPieChartSections(),
                  centerSpaceRadius: 8.w,
                  sectionsSpace: 2,
                  startDegreeOffset: -90,
                ),
              ),
            ),
            SizedBox(height: 2.h),
            _buildLegend(),
          ],

          SizedBox(height: 3.h),

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onViewReports,
                  icon: CustomIconWidget(
                    iconName: 'bar_chart',
                    color: AppTheme.lightTheme.colorScheme.primary,
                    size: 18,
                  ),
                  label: Text('View Reports'),
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 2.h),
                  ),
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onExportFinancials,
                  icon: CustomIconWidget(
                    iconName: 'download',
                    color: Colors.white,
                    size: 18,
                  ),
                  label: Text('Export CSV'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    padding: EdgeInsets.symmetric(vertical: 2.h),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDonationCard(
    String title,
    double amount,
    String iconName,
    Color color,
  ) {
    return Container(
      padding: EdgeInsets.all(2.w),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        children: [
          CustomIconWidget(
            iconName: iconName,
            color: color,
            size: 20,
          ),
          SizedBox(height: 1.h),
          Text(
            'KES ${amount.toStringAsFixed(0)}',
            style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          Text(
            title,
            style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurface
                  .withValues(alpha: 0.7),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  List<PieChartSectionData> _buildPieChartSections() {
    final totalAmount = offeringAmount + titheAmount + developmentAmount;

    if (totalAmount == 0) return [];

    return [
      PieChartSectionData(
        color: const Color(0xFF3B82F6),
        value: offeringAmount,
        title: '${((offeringAmount / totalAmount) * 100).toStringAsFixed(1)}%',
        radius: 8.w,
        titleStyle: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
      PieChartSectionData(
        color: const Color(0xFF8B5CF6),
        value: titheAmount,
        title: '${((titheAmount / totalAmount) * 100).toStringAsFixed(1)}%',
        radius: 8.w,
        titleStyle: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
      PieChartSectionData(
        color: const Color(0xFFF59E0B),
        value: developmentAmount,
        title:
            '${((developmentAmount / totalAmount) * 100).toStringAsFixed(1)}%',
        radius: 8.w,
        titleStyle: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
    ];
  }

  Widget _buildLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildLegendItem('Offering', const Color(0xFF3B82F6)),
        _buildLegendItem('Tithe', const Color(0xFF8B5CF6)),
        _buildLegendItem('Development', const Color(0xFFF59E0B)),
      ],
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 3.w,
          height: 3.w,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        SizedBox(width: 1.w),
        Text(
          label,
          style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
            color: AppTheme.lightTheme.colorScheme.onSurface
                .withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }
}
