import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/models/enums.dart';

class GoalBadge extends StatelessWidget {
  final MemberGoal goal;
  final bool isSmall;

  const GoalBadge({
    super.key,
    required this.goal,
    this.isSmall = false,
  });

  Color get _backgroundColor {
    switch (goal) {
      case MemberGoal.rehab:
        return AppColors.goalRehab.withValues(alpha: 0.1);
      case MemberGoal.diet:
        return AppColors.goalDiet.withValues(alpha: 0.1);
      case MemberGoal.bulk:
        return AppColors.goalBulk.withValues(alpha: 0.1);
      case MemberGoal.posture:
        return AppColors.goalPosture.withValues(alpha: 0.1);
      case MemberGoal.etc:
        return AppColors.goalEtc.withValues(alpha: 0.1);
    }
  }

  Color get _textColor {
    switch (goal) {
      case MemberGoal.rehab:
        return AppColors.goalRehab;
      case MemberGoal.diet:
        return AppColors.goalDiet;
      case MemberGoal.bulk:
        return AppColors.goalBulk;
      case MemberGoal.posture:
        return AppColors.goalPosture;
      case MemberGoal.etc:
        return AppColors.goalEtc;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isSmall ? 6 : 8,
        vertical: isSmall ? 2 : 4,
      ),
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        goal.label,
        style: TextStyle(
          fontSize: isSmall ? 10 : 12,
          fontWeight: FontWeight.w500,
          color: _textColor,
        ),
      ),
    );
  }
}
