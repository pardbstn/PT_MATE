import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../providers/auth/auth_provider.dart';
import '../../../providers/member/member_pt_provider.dart';
import '../../../providers/verification/verification_provider.dart';
import '../../../providers/statistics/statistics_provider.dart';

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

    // Body Records 가져오기
    final bodyRecordsAsync = ref.watch(memberBodyRecordsProvider(user.id));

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
          : RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(memberBodyRecordsProvider(user.id));
                ref.invalidate(memberVerificationsProvider(user.id));
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // PT 진행률
                    _SectionTitle(title: 'PT 진행 현황'),
                    const SizedBox(height: 16),
                    _PTProgressCard(
                      currentSession: currentSession,
                      totalSessions: totalSessions,
                      remainingSessions: remainingSessions,
                      progress: progress,
                    ),
                    const SizedBox(height: 32),

                    // 체중 변화 그래프
                    _SectionTitle(title: '체중 변화'),
                    const SizedBox(height: 16),
                    bodyRecordsAsync.when(
                      loading: () => const _LoadingChart(),
                      error: (e, _) => _ErrorCard(message: '체중 데이터를 불러올 수 없습니다'),
                      data: (records) {
                        final weightRecords = records
                            .where((r) => r.weight != null)
                            .toList();

                        if (weightRecords.isEmpty) {
                          return _EmptyChart(message: '아직 체중 기록이 없습니다');
                        }

                        return _WeightChart(records: weightRecords);
                      },
                    ),
                    const SizedBox(height: 32),

                    // 골격근/체지방 변화 그래프
                    _SectionTitle(title: '체성분 변화'),
                    const SizedBox(height: 16),
                    bodyRecordsAsync.when(
                      loading: () => const _LoadingChart(),
                      error: (e, _) => _ErrorCard(message: '체성분 데이터를 불러올 수 없습니다'),
                      data: (records) {
                        final compositionRecords = records
                            .where((r) => r.muscleMass != null || r.bodyFatPercentage != null)
                            .toList();

                        if (compositionRecords.isEmpty) {
                          return _EmptyChart(message: '아직 체성분 기록이 없습니다');
                        }

                        return _BodyCompositionChart(records: compositionRecords);
                      },
                    ),
                    const SizedBox(height: 32),

                    // 인증 완료율
                    _SectionTitle(title: '인증 완료율'),
                    const SizedBox(height: 16),
                    verificationsAsync.when(
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (e, _) => _ErrorCard(message: '인증 데이터를 불러올 수 없습니다'),
                      data: (verifications) {
                        final now = DateTime.now();

                        // 이번 주 계산
                        final weekStart = now.subtract(Duration(days: now.weekday - 1));
                        final thisWeekVerifications = verifications.where((v) {
                          return v.createdAt.isAfter(weekStart.subtract(const Duration(days: 1)));
                        }).toList();

                        final weeklyMealCount = thisWeekVerifications.where((v) => v.type.value == 'meal').length;
                        final weeklyExerciseCount = thisWeekVerifications.where((v) => v.type.value == 'exercise').length;

                        // 이번 달 계산
                        final monthStart = DateTime(now.year, now.month, 1);
                        final thisMonthVerifications = verifications.where((v) {
                          return v.createdAt.isAfter(monthStart.subtract(const Duration(days: 1)));
                        }).toList();

                        final monthlyMealCount = thisMonthVerifications.where((v) => v.type.value == 'meal').length;
                        final monthlyExerciseCount = thisMonthVerifications.where((v) => v.type.value == 'exercise').length;

                        return _VerificationRateCard(
                          weeklyMealCount: weeklyMealCount,
                          weeklyExerciseCount: weeklyExerciseCount,
                          monthlyMealCount: monthlyMealCount,
                          monthlyExerciseCount: monthlyExerciseCount,
                        );
                      },
                    ),
                    const SizedBox(height: 32),

                    // 최근 인증 기록 (주간 캘린더)
                    _SectionTitle(title: '최근 7일 인증 기록'),
                    const SizedBox(height: 16),
                    verificationsAsync.when(
                      loading: () => const SizedBox.shrink(),
                      error: (e, s) => const SizedBox.shrink(),
                      data: (verifications) {
                        return _WeeklyVerificationCalendar(verifications: verifications);
                      },
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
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

class _PTProgressCard extends StatelessWidget {
  final int currentSession;
  final int totalSessions;
  final int remainingSessions;
  final double progress;

  const _PTProgressCard({
    required this.currentSession,
    required this.totalSessions,
    required this.remainingSessions,
    required this.progress,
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

class _WeightChart extends StatelessWidget {
  final List<BodyRecordData> records;

  const _WeightChart({required this.records});

  @override
  Widget build(BuildContext context) {
    if (records.isEmpty) {
      return _EmptyChart(message: '체중 기록이 없습니다');
    }

    // 최근 10개 데이터만 표시
    final displayRecords = records.length > 10 ? records.sublist(records.length - 10) : records;

    final weights = displayRecords.map((r) => r.weight ?? 0.0).toList();
    final minWeight = weights.reduce((a, b) => a < b ? a : b) - 2;
    final maxWeight = weights.reduce((a, b) => a > b ? a : b) + 2;

    // 첫 기록과 마지막 기록의 변화량
    final firstWeight = displayRecords.first.weight ?? 0;
    final lastWeight = displayRecords.last.weight ?? 0;
    final weightChange = lastWeight - firstWeight;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 변화량 표시
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${lastWeight.toStringAsFixed(1)}kg',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '현재 체중',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: weightChange < 0
                      ? AppColors.success.withValues(alpha: 0.1)
                      : weightChange > 0
                          ? AppColors.error.withValues(alpha: 0.1)
                          : AppColors.border.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      weightChange < 0
                          ? Icons.arrow_downward
                          : weightChange > 0
                              ? Icons.arrow_upward
                              : Icons.remove,
                      size: 16,
                      color: weightChange < 0
                          ? AppColors.success
                          : weightChange > 0
                              ? AppColors.error
                              : AppColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${weightChange.abs().toStringAsFixed(1)}kg',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: weightChange < 0
                            ? AppColors.success
                            : weightChange > 0
                                ? AppColors.error
                                : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // 차트
          SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: (maxWeight - minWeight) / 4,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: AppColors.border,
                      strokeWidth: 1,
                    );
                  },
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      getTitlesWidget: (value, meta) {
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
                        final index = value.toInt();
                        if (index < 0 || index >= displayRecords.length) return const SizedBox.shrink();
                        final date = displayRecords[index].date;
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            '${date.month}/${date.day}',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 10,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                minX: 0,
                maxX: (displayRecords.length - 1).toDouble(),
                minY: minWeight,
                maxY: maxWeight,
                lineBarsData: [
                  LineChartBarData(
                    spots: displayRecords.asMap().entries.map((entry) {
                      return FlSpot(entry.key.toDouble(), entry.value.weight ?? 0);
                    }).toList(),
                    isCurved: true,
                    color: AppColors.primary,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        return FlDotCirclePainter(
                          radius: 4,
                          color: AppColors.primary,
                          strokeWidth: 2,
                          strokeColor: Colors.white,
                        );
                      },
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      color: AppColors.primary.withValues(alpha: 0.1),
                    ),
                  ),
                ],
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipItems: (List<LineBarSpot> touchedBarSpots) {
                      return touchedBarSpots.map((barSpot) {
                        final index = barSpot.x.toInt();
                        if (index < 0 || index >= displayRecords.length) return null;
                        final date = displayRecords[index].date;
                        return LineTooltipItem(
                          '${DateFormat('M/d').format(date)}\n${barSpot.y.toStringAsFixed(1)}kg',
                          const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        );
                      }).toList();
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BodyCompositionChart extends StatelessWidget {
  final List<BodyRecordData> records;

  const _BodyCompositionChart({required this.records});

  @override
  Widget build(BuildContext context) {
    // 최근 10개 데이터만 표시
    final displayRecords = records.length > 10 ? records.sublist(records.length - 10) : records;

    final hasMuscle = displayRecords.any((r) => r.muscleMass != null);
    final hasFat = displayRecords.any((r) => r.bodyFatPercentage != null);

    if (!hasMuscle && !hasFat) {
      return _EmptyChart(message: '체성분 기록이 없습니다');
    }

    // 최신 데이터
    final latestWithMuscle = displayRecords.lastWhere(
      (r) => r.muscleMass != null,
      orElse: () => displayRecords.last,
    );
    final latestWithFat = displayRecords.lastWhere(
      (r) => r.bodyFatPercentage != null,
      orElse: () => displayRecords.last,
    );

    // 첫 데이터
    final firstWithMuscle = displayRecords.firstWhere(
      (r) => r.muscleMass != null,
      orElse: () => displayRecords.first,
    );
    final firstWithFat = displayRecords.firstWhere(
      (r) => r.bodyFatPercentage != null,
      orElse: () => displayRecords.first,
    );

    final muscleChange = (latestWithMuscle.muscleMass ?? 0) - (firstWithMuscle.muscleMass ?? 0);
    final fatChange = (latestWithFat.bodyFatPercentage ?? 0) - (firstWithFat.bodyFatPercentage ?? 0);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 현재 수치 및 변화량
          Row(
            children: [
              if (hasMuscle)
                Expanded(
                  child: _CompositionStat(
                    label: '골격근량',
                    value: '${latestWithMuscle.muscleMass?.toStringAsFixed(1) ?? '-'}kg',
                    change: muscleChange,
                    changeUnit: 'kg',
                    isPositiveGood: true,
                    color: AppColors.success,
                  ),
                ),
              if (hasMuscle && hasFat) const SizedBox(width: 16),
              if (hasFat)
                Expanded(
                  child: _CompositionStat(
                    label: '체지방률',
                    value: '${latestWithFat.bodyFatPercentage?.toStringAsFixed(1) ?? '-'}%',
                    change: fatChange,
                    changeUnit: '%',
                    isPositiveGood: false,
                    color: AppColors.warning,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
          // 차트
          SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: AppColors.border,
                      strokeWidth: 1,
                    );
                  },
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      getTitlesWidget: (value, meta) {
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
                        final index = value.toInt();
                        if (index < 0 || index >= displayRecords.length) return const SizedBox.shrink();
                        final date = displayRecords[index].date;
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            '${date.month}/${date.day}',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 10,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                minX: 0,
                maxX: (displayRecords.length - 1).toDouble(),
                lineBarsData: [
                  if (hasMuscle)
                    LineChartBarData(
                      spots: displayRecords.asMap().entries
                          .where((e) => e.value.muscleMass != null)
                          .map((entry) {
                        return FlSpot(entry.key.toDouble(), entry.value.muscleMass!);
                      }).toList(),
                      isCurved: true,
                      color: AppColors.success,
                      barWidth: 2,
                      isStrokeCapRound: true,
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (spot, percent, barData, index) {
                          return FlDotCirclePainter(
                            radius: 3,
                            color: AppColors.success,
                            strokeWidth: 1,
                            strokeColor: Colors.white,
                          );
                        },
                      ),
                    ),
                  if (hasFat)
                    LineChartBarData(
                      spots: displayRecords.asMap().entries
                          .where((e) => e.value.bodyFatPercentage != null)
                          .map((entry) {
                        return FlSpot(entry.key.toDouble(), entry.value.bodyFatPercentage!);
                      }).toList(),
                      isCurved: true,
                      color: AppColors.warning,
                      barWidth: 2,
                      isStrokeCapRound: true,
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (spot, percent, barData, index) {
                          return FlDotCirclePainter(
                            radius: 3,
                            color: AppColors.warning,
                            strokeWidth: 1,
                            strokeColor: Colors.white,
                          );
                        },
                      ),
                    ),
                ],
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipItems: (List<LineBarSpot> touchedBarSpots) {
                      return touchedBarSpots.map((barSpot) {
                        final index = barSpot.x.toInt();
                        if (index < 0 || index >= displayRecords.length) return null;
                        final isMuscleLine = barSpot.barIndex == 0 && hasMuscle;
                        return LineTooltipItem(
                          '${barSpot.y.toStringAsFixed(1)}${isMuscleLine ? 'kg' : '%'}',
                          TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        );
                      }).toList();
                    },
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          // 범례
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (hasMuscle) _ChartLegend(color: AppColors.success, label: '골격근량'),
              if (hasMuscle && hasFat) const SizedBox(width: 24),
              if (hasFat) _ChartLegend(color: AppColors.warning, label: '체지방률'),
            ],
          ),
        ],
      ),
    );
  }
}

