// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';

class TimelineEntry extends StatelessWidget {
  final String day;
  final String hospital;
  final String department;
  final bool isFirst;
  final bool isLast;
  const TimelineEntry({
    super.key,
    required this.day,
    required this.hospital,
    required this.department,
    this.isFirst = false,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // timeline indicator
        SizedBox(
          width: 36,
          child: Column(
            children: [
              if (!isFirst)
                Container(width: 2, height: 12, color: AppColors.borderGrey)
              else
                const SizedBox(height: 12),
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: AppColors.secondaryBlue,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 4,
                    ),
                  ],
                ),
              ),
              if (!isLast)
                Container(width: 2, height: 48, color: AppColors.borderGrey),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  day,
                  style: GoogleFonts.inter(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  hospital,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark,
                  ),
                ),
                Text(
                  'Department : $department',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppColors.textGrey,
                  ),
                ),
                const SizedBox(height: 8),
                const Divider(height: 1, color: AppColors.borderGrey),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class TimelineYearHeader extends StatelessWidget {
  final String year;
  const TimelineYearHeader({super.key, required this.year});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8, top: 12),
      child: Text(
        year,
        style: GoogleFonts.inter(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: AppColors.secondaryBlue,
        ),
      ),
    );
  }
}

class TimelineMonthHeader extends StatelessWidget {
  final String month;
  const TimelineMonthHeader({super.key, required this.month});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        month,
        style: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: AppColors.textDark,
        ),
      ),
    );
  }
}
