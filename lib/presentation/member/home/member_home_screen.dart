import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/schedule.dart';
import '../../../providers/auth/auth_provider.dart';
import '../../../providers/member/member_pt_provider.dart';
import '../../../providers/schedule/schedule_provider.dart';
import '../../../providers/verification/verification_provider.dart';
import '../../../providers/notification/notification_provider.dart';
import '../../router/app_routes.dart';
import '../schedule/member_schedule_screen.dart';

class MemberHomeScreen extends ConsumerWidget {
  const MemberHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final memberName = user?.name ?? '회원';
    final hasTrainer = user?.trainerId != null && user!.trainerId!.isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('PTmate'),
        automaticallyImplyLeading: false,
        actions: [
          // 알림 아이콘 (읽지 않은 개수 표시)
          Consumer(
            builder: (context, ref, _) {
              final unreadCountAsync = ref.watch(unreadNotificationCountProvider);
              return Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_outlined),
                    onPressed: () => context.push(AppRoutes.notifications),
                  ),
                  unreadCountAsync.when(
                    data: (count) => count > 0
                        ? Positioned(
                            right: 8,
                            top: 8,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: AppColors.error,
                                shape: BoxShape.circle,
                              ),
                              constraints: const BoxConstraints(
                                minWidth: 16,
                                minHeight: 16,
                              ),
                              child: Text(
                                count > 99 ? '99+' : count.toString(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                    loading: () => const SizedBox.shrink(),
                    error: (_, _) => const SizedBox.shrink(),
                  ),
                ],
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.bar_chart_outlined),
            onPressed: () => context.push(AppRoutes.memberStatistics),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              context.push(AppRoutes.settings);
            },
          ),
        ],
      ),
      body: hasTrainer
          ? _ConnectedHomeContent(
              memberName: memberName,
              memberId: user.id,
              trainerId: user.trainerId!,
            )
          : _NotConnectedHomeContent(memberName: memberName),
    );
  }
}

// ==================== 트레이너 미연결 상태 ====================
class _NotConnectedHomeContent extends StatelessWidget {
  final String memberName;

  const _NotConnectedHomeContent({required this.memberName});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 인사말
          Text(
            '$memberName님, 환영합니다!',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'PT를 시작하려면 트레이너와 연결하세요',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 32),

          // 트레이너 연결 카드 (메인)
          _ConnectTrainerCard(),
          const SizedBox(height: 32),

          // 연결 방법 안내
          const Text(
            '연결 방법',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          _HowToConnectSteps(),
          const SizedBox(height: 32),

          // 앱 기능 미리보기
          const Text(
            '연결하면 이런 기능을 사용할 수 있어요',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          _FeaturePreviewGrid(),
          const SizedBox(height: 32),

          // 하단 안내
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: const Row(
              children: [
                Icon(Icons.help_outline, color: AppColors.textSecondary),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '초대 코드가 없으신가요?\n트레이너에게 문의하여 코드를 받으세요.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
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

class _ConnectTrainerCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary,
            AppColors.primary.withValues(alpha: 0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.link,
              size: 40,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            '트레이너와 연결하기',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            '트레이너에게 받은 초대 코드를 입력하면\nPT 관리 서비스를 시작할 수 있습니다',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white70,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                context.push(AppRoutes.memberEnterInviteCode);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: const Text(
                '초대 코드 입력하기',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HowToConnectSteps extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          _StepItem(
            number: '1',
            title: '트레이너에게 초대 코드 요청',
            description: '담당 트레이너에게 6자리 초대 코드를 받으세요',
          ),
          const Divider(height: 24),
          _StepItem(
            number: '2',
            title: '초대 코드 입력',
            description: '위의 버튼을 눌러 코드를 입력하세요',
          ),
          const Divider(height: 24),
          _StepItem(
            number: '3',
            title: 'PT 서비스 시작',
            description: '연결 완료! 모든 기능을 사용할 수 있습니다',
          ),
        ],
      ),
    );
  }
}

class _StepItem extends StatelessWidget {
  final String number;
  final String title;
  final String description;

  const _StepItem({
    required this.number,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              number,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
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
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FeaturePreviewGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.3,
      children: const [
        _FeaturePreviewCard(
          icon: Icons.calendar_month,
          title: 'PT 일정 관리',
          description: '수업 일정 확인 및 변경',
        ),
        _FeaturePreviewCard(
          icon: Icons.restaurant,
          title: '식단 인증',
          description: '매일 식단 공유',
        ),
        _FeaturePreviewCard(
          icon: Icons.fitness_center,
          title: '운동 인증',
          description: '운동 기록 공유',
        ),
        _FeaturePreviewCard(
          icon: Icons.chat_bubble_outline,
          title: '트레이너 피드백',
          description: '실시간 코멘트',
        ),
      ],
    );
  }
}

class _FeaturePreviewCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _FeaturePreviewCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: AppColors.primary, size: 28),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            description,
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

// ==================== 트레이너 연결된 상태 ====================
class _ConnectedHomeContent extends ConsumerWidget {
  final String memberName;
  final String memberId;
  final String trainerId;

