import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../../core/constants/app_colors.dart';
import '../../../providers/auth/auth_provider.dart';
import '../../../providers/members/members_provider.dart';
import '../../../providers/verification/verification_provider.dart';
import '../calendar/trainer_calendar_screen.dart';

class TrainerStatisticsScreen extends ConsumerStatefulWidget {
  const TrainerStatisticsScreen({super.key});

  @override
  ConsumerState<TrainerStatisticsScreen> createState() => _TrainerStatisticsScreenState();
}

class _TrainerStatisticsScreenState extends ConsumerState<TrainerStatisticsScreen> {
  int _selectedTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final members = ref.watch(membersProvider);
    final scheduleItems = ref.watch(scheduleProvider);
    final user = ref.watch(currentUserProvider);

    // 통계 계산
    final totalMembers = members.length;
    final activeMembers = members.where((m) => m.remainingSessions > 0).length;
    final expiringMembers = members.where((m) => m.remainingSessions <= 5 && m.remainingSessions > 0).length;
    final expiredMembers = members.where((m) => m.remainingSessions <= 0).length;

    // 이번 주 / 이번 달 계산
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));

    // 이번 주 수업
    final thisWeekSessions = scheduleItems.where((s) {
      return s.date.isAfter(weekStart.subtract(const Duration(days: 1))) &&
             s.date.isBefore(now.add(const Duration(days: 7)));
    }).toList();
    final completedThisWeek = thisWeekSessions.where((s) => s.isCompleted).length;

    // 이번 달 수업
    final thisMonthSessions = scheduleItems.where((s) {
      return s.date.year == now.year && s.date.month == now.month;
    }).toList();
    final completedThisMonth = thisMonthSessions.where((s) => s.isCompleted).length;

    // 오늘 수업
    final todaySessions = scheduleItems.where((s) {
      return s.date.year == now.year &&
             s.date.month == now.month &&
             s.date.day == now.day;
    }).toList();
    final completedTodaySessions = todaySessions.where((s) => s.isCompleted).length;

    // 회원 유지율 계산 (활성 회원 / 전체 회원)
    final retentionRate = totalMembers > 0 ? (activeMembers / totalMembers * 100) : 0.0;

    // 회원별 인증 데이터 가져오기
    final memberUserIds = members.where((m) => m.userId != null && m.userId!.isNotEmpty)
        .map((m) => m.userId!)
        .toList();

    // 트레이너 인증 데이터
    final trainerVerificationsAsync = user != null
        ? ref.watch(trainerVerificationNotifierProvider(user.id))
        : const AsyncValue<List<dynamic>>.data([]);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('통계'),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.read(membersProvider.notifier).refresh();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 탭 선택
              _TabSelector(
                selectedIndex: _selectedTabIndex,
                onTabChanged: (index) {
                  setState(() => _selectedTabIndex = index);
                },
              ),
              const SizedBox(height: 24),

              // 선택된 탭에 따른 콘텐츠
              if (_selectedTabIndex == 0) ...[
                // 회원 현황
                _SectionTitle(title: '회원 현황'),
                const SizedBox(height: 16),
                _MemberOverviewChart(
                  activeMembers: activeMembers,
                  expiringMembers: expiringMembers,
                  expiredMembers: expiredMembers,
                  totalMembers: totalMembers,
                ),
                const SizedBox(height: 24),

                // 회원 유지율
                _SectionTitle(title: '회원 유지율'),
                const SizedBox(height: 16),
                _RetentionRateCard(
                  retentionRate: retentionRate,
                  activeMembers: activeMembers,
                  totalMembers: totalMembers,
                ),
                const SizedBox(height: 24),

                // 회원별 PT 진행 현황
                _SectionTitle(title: '회원별 PT 진행 현황'),
                const SizedBox(height: 16),
                if (members.isEmpty)
                  _EmptyCard(message: '등록된 회원이 없습니다')
                else
                  _MemberProgressList(members: members),
              ] else if (_selectedTabIndex == 1) ...[
                // PT 세션 현황
                _SectionTitle(title: 'PT 세션 현황'),
                const SizedBox(height: 16),
                _SessionOverviewCards(
                  todayTotal: todaySessions.length,
                  todayCompleted: completedTodaySessions,
                  weekTotal: thisWeekSessions.length,
                  weekCompleted: completedThisWeek,
                  monthTotal: thisMonthSessions.length,
                  monthCompleted: completedThisMonth,
                ),
                const SizedBox(height: 24),

                // 주간 PT 수업 분포
                _SectionTitle(title: '이번 주 PT 수업'),
                const SizedBox(height: 16),
                _WeeklySessionChart(
                  sessions: thisWeekSessions,
                  weekStart: weekStart,
                ),
                const SizedBox(height: 24),

                // 회원별 출석률
                _SectionTitle(title: '회원별 PT 현황'),
                const SizedBox(height: 16),
                if (members.isEmpty)
                  _EmptyCard(message: '등록된 회원이 없습니다')
                else
                  _MemberAttendanceList(
                    members: members,
                    scheduleItems: scheduleItems,
                  ),
              ] else ...[
                // 인증 현황
                _SectionTitle(title: '인증 현황 요약'),
                const SizedBox(height: 16),
                trainerVerificationsAsync.when(
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, _) => _ErrorCard(message: '인증 데이터를 불러올 수 없습니다'),
                  data: (verifications) {
                    // 이번 주 인증
                    final thisWeekVerifications = verifications.where((v) {
                      return v.createdAt.isAfter(weekStart.subtract(const Duration(days: 1)));
                    }).toList();

                    final weeklyMealCount = thisWeekVerifications.where((v) => v.type.value == 'meal').length;
                    final weeklyExerciseCount = thisWeekVerifications.where((v) => v.type.value == 'exercise').length;
                    final uncheckedCount = verifications.where((v) => !v.isChecked).length;

                    return Column(
                      children: [
                        _VerificationOverviewCard(
                          weeklyMealCount: weeklyMealCount,
                          weeklyExerciseCount: weeklyExerciseCount,
                          uncheckedCount: uncheckedCount,
                          totalMembers: memberUserIds.length,
                        ),
                        const SizedBox(height: 24),
                        // 회원별 인증 현황
                        _SectionTitle(title: '회원별 이번 주 인증'),
                        const SizedBox(height: 16),
                        _MemberVerificationList(
                          members: members,
                          verifications: verifications,
                          weekStart: weekStart,
                        ),
                      ],
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TabSelector extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onTabChanged;

  const _TabSelector({
    required this.selectedIndex,
    required this.onTabChanged,
  });

  @override
  Widget build(BuildContext context) {
    final tabs = ['회원', 'PT 세션', '인증'];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: tabs.asMap().entries.map((entry) {
          final isSelected = entry.key == selectedIndex;
          return Expanded(
            child: GestureDetector(
              onTap: () => onTabChanged(entry.key),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    entry.value,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? Colors.white : AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _MemberOverviewChart extends StatelessWidget {
  final int activeMembers;
  final int expiringMembers;
  final int expiredMembers;
  final int totalMembers;

  const _MemberOverviewChart({
    required this.activeMembers,
    required this.expiringMembers,
    required this.expiredMembers,
    required this.totalMembers,
  });

  @override
  Widget build(BuildContext context) {
    if (totalMembers == 0) {
      return _EmptyCard(message: '등록된 회원이 없습니다');
    }

    final pureActiveMembers = activeMembers - expiringMembers;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          // 파이 차트
          SizedBox(
            width: 120,
            height: 120,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 30,
                sections: [
                  if (pureActiveMembers > 0)
                    PieChartSectionData(
                      value: pureActiveMembers.toDouble(),
                      color: AppColors.success,
                      radius: 25,
                      showTitle: false,
                    ),
                  if (expiringMembers > 0)
                    PieChartSectionData(
                      value: expiringMembers.toDouble(),
                      color: AppColors.warning,
                      radius: 25,
                      showTitle: false,
                    ),
                  if (expiredMembers > 0)
                    PieChartSectionData(
                      value: expiredMembers.toDouble(),
                      color: AppColors.error,
                      radius: 25,
                      showTitle: false,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 24),
          // 범례
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _LegendItem(
                  color: AppColors.success,
                  label: '활성',
                  count: pureActiveMembers,
                ),
                const SizedBox(height: 12),
                _LegendItem(
                  color: AppColors.warning,
                  label: '만료 예정',
                  count: expiringMembers,
                ),
                const SizedBox(height: 12),
                _LegendItem(
                  color: AppColors.error,
                  label: '만료',
                  count: expiredMembers,
                ),
                const Divider(height: 24),
                Text(
                  '전체 $totalMembers명',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final int count;

  const _LegendItem({
    required this.color,
    required this.label,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Text(
          '$count명',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _RetentionRateCard extends StatelessWidget {
  final double retentionRate;
  final int activeMembers;
  final int totalMembers;

  const _RetentionRateCard({
    required this.retentionRate,
    required this.activeMembers,
    required this.totalMembers,
  });

  @override
  Widget build(BuildContext context) {
    final rateColor = retentionRate >= 80
        ? AppColors.success
        : retentionRate >= 50
            ? AppColors.warning
            : AppColors.error;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${retentionRate.toStringAsFixed(1)}%',
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: rateColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '활성 회원 $activeMembers명 / 전체 $totalMembers명',
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: retentionRate / 100,
              minHeight: 8,
              backgroundColor: AppColors.border,
              valueColor: AlwaysStoppedAnimation<Color>(rateColor),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _RateIndicator(label: '위험', color: AppColors.error, range: '0-49%'),
              _RateIndicator(label: '주의', color: AppColors.warning, range: '50-79%'),
              _RateIndicator(label: '양호', color: AppColors.success, range: '80%+'),
            ],
          ),
        ],
      ),
    );
  }
}

class _RateIndicator extends StatelessWidget {
  final String label;
  final Color color;
  final String range;

  const _RateIndicator({
    required this.label,
    required this.color,
    required this.range,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          range,
          style: const TextStyle(
            fontSize: 10,
            color: AppColors.textTertiary,
          ),
        ),
      ],
    );
  }
}

class _MemberProgressList extends StatelessWidget {
  final List<Member> members;

  const _MemberProgressList({required this.members});

  @override
  Widget build(BuildContext context) {
    // 잔여 횟수 기준 정렬 (적은 순)
    final sortedMembers = [...members]..sort((a, b) => a.remainingSessions.compareTo(b.remainingSessions));

    return Column(
      children: sortedMembers.take(10).map((member) {
        final progress = member.totalSessions > 0
            ? member.currentSession / member.totalSessions
            : 0.0;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                        child: Text(
                          member.name.isNotEmpty ? member.name[0] : '?',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        member.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: member.remainingSessions <= 5
                          ? AppColors.warning.withValues(alpha: 0.1)
                          : AppColors.success.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '잔여 ${member.remainingSessions}회',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: member.remainingSessions <= 5
                            ? AppColors.warning
                            : AppColors.success,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 6,
                        backgroundColor: AppColors.border,
                        valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${member.currentSession}/${member.totalSessions}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _SessionOverviewCards extends StatelessWidget {
  final int todayTotal;
  final int todayCompleted;
  final int weekTotal;
  final int weekCompleted;
  final int monthTotal;
  final int monthCompleted;

  const _SessionOverviewCards({
    required this.todayTotal,
    required this.todayCompleted,
    required this.weekTotal,
    required this.weekCompleted,
    required this.monthTotal,
    required this.monthCompleted,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _SessionStatCard(
            title: '오늘',
            completed: todayCompleted,
            total: todayTotal,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SessionStatCard(
            title: '이번 주',
            completed: weekCompleted,
            total: weekTotal,
            color: AppColors.info,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SessionStatCard(
            title: '이번 달',
            completed: monthCompleted,
            total: monthTotal,
            color: AppColors.success,
          ),
        ),
      ],
    );
  }
}

class _SessionStatCard extends StatelessWidget {
  final String title;
  final int completed;
  final int total;
  final Color color;

  const _SessionStatCard({
    required this.title,
    required this.completed,
    required this.total,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final progress = total > 0 ? completed / total : 0.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 50,
                height: 50,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 5,
                  backgroundColor: AppColors.border,
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
              ),
              Text(
                '$completed',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '/ $total회',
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

class _WeeklySessionChart extends StatelessWidget {
  final List<ScheduleItem> sessions;
  final DateTime weekStart;

  const _WeeklySessionChart({
    required this.sessions,
    required this.weekStart,
  });

  @override
  Widget build(BuildContext context) {
    // 각 요일별 세션 수 계산
    final weekDays = List.generate(7, (i) => weekStart.add(Duration(days: i)));
    final dailyData = weekDays.map((day) {
      final count = sessions.where((s) {
        return s.date.year == day.year &&
               s.date.month == day.month &&
               s.date.day == day.day;
      }).length;
      return count.toDouble();
    }).toList();

    final maxCount = dailyData.reduce((a, b) => a > b ? a : b);
    final maxY = maxCount > 0 ? maxCount + 2 : 5.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 200,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: maxY,
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      return BarTooltipItem(
                        '${rod.toY.toInt()}회',
                        const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      getTitlesWidget: (value, meta) {
                        if (value % 1 != 0) return const SizedBox.shrink();
                        return Text(
                          '${value.toInt()}',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 10,
                          ),
                        );
                      },
                    ),
                  ),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      getTitlesWidget: (value, meta) {
                        const weekDayLabels = ['월', '화', '수', '목', '금', '토', '일'];
                        final index = value.toInt();
                        if (index < 0 || index >= 7) return const SizedBox.shrink();

                        final isToday = weekDays[index].day == DateTime.now().day &&
                                        weekDays[index].month == DateTime.now().month;

                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            weekDayLabels[index],
                            style: TextStyle(
                              color: isToday ? AppColors.primary : AppColors.textSecondary,
                              fontSize: 12,
                              fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 1,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: AppColors.border,
                      strokeWidth: 1,
                    );
                  },
                ),
                borderData: FlBorderData(show: false),
                barGroups: dailyData.asMap().entries.map((entry) {
                  final isToday = weekDays[entry.key].day == DateTime.now().day &&
                                  weekDays[entry.key].month == DateTime.now().month;
                  return BarChartGroupData(
                    x: entry.key,
                    barRods: [
                      BarChartRodData(
                        toY: entry.value,
                        color: isToday ? AppColors.primary : AppColors.primary.withValues(alpha: 0.5),
                        width: 20,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '총 ${sessions.length}회 예정',
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _MemberAttendanceList extends StatelessWidget {
  final List<Member> members;
  final List<ScheduleItem> scheduleItems;

  const _MemberAttendanceList({
    required this.members,
    required this.scheduleItems,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: members.take(10).map((member) {
        // 해당 회원의 모든 세션
        final memberSessions = scheduleItems.where((s) => s.memberId == member.id).toList();
        final completedSessions = memberSessions.where((s) => s.isCompleted).length;
        final totalScheduled = memberSessions.length;
        final attendanceRate = totalScheduled > 0 ? (completedSessions / totalScheduled * 100) : 0.0;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                child: Text(
                  member.name.isNotEmpty ? member.name[0] : '?',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      member.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '진행 $completedSessions / 예정 $totalScheduled회',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${attendanceRate.toStringAsFixed(0)}%',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: attendanceRate >= 80
                          ? AppColors.success
                          : attendanceRate >= 50
                              ? AppColors.warning
                              : AppColors.error,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    '출석률',
                    style: TextStyle(
                      fontSize: 10,
                      color: AppColors.textTertiary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _VerificationOverviewCard extends StatelessWidget {
  final int weeklyMealCount;
  final int weeklyExerciseCount;
  final int uncheckedCount;
  final int totalMembers;

  const _VerificationOverviewCard({
    required this.weeklyMealCount,
    required this.weeklyExerciseCount,
    required this.uncheckedCount,
    required this.totalMembers,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
                child: _VerificationStatItem(
                  icon: Icons.restaurant,
                  label: '이번 주 식단',
                  count: weeklyMealCount,
                  color: AppColors.success,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _VerificationStatItem(
                  icon: Icons.fitness_center,
                  label: '이번 주 운동',
                  count: weeklyExerciseCount,
                  color: AppColors.error,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: uncheckedCount > 0
                  ? AppColors.warning.withValues(alpha: 0.1)
                  : AppColors.success.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  uncheckedCount > 0 ? Icons.notifications_active : Icons.check_circle,
                  color: uncheckedCount > 0 ? AppColors.warning : AppColors.success,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  uncheckedCount > 0
                      ? '미확인 인증 $uncheckedCount개'
                      : '모든 인증을 확인했습니다',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: uncheckedCount > 0 ? AppColors.warning : AppColors.success,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VerificationStatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final int count;
  final Color color;

  const _VerificationStatItem({
    required this.icon,
    required this.label,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            '$count회',
            style: TextStyle(
              fontSize: 24,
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
      ),
    );
  }
}

class _MemberVerificationList extends StatelessWidget {
  final List<Member> members;
  final List verifications;
  final DateTime weekStart;

  const _MemberVerificationList({
    required this.members,
    required this.verifications,
    required this.weekStart,
  });

  @override
  Widget build(BuildContext context) {
    // 앱 연결된 회원만 필터링
    final linkedMembers = members.where((m) => m.userId != null && m.userId!.isNotEmpty).toList();

    if (linkedMembers.isEmpty) {
      return _EmptyCard(message: '앱에 연결된 회원이 없습니다');
    }

    return Column(
      children: linkedMembers.take(10).map((member) {
        // 해당 회원의 이번 주 인증
        final memberVerifications = verifications.where((v) {
          return v.memberId == member.userId &&
                 v.createdAt.isAfter(weekStart.subtract(const Duration(days: 1)));
        }).toList();

        final mealCount = memberVerifications.where((v) => v.type.value == 'meal').length;
        final exerciseCount = memberVerifications.where((v) => v.type.value == 'exercise').length;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                child: Text(
                  member.name.isNotEmpty ? member.name[0] : '?',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  member.name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Row(
                children: [
                  _MiniVerificationBadge(
                    icon: Icons.restaurant,
                    count: mealCount,
                    color: AppColors.success,
                  ),
                  const SizedBox(width: 8),
                  _MiniVerificationBadge(
                    icon: Icons.fitness_center,
                    count: exerciseCount,
                    color: AppColors.error,
                  ),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _MiniVerificationBadge extends StatelessWidget {
  final IconData icon;
  final int count;
  final Color color;

  const _MiniVerificationBadge({
    required this.icon,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            '$count',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  final String message;

  const _EmptyCard({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.inbox_outlined,
              size: 48,
              color: AppColors.textTertiary,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  final String message;

  const _ErrorCard({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.2)),
      ),
      child: Center(
        child: Text(
          message,
          style: TextStyle(
            color: AppColors.error,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
