import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';

class MemberSessionDetailScreen extends ConsumerWidget {
  final int sessionNumber;

  const MemberSessionDetailScreen({
    super.key,
    required this.sessionNumber,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 샘플 데이터 - 완료된 세션과 예정 세션 구분
    final isCompleted = sessionNumber <= 5;
    final sessionData = _getSessionData(sessionNumber, isCompleted);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: Text('$sessionNumber회차 상세'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 세션 정보
            Container(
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
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '$sessionNumber회차',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: isCompleted
                              ? AppColors.success.withValues(alpha: 0.1)
                              : AppColors.warning.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          isCompleted ? '완료' : '예정',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: isCompleted ? AppColors.success : AppColors.warning,
                          ),
                        ),
                      ),
                      const Spacer(),
                      // 커리큘럼 단계
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.textSecondary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          sessionData.phase,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    sessionData.title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 16, color: AppColors.textSecondary),
                      const SizedBox(width: 6),
                      Text(
                        sessionData.date,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Row(
                    children: [
                      Icon(Icons.person, size: 16, color: AppColors.textSecondary),
                      SizedBox(width: 6),
                      Text(
                        '김트레이너',
                        style: TextStyle(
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

            // 트레이너 메모 (완료된 세션만)
            if (isCompleted && sessionData.trainerMemo != null) ...[
              const Text(
                '트레이너 메모',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.notes, size: 20, color: AppColors.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        sessionData.trainerMemo!,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textPrimary,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],

            // 운동 목록
            Row(
              children: [
                const Text(
                  '운동 목록',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${sessionData.exercises.length}개',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            ...sessionData.exercises.asMap().entries.map((entry) {
              final index = entry.key;
              final exercise = entry.value;
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  border: Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: isCompleted
                            ? AppColors.success.withValues(alpha: 0.1)
                            : AppColors.primary.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: isCompleted
                            ? const Icon(Icons.check, size: 14, color: AppColors.success)
                            : Text(
                                '${index + 1}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            exercise.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${exercise.weight}kg · ${exercise.reps}회 · ${exercise.sets}세트',
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          if (exercise.memo != null) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                exercise.memo!,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),

            // 완료된 세션의 경우 서명 정보 표시
            if (isCompleted) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.success.withValues(alpha: 0.2)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.success.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.verified,
                        color: AppColors.success,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '수업 완료 확인됨',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.success,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            '회원 서명으로 확인 완료',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.lock, size: 16, color: AppColors.textTertiary),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  _SessionData _getSessionData(int sessionNumber, bool isCompleted) {
    // 커리큘럼 단계 결정
    String phase;
    if (sessionNumber <= 6) {
      phase = '자세 습득기';
    } else if (sessionNumber <= 18) {
      phase = '근비대기';
    } else {
      phase = '강도 상승기';
    }

    // 세션별 샘플 데이터
    final sessionTitles = ['등 운동', '가슴 운동', '하체 운동', '어깨 운동', '전신 운동'];
    final title = sessionTitles[(sessionNumber - 1) % sessionTitles.length];

    // 날짜 계산 (샘플)
    final baseDate = DateTime(2025, 1, 3);
    final sessionDate = baseDate.add(Duration(days: (sessionNumber - 1) * 3));
    final weekdays = ['월', '화', '수', '목', '금', '토', '일'];
    final date = '${sessionDate.year}.${sessionDate.month.toString().padLeft(2, '0')}.${sessionDate.day.toString().padLeft(2, '0')} (${weekdays[sessionDate.weekday - 1]}) 14:00';

    // 운동 목록 (세션 타입에 따라)
    List<_Exercise> exercises;
    String? trainerMemo;

    switch (title) {
      case '등 운동':
        exercises = [
          _Exercise('랫풀다운', 50, 12, 4, '어깨 내리고'),
          _Exercise('시티드로우', 45, 12, 4, null),
          _Exercise('원암 덤벨로우', 16, 10, 3, '팔꿈치 몸쪽으로'),
          _Exercise('케이블 풀오버', 25, 15, 3, null),
        ];
        trainerMemo = isCompleted ? '오늘 랫풀다운 자세가 많이 좋아졌어요. 다음 시간에는 무게를 조금 올려보겠습니다.' : null;
        break;
      case '가슴 운동':
        exercises = [
          _Exercise('벤치프레스', 50, 10, 4, '가슴 조이는 느낌'),
          _Exercise('인클라인 덤벨프레스', 16, 12, 4, null),
          _Exercise('케이블 크로스오버', 15, 15, 3, '수축 2초'),
          _Exercise('푸시업', 0, 15, 3, null),
        ];
        trainerMemo = isCompleted ? '벤치프레스 무게가 늘었어요! 자세도 안정적입니다.' : null;
        break;
      case '하체 운동':
        exercises = [
          _Exercise('스쿼트', 60, 10, 4, '무릎이 발끝 넘어가지 않게'),
          _Exercise('레그프레스', 100, 12, 3, null),
          _Exercise('레그컬', 30, 15, 3, '천천히 수축'),
          _Exercise('레그익스텐션', 25, 15, 3, null),
          _Exercise('런지', 20, 10, 3, '골반 정렬 유지'),
        ];
        trainerMemo = isCompleted ? '스쿼트 깊이가 좋아졌습니다. 힙힌지 연습 더 해볼게요.' : null;
        break;
      case '어깨 운동':
        exercises = [
          _Exercise('오버헤드프레스', 30, 10, 4, '코어 힘주기'),
          _Exercise('사이드 레터럴 레이즈', 8, 15, 4, null),
          _Exercise('페이스 풀', 15, 15, 3, '후면삼각근'),
          _Exercise('프론트 레이즈', 8, 12, 3, null),
        ];
        trainerMemo = isCompleted ? '어깨 가동범위가 넓어졌어요. 꾸준히 스트레칭하세요.' : null;
        break;
      default:
        exercises = [
          _Exercise('데드리프트', 60, 8, 4, '허리 펴기'),
          _Exercise('풀업', 0, 8, 3, '보조 밴드 사용'),
          _Exercise('딥스', 0, 10, 3, null),
          _Exercise('플랭크', 0, 60, 3, '60초 유지'),
        ];
        trainerMemo = isCompleted ? '전신 운동 컨디션 좋았습니다. 체력이 많이 늘었어요!' : null;
    }

    return _SessionData(
      title: title,
      date: date,
      phase: phase,
      exercises: exercises,
      trainerMemo: trainerMemo,
    );
  }
}

class _SessionData {
  final String title;
  final String date;
  final String phase;
  final List<_Exercise> exercises;
  final String? trainerMemo;

  _SessionData({
    required this.title,
    required this.date,
    required this.phase,
    required this.exercises,
    this.trainerMemo,
  });
}

class _Exercise {
  final String name;
  final double weight;
  final int reps;
  final int sets;
  final String? memo;

  _Exercise(this.name, this.weight, this.reps, this.sets, this.memo);
}
