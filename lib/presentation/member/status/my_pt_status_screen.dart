import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../providers/auth/auth_provider.dart';
import '../../../providers/member/member_pt_provider.dart';
import '../../../providers/schedule/schedule_provider.dart';
import '../../../data/models/enums.dart';

class MyPtStatusScreen extends ConsumerWidget {
  const MyPtStatusScreen({super.key});

  Color _getGoalColorValue(MemberGoal? goal) {
    switch (goal) {
      case MemberGoal.diet:
        return AppColors.goalDiet;
      case MemberGoal.bulk:
        return AppColors.primary;
      case MemberGoal.posture:
        return AppColors.warning;
      case MemberGoal.rehab:
        return AppColors.error;
      case MemberGoal.etc:
        return AppColors.textSecondary;
      default:
        return AppColors.goalDiet;
    }
  }

  String _getCurrentPhase(int currentSession) {
    if (currentSession <= 6) {
      return '자세 습득 (1~6회차)';
    } else if (currentSession <= 18) {
      return '근비대 (7~18회차)';
    } else {
      return '유지/강화 (19회차~)';
    }
  }

  String _getNextPhase(int currentSession) {
    if (currentSession <= 6) {
      return '근비대 (7~18회차)';
    } else if (currentSession <= 18) {
      return '유지/강화 (19회차~)';
    } else {
      return '-';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);

    if (user == null || user.trainerId == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.pop(),
          ),
          title: const Text('내 PT 현황'),
        ),
        body: const Center(child: Text('로그인이 필요합니다')),
      );
    }

    final ptInfo = ref.watch(memberPTProvider(MemberPTParams(
      memberId: user.id,
      trainerId: user.trainerId!,
    )));

    if (ptInfo.isLoading) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.pop(),
          ),
          title: const Text('내 PT 현황'),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final memberData = ptInfo.memberData;
    final memberName = user.name;
    final trainerName = ptInfo.trainerName;
    final currentSession = ptInfo.currentSession;
    final totalSessions = ptInfo.totalSessions;
    final remainingSessions = ptInfo.remainingSessions;
    final startDate = memberData?.startDate != null
        ? '${memberData!.startDate.year}.${memberData.startDate.month.toString().padLeft(2, '0')}.${memberData.startDate.day.toString().padLeft(2, '0')}'
        : '-';
    final goalEnum = memberData?.goal ?? MemberGoal.diet;
    final goal = goalEnum.label;
    final goalColor = _getGoalColorValue(goalEnum);

    // 이번 달 출석 정보 (일정에서 계산)
    final schedulesAsync = ref.watch(memberSchedulesProvider(user.id));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('내 PT 현황'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 프로필 카드
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                    child: Text(
                      memberName.isNotEmpty ? memberName[0] : '?',
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    memberName,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: goalColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      goal,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: goalColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.person,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$trainerName 트레이너',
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
            const SizedBox(height: 24),

            // PT 진행 현황
            const Text(
              'PT 진행 현황',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _StatItem(
                          label: '완료',
                          value: '$currentSession회',
                          color: AppColors.success,
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 40,
                        color: AppColors.border,
                      ),
                      Expanded(
                        child: _StatItem(
                          label: '남은 횟수',
                          value: '$remainingSessions회',
                          color: AppColors.primary,
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 40,
                        color: AppColors.border,
                      ),
                      Expanded(
                        child: _StatItem(
                          label: '전체',
                          value: '$totalSessions회',
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: totalSessions > 0 ? currentSession / totalSessions : 0,
                      backgroundColor: AppColors.border,
                      valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                      minHeight: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    totalSessions > 0
                        ? '${(currentSession / totalSessions * 100).toStringAsFixed(1)}% 진행'
                        : '0% 진행',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 수업 정보
            const Text(
              '수업 정보',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  _InfoRow(label: '시작일', value: startDate),
                  const Divider(height: 24),
                  _InfoRow(label: '현재 단계', value: _getCurrentPhase(currentSession)),
                  const Divider(height: 24),
                  _InfoRow(label: '다음 단계', value: _getNextPhase(currentSession)),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 이번 달 출석
            const Text(
              '이번 달 출석',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            schedulesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => _buildAttendanceCard(0, 0),
              data: (schedules) {
                // 이번 달 일정 필터링
                final now = DateTime.now();
                final monthStart = DateTime(now.year, now.month, 1);
                final monthEnd = DateTime(now.year, now.month + 1, 1);

                final thisMonthSchedules = schedules.where((s) =>
                    s.scheduledAt.isAfter(monthStart) &&
                    s.scheduledAt.isBefore(monthEnd)).toList();

                // 완료된 일정 (출석)
                final completedCount = thisMonthSchedules
                    .where((s) => s.status == ScheduleStatus.completed)
                    .length;

                // 결석 (cancelled 또는 noshow)
                final absentCount = thisMonthSchedules
                    .where((s) =>
                        s.status == ScheduleStatus.cancelled ||
                        s.status == ScheduleStatus.noShow)
                    .length;

                return _buildAttendanceCard(completedCount, absentCount);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttendanceCard(int attendance, int absence) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              children: [
                const Text(
                  '출석',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.check_circle,
                      color: AppColors.success,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$attendance회',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            width: 1,
            height: 50,
            color: AppColors.border,
          ),
          Expanded(
            child: Column(
              children: [
                const Text(
                  '결석',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.cancel,
                      color: AppColors.error,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$absence회',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatItem({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
