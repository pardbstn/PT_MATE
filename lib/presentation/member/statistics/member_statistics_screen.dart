import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../providers/auth/auth_provider.dart';
import '../../../providers/member/member_pt_provider.dart';
import '../../../providers/verification/verification_provider.dart';

class MemberStatisticsScreen extends ConsumerWidget {
  const MemberStatisticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);

    // 트레이너 연결 여부 확인
    final trainerId = user?.trainerId;
    final hasTrainer = trainerId != null && trainerId.isNotEmpty;

    if (!hasTrainer || user == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.pop(),
          ),
          title: const Text('내 통계'),
        ),
        body: const Center(
          child: Text(
            '트레이너와 연결 후 이용 가능합니다',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
      );
    }

    final ptInfo = ref.watch(memberPTProvider(MemberPTParams(
      memberId: user.id,
      trainerId: trainerId,
    )));

    final currentSession = ptInfo.currentSession;
    final totalSessions = ptInfo.totalSessions;
    final remainingSessions = ptInfo.remainingSessions;
    final progress = totalSessions > 0 ? currentSession / totalSessions : 0.0;

    // 인증 기록 가져오기
    final verificationsAsync = ref.watch(memberVerificationsProvider(user.id));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('내 통계'),
      ),
      body: ptInfo.isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // PT 진행률
                const Text(
                  'PT 진행 현황',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      // 큰 원형 진행률
                      SizedBox(
                        width: 150,
                        height: 150,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 150,
                              height: 150,
                              child: CircularProgressIndicator(
                                value: progress,
                                strokeWidth: 12,
                                backgroundColor: AppColors.border,
                                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '${(progress * 100).toInt()}%',
                                  style: const TextStyle(
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                                Text(
                                  '$currentSession / $totalSessions',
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
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _StatColumn(
                            label: '완료',
                            value: '$currentSession회',
                            color: AppColors.success,
                          ),
                          Container(
                            width: 1,
                            height: 40,
                            color: AppColors.border,
                          ),
                          _StatColumn(
                            label: '잔여',
                            value: '$remainingSessions회',
                            color: remainingSessions <= 5 ? AppColors.warning : AppColors.primary,
                          ),
                          Container(
                            width: 1,
                            height: 40,
                            color: AppColors.border,
                          ),
                          _StatColumn(
                            label: '전체',
                            value: '$totalSessions회',
                            color: AppColors.textSecondary,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // 이번 주 인증 현황
                const Text(
                  '이번 주 인증 현황',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                verificationsAsync.when(
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Center(
                      child: Text('인증 데이터를 불러올 수 없습니다'),
                    ),
                  ),
                  data: (verifications) {
                    // 이번 주 인증 필터링
                    final now = DateTime.now();
                    final weekStart = now.subtract(Duration(days: now.weekday - 1));
                    final thisWeekVerifications = verifications.where((v) {
                      return v.createdAt.isAfter(weekStart.subtract(const Duration(days: 1)));
                    }).toList();

                    final mealCount = thisWeekVerifications.where((v) => v.type.value == 'meal').length;
                    final exerciseCount = thisWeekVerifications.where((v) => v.type.value == 'exercise').length;

                    return Row(
                      children: [
                        Expanded(
                          child: _VerificationStatCard(
                            title: '식단 인증',
                            count: mealCount,
                            icon: Icons.restaurant,
                            color: AppColors.success,
                            goal: 21, // 하루 3끼 x 7일
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _VerificationStatCard(
                            title: '운동 인증',
                            count: exerciseCount,
                            icon: Icons.fitness_center,
                            color: AppColors.error,
                            goal: 7, // 일주일 7회 목표
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 32),

                // 인증 달력 (간단한 버전)
                const Text(
                  '최근 인증 기록',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                verificationsAsync.when(
                  loading: () => const SizedBox.shrink(),
                  error: (_, _) => const SizedBox.shrink(),
                  data: (verifications) {
                    // 최근 7일 인증 기록
                    final recentDays = List.generate(7, (i) {
                      return DateTime.now().subtract(Duration(days: 6 - i));
                    });

                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: recentDays.map((day) {
                          final dayVerifications = verifications.where((v) {
                            return v.createdAt.year == day.year &&
                                   v.createdAt.month == day.month &&
                                   v.createdAt.day == day.day;
                          }).toList();

                          final hasMeal = dayVerifications.any((v) => v.type.value == 'meal');
                          final hasExercise = dayVerifications.any((v) => v.type.value == 'exercise');
                          final isToday = day.year == DateTime.now().year &&
                                          day.month == DateTime.now().month &&
                                          day.day == DateTime.now().day;

                          return _DayCell(
                            day: day,
                            hasMeal: hasMeal,
                            hasExercise: hasExercise,
                            isToday: isToday,
                          );
                        }).toList(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatColumn({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _VerificationStatCard extends StatelessWidget {
  final String title;
  final int count;
  final IconData icon;
  final Color color;
  final int goal;

  const _VerificationStatCard({
    required this.title,
    required this.count,
    required this.icon,
    required this.color,
    required this.goal,
  });

  @override
  Widget build(BuildContext context) {
    final progress = goal > 0 ? (count / goal).clamp(0.0, 1.0) : 0.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 12),
          Text(
            '$count회',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: AppColors.border,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '목표 $goal회',
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  final DateTime day;
  final bool hasMeal;
  final bool hasExercise;
  final bool isToday;

  const _DayCell({
    required this.day,
    required this.hasMeal,
    required this.hasExercise,
    required this.isToday,
  });

  String get _weekdayLabel {
    const labels = ['월', '화', '수', '목', '금', '토', '일'];
    return labels[day.weekday - 1];
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          _weekdayLabel,
          style: TextStyle(
            fontSize: 12,
            color: isToday ? AppColors.primary : AppColors.textSecondary,
            fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: isToday ? AppColors.primary.withValues(alpha: 0.1) : null,
            borderRadius: BorderRadius.circular(8),
            border: isToday ? Border.all(color: AppColors.primary) : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (hasMeal || hasExercise)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (hasMeal)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.success,
                          shape: BoxShape.circle,
                        ),
                      ),
                    if (hasMeal && hasExercise) const SizedBox(width: 2),
                    if (hasExercise)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.error,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                )
              else
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${day.day}',
          style: TextStyle(
            fontSize: 12,
            color: isToday ? AppColors.primary : AppColors.textPrimary,
            fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}
