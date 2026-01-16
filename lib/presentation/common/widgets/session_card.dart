import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/models/enums.dart';
import 'goal_badge.dart';

class SessionCard extends StatelessWidget {
  final String time;
  final String memberName;
  final MemberGoal goal;
  final int currentSession;
  final int totalSessions;
  final VoidCallback? onTap;

  const SessionCard({
    super.key,
    required this.time,
    required this.memberName,
    required this.goal,
    required this.currentSession,
    required this.totalSessions,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              time,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              memberName,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                GoalBadge(goal: goal),
                const SizedBox(width: 8),
                Text(
                  '$currentSession/$totalSessions회차',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