class _CompositionStat extends StatelessWidget {
  final String label;
  final String value;
  final double change;
  final String changeUnit;
  final bool isPositiveGood;
  final Color color;

  const _CompositionStat({
    required this.label,
    required this.value,
    required this.change,
    required this.changeUnit,
    required this.isPositiveGood,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isGood = isPositiveGood ? change > 0 : change < 0;
    final changeColor = change == 0
        ? AppColors.textSecondary
        : isGood
            ? AppColors.success
            : AppColors.error;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(
                change > 0
                    ? Icons.arrow_upward
                    : change < 0
                        ? Icons.arrow_downward
                        : Icons.remove,
                size: 12,
                color: changeColor,
              ),
              Text(
                '${change.abs().toStringAsFixed(1)}$changeUnit',
                style: TextStyle(
                  fontSize: 11,
                  color: changeColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChartLegend extends StatelessWidget {
  final Color color;
  final String label;

  const _ChartLegend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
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

class _VerificationRateCard extends StatelessWidget {
  final int weeklyMealCount;
  final int weeklyExerciseCount;
  final int monthlyMealCount;
  final int monthlyExerciseCount;

  const _VerificationRateCard({
    required this.weeklyMealCount,
    required this.weeklyExerciseCount,
    required this.monthlyMealCount,
    required this.monthlyExerciseCount,
  });

  @override
  Widget build(BuildContext context) {
    // 주간 목표: 식단 21끼 (3끼 x 7일), 운동 7회
    const weeklyMealGoal = 21;
    const weeklyExerciseGoal = 7;
    final weeklyMealRate = (weeklyMealCount / weeklyMealGoal).clamp(0.0, 1.0);
    final weeklyExerciseRate = (weeklyExerciseCount / weeklyExerciseGoal).clamp(0.0, 1.0);
    final weeklyTotalRate = ((weeklyMealCount + weeklyExerciseCount) / (weeklyMealGoal + weeklyExerciseGoal)).clamp(0.0, 1.0);

    // 월간 목표: 식단 90끼 (3끼 x 30일), 운동 30회
    const monthlyMealGoal = 90;
    const monthlyExerciseGoal = 30;
    final monthlyMealRate = (monthlyMealCount / monthlyMealGoal).clamp(0.0, 1.0);
    final monthlyExerciseRate = (monthlyExerciseCount / monthlyExerciseGoal).clamp(0.0, 1.0);
    final monthlyTotalRate = ((monthlyMealCount + monthlyExerciseCount) / (monthlyMealGoal + monthlyExerciseGoal)).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          // 주간 인증률
          Row(
            children: [
              const SizedBox(
                width: 50,
                child: Text(
                  '주간',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Expanded(
                child: _RateBar(
                  rate: weeklyTotalRate,
                  label: '${(weeklyTotalRate * 100).toInt()}%',
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const SizedBox(width: 50),
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: _MiniStat(
                        icon: Icons.restaurant,
                        label: '식단',
                        count: weeklyMealCount,
                        goal: weeklyMealGoal,
                        rate: weeklyMealRate,
                        color: AppColors.success,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _MiniStat(
                        icon: Icons.fitness_center,
                        label: '운동',
                        count: weeklyExerciseCount,
                        goal: weeklyExerciseGoal,
                        rate: weeklyExerciseRate,
                        color: AppColors.error,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 20),
          // 월간 인증률
          Row(
            children: [
              const SizedBox(
                width: 50,
                child: Text(
                  '월간',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Expanded(
                child: _RateBar(
                  rate: monthlyTotalRate,
                  label: '${(monthlyTotalRate * 100).toInt()}%',
                  color: AppColors.info,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const SizedBox(width: 50),
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: _MiniStat(
                        icon: Icons.restaurant,
                        label: '식단',
                        count: monthlyMealCount,
                        goal: monthlyMealGoal,
                        rate: monthlyMealRate,
                        color: AppColors.success,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _MiniStat(
                        icon: Icons.fitness_center,
                        label: '운동',
                        count: monthlyExerciseCount,
                        goal: monthlyExerciseGoal,
                        rate: monthlyExerciseRate,
                        color: AppColors.error,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RateBar extends StatelessWidget {
  final double rate;
  final String label;
  final Color color;

  const _RateBar({
    required this.rate,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: rate,
              minHeight: 10,
              backgroundColor: AppColors.border,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 40,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final int count;
  final int goal;
  final double rate;
  final Color color;

  const _MiniStat({
    required this.icon,
    required this.label,
    required this.count,
    required this.goal,
    required this.rate,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 10,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                '$count / $goal',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WeeklyVerificationCalendar extends StatelessWidget {
  final List verifications;

  const _WeeklyVerificationCalendar({required this.verifications});

  @override
  Widget build(BuildContext context) {
    // 최근 7일 계산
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
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: recentDays.map((day) {
              final dayVerifications = verifications.where((v) {
                return v.createdAt.year == day.year &&
                    v.createdAt.month == day.month &&
                    v.createdAt.day == day.day;
              }).toList();

              final mealCount = dayVerifications.where((v) => v.type.value == 'meal').length;
              final exerciseCount = dayVerifications.where((v) => v.type.value == 'exercise').length;
              final isToday = day.year == DateTime.now().year &&
                  day.month == DateTime.now().month &&
                  day.day == DateTime.now().day;

              return _DayColumn(
                day: day,
                mealCount: mealCount,
                exerciseCount: exerciseCount,
                isToday: isToday,
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          // 범례
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _LegendItem(color: AppColors.success, label: '식단'),
              const SizedBox(width: 20),
              _LegendItem(color: AppColors.error, label: '운동'),
            ],
          ),
        ],
      ),
    );
  }
}

class _DayColumn extends StatelessWidget {
  final DateTime day;
  final int mealCount;
  final int exerciseCount;
  final bool isToday;

  const _DayColumn({
    required this.day,
    required this.mealCount,
    required this.exerciseCount,
    required this.isToday,
  });

  String get _weekdayLabel {
    const labels = ['월', '화', '수', '목', '금', '토', '일'];
    return labels[day.weekday - 1];
  }

  @override
  Widget build(BuildContext context) {
    final hasMeal = mealCount > 0;
    final hasExercise = exerciseCount > 0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      decoration: BoxDecoration(
        color: isToday ? AppColors.primary.withValues(alpha: 0.1) : null,
        borderRadius: BorderRadius.circular(8),
        border: isToday ? Border.all(color: AppColors.primary, width: 1.5) : null,
      ),
      child: Column(
        children: [
          Text(
            _weekdayLabel,
            style: TextStyle(
              fontSize: 11,
              color: isToday ? AppColors.primary : AppColors.textSecondary,
              fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${day.day}',
            style: TextStyle(
              fontSize: 13,
              color: isToday ? AppColors.primary : AppColors.textPrimary,
              fontWeight: isToday ? FontWeight.bold : FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          // 식단 인증 표시
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: hasMeal ? AppColors.success : AppColors.border.withValues(alpha: 0.3),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: hasMeal
                  ? Text(
                      '$mealCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  : const Icon(Icons.remove, size: 12, color: AppColors.textTertiary),
            ),
          ),
          const SizedBox(height: 4),
          // 운동 인증 표시
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: hasExercise ? AppColors.error : AppColors.border.withValues(alpha: 0.3),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: hasExercise
                  ? Text(
                      '$exerciseCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  : const Icon(Icons.remove, size: 12, color: AppColors.textTertiary),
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

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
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

class _LoadingChart extends StatelessWidget {
  const _LoadingChart();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: const Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}

class _EmptyChart extends StatelessWidget {
  final String message;

  const _EmptyChart({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.show_chart,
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