  const _ConnectedHomeContent({
    required this.memberName,
    required this.memberId,
    required this.trainerId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ptInfo = ref.watch(memberPTProvider(MemberPTParams(
      memberId: memberId,
      trainerId: trainerId,
    )));

    // 로딩 중
    if (ptInfo.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    // 에러 발생
    if (ptInfo.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: AppColors.error),
            const SizedBox(height: 16),
            Text('정보를 불러올 수 없습니다: ${ptInfo.error}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => ref.invalidate(memberPTStreamProvider(MemberPTParams(
                memberId: memberId,
                trainerId: trainerId,
              ))),
              child: const Text('다시 시도'),
            ),
          ],
        ),
      );
    }

    final trainerName = ptInfo.trainerName;
    final currentSession = ptInfo.currentSession;
    final totalSessions = ptInfo.totalSessions;
    final remainingSessions = ptInfo.remainingSessions;
    final isRegistered = ptInfo.isRegistered;

    // 일정 변경 알림 (실제로는 Firestore에서 가져옴)
    final scheduleNotifications = <_ScheduleNotification>[];

    // 다음 수업 정보 가져오기
    final schedulesAsync = ref.watch(memberSchedulesProvider(memberId));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 인사말
          Text(
            '$memberName님, 안녕하세요!',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$trainerName 트레이너와 함께하는 PT',
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 24),

          // 아직 트레이너에게 등록되지 않은 경우
          if (!isRegistered) ...[
            _WaitingForRegistrationCard(),
            const SizedBox(height: 24),
          ] else ...[
            // 다음 수업
            const Text(
              '다음 수업',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            _NextSessionCard(
              schedulesAsync: schedulesAsync,
              localSchedules: ref.watch(memberScheduleProvider),
              currentSession: currentSession,
            ),
            const SizedBox(height: 24),

            // PT 진행 현황
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary,
                    AppColors.primary.withValues(alpha: 0.8),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.fitness_center, color: Colors.white),
                      SizedBox(width: 8),
                      Text(
                        'PT 진행 현황',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Text(
                        '$currentSession',
                        style: const TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        ' / $totalSessions회',
                        style: const TextStyle(
                          fontSize: 24,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: totalSessions > 0
                          ? currentSession / totalSessions
                          : 0,
                      backgroundColor: Colors.white24,
                      valueColor:
                          const AlwaysStoppedAnimation<Color>(Colors.white),
                      minHeight: 8,
                    ),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: () {
                      context.push(AppRoutes.memberStatus);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white),
                    ),
                    child: const Text('상세 보기'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 재등록 설문 배너 (잔여 3회 이하일 때)
            if (remainingSessions <= 3 && remainingSessions > 0) ...[
              _ReregistrationBanner(remainingSessions: remainingSessions),
              const SizedBox(height: 24),
            ],
          ],

          // 일정 변경 알림 (있을 경우에만)
          if (scheduleNotifications.isNotEmpty) ...[
            _ScheduleNotificationSection(notifications: scheduleNotifications),
            const SizedBox(height: 24),
          ],

          // 오늘 할 일
          _TodayChecklist(memberId: memberId),
          const SizedBox(height: 24),

          // 빠른 메뉴
          const Text(
            '빠른 메뉴',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _QuickMenuCard(
                  icon: Icons.restaurant,
                  label: '식단 기록',
                  onTap: () {
                    context.push(AppRoutes.memberMealCamera);
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _QuickMenuCard(
                  icon: Icons.videocam,
                  label: '운동 인증',
                  onTap: () {
                    context.push(AppRoutes.memberExerciseCamera);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _QuickMenuCard(
                  icon: Icons.monitor_weight_outlined,
                  label: '인바디 기록',
                  onTap: () {
                    context.push(AppRoutes.memberBodyRecords);
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _QuickMenuCard(
                  icon: Icons.history,
                  label: '인증 기록',
                  onTap: () {
                    context.push(AppRoutes.memberVerificationHistory);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _QuickMenuCard(
                  icon: Icons.person_outline,
                  label: '내 정보',
                  onTap: () {
                    context.push(AppRoutes.memberMyInfo);
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _QuickMenuCard(
                  icon: Icons.chat_bubble_outline,
                  label: '트레이너 피드백',
                  onTap: () {
                    context.push(AppRoutes.memberFeedbackHistory);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _QuickMenuCard(
                  icon: Icons.list_alt,
                  label: '커리큘럼',
                  onTap: () {
                    context.push(AppRoutes.memberCurriculum);
                  },
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(child: SizedBox()), // Placeholder for future menu
            ],
          ),
        ],
      ),
    );
  }
}

// 트레이너 등록 대기 카드
class _WaitingForRegistrationCard extends StatelessWidget {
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
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.hourglass_empty,
              size: 32,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            '트레이너 등록 대기 중',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            '트레이너가 회원 정보를 등록하면\nPT 일정과 진행 현황을 확인할 수 있습니다.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

// 다음 수업 카드 (Firebase PT + 로컬 PT 일정 결합)
class _NextSessionCard extends StatelessWidget {
  final AsyncValue<List<Schedule>> schedulesAsync;
  final List<MemberScheduleItem> localSchedules;
  final int currentSession;

  const _NextSessionCard({
    required this.schedulesAsync,
    required this.localSchedules,
    required this.currentSession,
  });

  String _getWeekdayName(int weekday) {
    const weekdays = ['', '월', '화', '수', '목', '금', '토', '일'];
    return weekdays[weekday];
  }

  @override
  Widget build(BuildContext context) {
    return schedulesAsync.when(
      data: (firebaseSchedules) {
        final now = DateTime.now();

        // Firebase PT 일정
        final upcomingFirebase = firebaseSchedules
            .where((s) => s.scheduledAt.isAfter(now) && s.status == ScheduleStatus.scheduled)
            .map((s) => _UpcomingSession(
                  dateTime: s.scheduledAt,
                  title: '${currentSession + 1}회차',
                  isFromFirebase: true,
                ))
            .toList();

        // 로컬 PT 일정만 (개인 일정 제외)
        final upcomingLocal = localSchedules
            .where((s) {
              final scheduleDateTime = DateTime(
                s.date.year,
                s.date.month,
                s.date.day,
                s.startTime.hour,
                s.startTime.minute,
              );
              return s.isPT && scheduleDateTime.isAfter(now);
            })
            .map((s) => _UpcomingSession(
                  dateTime: DateTime(
                    s.date.year,
                    s.date.month,
                    s.date.day,
                    s.startTime.hour,
                    s.startTime.minute,
                  ),
                  title: s.title,
                  isFromFirebase: false,
                ))
            .toList();

        // 모든 PT 일정 병합 후 정렬
        final allUpcoming = [...upcomingFirebase, ...upcomingLocal]
          ..sort((a, b) => a.dateTime.compareTo(b.dateTime));

        if (allUpcoming.isEmpty) {
          return _buildNoSessionCard();
        }

        final next = allUpcoming.first;
        final day = next.dateTime.day.toString();
        final weekday = _getWeekdayName(next.dateTime.weekday);
        final dateStr =
            '${next.dateTime.year}.${next.dateTime.month.toString().padLeft(2, '0')}.${next.dateTime.day.toString().padLeft(2, '0')} ($weekday)';
        final timeStr =
            '${next.dateTime.hour.toString().padLeft(2, '0')}:${next.dateTime.minute.toString().padLeft(2, '0')}';

        return InkWell(
          onTap: () {
            context.push(AppRoutes.memberTodaySession);
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        day,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      Text(
                        weekday,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        next.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$dateStr $timeStr',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  color: AppColors.textTertiary,
                ),
              ],
            ),
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => _buildNoSessionCard(),
    );
  }

  Widget _buildNoSessionCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: const Row(
        children: [
          Icon(Icons.event_available, color: AppColors.textTertiary),
          SizedBox(width: 12),
          Text(
            '예정된 수업이 없습니다',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _UpcomingSession {
  final DateTime dateTime;
  final String title;
  final bool isFromFirebase;

  _UpcomingSession({
    required this.dateTime,
    required this.title,
    required this.isFromFirebase,
  });
}

// ==================== 공통 위젯 ====================

class _QuickMenuCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickMenuCard({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 32,
              color: AppColors.primary,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TodayChecklist extends ConsumerWidget {
  final String memberId;

  const _TodayChecklist({required this.memberId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 오늘 일정 가져오기
    final schedulesAsync = ref.watch(memberSchedulesProvider(memberId));
    // 오늘 인증 기록 가져오기
    final todayVerificationsAsync = ref.watch(todayVerificationsProvider(memberId));

    return schedulesAsync.when(
      loading: () => _buildChecklistUI(
        hasPtToday: false,
        ptTimeStr: null,
        mealChecked: false,
        exerciseChecked: false,
      ),
      error: (_, _) => _buildChecklistUI(
        hasPtToday: false,
        ptTimeStr: null,
        mealChecked: false,
        exerciseChecked: false,
      ),
      data: (schedules) {
        // 오늘 PT 수업이 있는지 확인
        final now = DateTime.now();
        final todayStart = DateTime(now.year, now.month, now.day);
        final todayEnd = todayStart.add(const Duration(days: 1));

        final todayPtSchedule = schedules.where((s) =>
            s.scheduledAt.isAfter(todayStart) &&
            s.scheduledAt.isBefore(todayEnd) &&
            s.status == ScheduleStatus.scheduled).toList();

        final hasPtToday = todayPtSchedule.isNotEmpty;
        String? ptTimeStr;
        if (hasPtToday) {
          final pt = todayPtSchedule.first;
          ptTimeStr = '${pt.scheduledAt.hour.toString().padLeft(2, '0')}:${pt.scheduledAt.minute.toString().padLeft(2, '0')}';
        }

        return todayVerificationsAsync.when(
          loading: () => _buildChecklistUI(
            hasPtToday: hasPtToday,
            ptTimeStr: ptTimeStr,
            mealChecked: false,
            exerciseChecked: false,
          ),
          error: (_, _) => _buildChecklistUI(
            hasPtToday: hasPtToday,
            ptTimeStr: ptTimeStr,
            mealChecked: false,
            exerciseChecked: false,
          ),
          data: (verifications) {
            // 오늘 식단 인증이 있는지 확인
            final mealChecked = verifications.any((v) => v.type == VerificationType.meal);
            // 오늘 운동 인증이 있는지 확인
            final exerciseChecked = verifications.any((v) => v.type == VerificationType.exercise);

            return _buildChecklistUI(
              hasPtToday: hasPtToday,
              ptTimeStr: ptTimeStr,
              mealChecked: mealChecked,
              exerciseChecked: exerciseChecked,
            );
          },
        );
      },
    );
  }

  Widget _buildChecklistUI({
    required bool hasPtToday,
    String? ptTimeStr,
    required bool mealChecked,
    required bool exerciseChecked,
  }) {
    final completedCount = [mealChecked, exerciseChecked].where((e) => e).length;
    const totalCount = 2;

    return Container(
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
              const Text(
                '오늘 할 일',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Text(
                '$completedCount / $totalCount',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: completedCount == totalCount
                      ? AppColors.success
                      : AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (hasPtToday && ptTimeStr != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.fitness_center, size: 20, color: AppColors.primary),
                  const SizedBox(width: 12),
                  Text(
                    'PT 수업 $ptTimeStr',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          _ChecklistItemDisplay(
            icon: Icons.restaurant,
            label: '식단 공유',
            isChecked: mealChecked,
          ),
          const SizedBox(height: 8),
          _ChecklistItemDisplay(
            icon: Icons.directions_run,
            label: '개인 운동',
            isChecked: exerciseChecked,
          ),
        ],
      ),
    );
  }
}

class _ChecklistItemDisplay extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isChecked;

  const _ChecklistItemDisplay({
    required this.icon,
    required this.label,
    required this.isChecked,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isChecked
            ? AppColors.success.withValues(alpha: 0.1)
            : AppColors.background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            isChecked ? Icons.check_circle : Icons.circle_outlined,
            size: 20,
            color: isChecked ? AppColors.success : AppColors.textTertiary,
          ),
          const SizedBox(width: 12),
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: isChecked ? AppColors.success : AppColors.textPrimary,
              decoration: isChecked ? TextDecoration.lineThrough : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReregistrationBanner extends StatelessWidget {
  final int remainingSessions;

  const _ReregistrationBanner({required this.remainingSessions});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.warning.withValues(alpha: 0.2),
            AppColors.warning.withValues(alpha: 0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.notification_important,
                  color: AppColors.warning,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'PT 수업이 얼마 남지 않았어요!',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '잔여 $remainingSessions회',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.warning.withValues(alpha: 0.8),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                context.push(AppRoutes.memberReregistrationSurvey);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.warning,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                '재등록 의사 알려주기',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScheduleNotificationSection extends StatelessWidget {
  final List<_ScheduleNotification> notifications;

  const _ScheduleNotificationSection({required this.notifications});

  @override
  Widget build(BuildContext context) {
    return Container(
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
              const Icon(
                Icons.notifications_active,
                size: 20,
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              const Text(
                '일정 변경 알림',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Text(
                '${notifications.length}건',
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...notifications.map((notification) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _NotificationItem(notification: notification),
              )),
        ],
      ),
    );
  }
}

class _NotificationItem extends StatelessWidget {
  final _ScheduleNotification notification;

  const _NotificationItem({required this.notification});

  @override
  Widget build(BuildContext context) {
    final isApproved = notification.type == 'approved';

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isApproved
            ? AppColors.success.withValues(alpha: 0.1)
            : AppColors.error.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            isApproved ? Icons.check_circle : Icons.cancel,
            size: 20,
            color: isApproved ? AppColors.success : AppColors.error,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  notification.message,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  notification.date,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textTertiary,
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

class _ScheduleNotification {
  final String type;
  final String message;
  final String date;

  _ScheduleNotification({
    required this.type,
    required this.message,
    required this.date,
  });
}

