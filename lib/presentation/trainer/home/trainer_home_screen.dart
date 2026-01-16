import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/models/verification.dart' as verification_model;
import '../../../data/models/enums.dart' as enums;
import '../../../providers/auth/auth_provider.dart';
import '../../../providers/members/members_provider.dart';
import '../../../providers/sessions/sessions_provider.dart';
import '../../../providers/verification/verification_provider.dart';
import '../../../providers/notification/notification_provider.dart';
import '../calendar/trainer_calendar_screen.dart';
import '../../router/app_routes.dart';

class TrainerHomeScreen extends ConsumerStatefulWidget {
  const TrainerHomeScreen({super.key});

  @override
  ConsumerState<TrainerHomeScreen> createState() => _TrainerHomeScreenState();
}

class _TrainerHomeScreenState extends ConsumerState<TrainerHomeScreen> {
  @override
  void initState() {
    super.initState();
    // 회원 목록 로드 후 인증 데이터 로드
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadVerifications();
    });
  }

  void _loadVerifications() {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    final members = ref.read(membersProvider);
    final memberUserIds = members
        .where((m) => m.userId != null && m.userId!.isNotEmpty)
        .map((m) => m.userId!)
        .toList();

    // 트레이너 인증 notifier에 회원 목록 설정
    ref.read(trainerVerificationNotifierProvider(user.id).notifier)
        .setMemberUserIds(memberUserIds);
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final trainerId = user?.id ?? '';
    final trainerName = user?.name ?? '트레이너';

    final expiringMembers = ref.watch(expiringMembersProvider);
    // 캘린더 일정에서 오늘 수업 가져오기 (회원 데이터 연동)
    final todaySessions = ref.watch(todaySessionsFromScheduleProvider);

    // Firebase에서 실제 인증 데이터 가져오기
    final verificationsAsync = ref.watch(trainerVerificationNotifierProvider(trainerId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'PTmate',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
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
            onPressed: () => context.push(AppRoutes.trainerStatistics),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(AppRoutes.settings),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 인사말
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Text(
                '안녕하세요, $trainerName 트레이너님',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),

            // 만료예정 회원 섹션
            if (expiringMembers.isNotEmpty) ...[
              _buildExpiringMembersSection(context, expiringMembers),
              const SizedBox(height: 24),
              const Divider(height: 1, indent: 20, endIndent: 20),
              const SizedBox(height: 24),
            ],

            // 오늘 수업 섹션
            _buildTodaySessionSection(context, ref, todaySessions),
            const SizedBox(height: 24),
            const Divider(height: 1, indent: 20, endIndent: 20),
            const SizedBox(height: 24),

            // 오늘 식단 인증 섹션 (Firebase 데이터)
            _buildFirebaseVerificationSection(
              context,
              title: '오늘 식단 인증',
              verificationsAsync: verificationsAsync,
              filterType: enums.VerificationType.meal,
              icon: Icons.restaurant,
              onViewAll: () {},
            ),
            const SizedBox(height: 24),
            const Divider(height: 1, indent: 20, endIndent: 20),
            const SizedBox(height: 24),

            // 오늘 운동 인증 섹션 (Firebase 데이터)
            _buildFirebaseVerificationSection(
              context,
              title: '오늘 운동 인증',
              verificationsAsync: verificationsAsync,
              filterType: enums.VerificationType.exercise,
              icon: Icons.fitness_center,
              onViewAll: () {},
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildFirebaseVerificationSection(
    BuildContext context, {
    required String title,
    required AsyncValue<List<verification_model.Verification>> verificationsAsync,
    required enums.VerificationType filterType,
    required IconData icon,
    required VoidCallback onViewAll,
  }) {
    return verificationsAsync.when(
      loading: () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Center(child: CircularProgressIndicator()),
        ],
      ),
      error: (error, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _buildEmptyState('데이터를 불러올 수 없습니다'),
          ),
        ],
      ),
      data: (allVerifications) {
        // 오늘 날짜의 해당 타입 인증만 필터링
        final today = DateTime.now();
        final verifications = allVerifications.where((v) {
          final isToday = v.createdAt.year == today.year &&
              v.createdAt.month == today.month &&
              v.createdAt.day == today.day;
          return isToday && v.type == filterType;
        }).toList();

        // 회원 이름 매핑을 위해 회원 목록 가져오기
        final members = ref.watch(membersProvider);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Row(
                    children: [
                      Text(
                        '${verifications.length}건',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 4),
                      GestureDetector(
                        onTap: onViewAll,
                        child: const Icon(
                          Icons.chevron_right,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (verifications.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _buildEmptyState('오늘 인증이 없습니다'),
              )
            else
              SizedBox(
                height: 120,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: verifications.length,
                  itemBuilder: (context, index) {
                    final v = verifications[index];
                    // memberId로 회원 이름 찾기
                    final member = members.where((m) => m.userId == v.memberId).firstOrNull;
                    final memberName = member?.name ?? '회원';

                    return _FirebaseVerificationCard(
                      verification: v,
                      memberName: memberName,
                      icon: icon,
                      onTap: () => _showFirebaseVerificationDetail(context, v, memberName, icon),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }

  void _showFirebaseVerificationDetail(
    BuildContext context,
    verification_model.Verification verification,
    String memberName,
    IconData icon,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _FirebaseVerificationDetailSheet(
        verification: verification,
        memberName: memberName,
        icon: icon,
      ),
    );
  }

  Widget _buildExpiringMembersSection(BuildContext context, List<Member> members) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 20),
              const SizedBox(width: 8),
              const Text(
                '만료예정 회원',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.orange,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${members.length}명',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 130,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: members.length,
            itemBuilder: (context, index) {
              final member = members[index];
              return _ExpiringMemberCard(
                member: member,
                onTap: () => context.push(AppRoutes.trainerMemberDetailPath(member.id)),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTodaySessionSection(BuildContext context, WidgetRef ref, List<TodaySession> sessions) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '오늘 수업',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${sessions.length}건',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (sessions.isEmpty)
            _buildEmptyState('오늘 예정된 수업이 없습니다')
          else
            ...sessions.map((session) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _TodaySessionCard(
                session: session,
                onTap: () {
                  if (session.isCompleted) {
                    // 완료된 수업은 회원 상세로 이동
                    context.push(AppRoutes.trainerMemberDetailPath(session.memberId));
                  } else {
                    // 미완료 수업은 출석 완료 다이얼로그 표시
                    _showQuickCompleteDialog(context, ref, session);
                  }
                },
                onLongPress: () => context.push(AppRoutes.trainerMemberDetailPath(session.memberId)),
              ),
            )),
        ],
      ),
    );
  }

  void _showQuickCompleteDialog(BuildContext context, WidgetRef ref, TodaySession session) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _QuickCompleteSheet(
        session: session,
        onComplete: () {
          // 캘린더 일정 완료 처리 (scheduleProvider 사용)
          ref.read(scheduleProvider.notifier).toggleComplete(session.id);
          // 회원 회차 증가
          final member = ref.read(memberByIdProvider(session.memberId));
          if (member != null) {
            ref.read(membersProvider.notifier).updateMember(
              member.id,
              member.copyWith(
                currentSession: member.currentSession + 1,
                lastSessionDate: DateTime.now(),
              ),
            );
          }
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${session.memberName}님 ${session.currentSession + 1}회차 수업이 완료되었습니다'),
              backgroundColor: AppColors.success,
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Center(
        child: Text(
          message,
          style: const TextStyle(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _ExpiringMemberCard extends StatelessWidget {
  final Member member;
  final VoidCallback onTap;

  const _ExpiringMemberCard({
    required this.member,
    required this.onTap,
  });

  String _getExpirationText() {
    if (member.remainingSessions <= 5) {
      return '잔여 ${member.remainingSessions}회';
    }
    if (member.expirationDate != null) {
      final daysLeft = member.expirationDate!.difference(DateTime.now()).inDays;
      if (daysLeft <= 0) return '만료됨';
      return 'D-$daysLeft';
    }
    return '잔여 ${member.remainingSessions}회';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 100,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.orange.withValues(alpha: 0.5)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: Colors.orange.withValues(alpha: 0.1),
              child: Text(
                member.name.isNotEmpty ? member.name[0] : '?',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.orange,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              member.name,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              '${member.currentSession}/${member.totalSessions}회차',
              style: const TextStyle(
                fontSize: 10,
                color: AppColors.textSecondary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                _getExpirationText(),
                style: const TextStyle(
                  fontSize: 10,
                  color: Colors.orange,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TodaySessionCard extends StatelessWidget {
  final TodaySession session;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const _TodaySessionCard({
    required this.session,
    required this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            // 시간
            SizedBox(
              width: 50,
              child: Text(
                session.time,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            // 회원 정보
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    session.memberName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${session.goal.label} · ${session.currentSession}/${session.totalSessions}회차',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            // 수업 상태 표시 (완료/수업 전)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: session.isCompleted
                    ? AppColors.success
                    : AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!session.isCompleted) ...[
                    Icon(
                      Icons.touch_app,
                      size: 14,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 4),
                  ],
                  Text(
                    session.isCompleted ? '완료' : '탭하여 완료',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: session.isCompleted
                          ? Colors.white
                          : AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 홈 화면에서 바로 수업 완료 처리하는 바텀시트 (3단계 UX)
class _QuickCompleteSheet extends StatefulWidget {
  final TodaySession session;
  final VoidCallback onComplete;

  const _QuickCompleteSheet({
    required this.session,
    required this.onComplete,
  });

  @override
  State<_QuickCompleteSheet> createState() => _QuickCompleteSheetState();
}

class _QuickCompleteSheetState extends State<_QuickCompleteSheet> {
  final List<Offset> _signaturePoints = [];

  void _clearSignature() {
    setState(() {
      _signaturePoints.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final nextSession = widget.session.currentSession + 1;

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 핸들바
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // 타이틀
              Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                    child: Text(
                      widget.session.memberName.isNotEmpty
                          ? widget.session.memberName[0]
                          : '?',
                      style: const TextStyle(
                        fontSize: 18,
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
                          widget.session.memberName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$nextSession회차 수업 완료',
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // 서명 영역
              const Text(
                '회원 서명',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                height: 150,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Stack(
                  children: [
                    // 서명 입력 영역
                    GestureDetector(
                      onPanStart: (details) {
                        setState(() {
                          _signaturePoints.add(details.localPosition);
                        });
                      },
                      onPanUpdate: (details) {
                        setState(() {
                          _signaturePoints.add(details.localPosition);
                        });
                      },
                      onPanEnd: (details) {
                        setState(() {
                          _signaturePoints.add(Offset.infinite); // 선 끊기
                        });
                      },
                      child: CustomPaint(
                        size: const Size(double.infinity, 150),
                        painter: _SignaturePainter(_signaturePoints),
                      ),
                    ),
                    // 안내 텍스트
                    if (_signaturePoints.isEmpty)
                      const Center(
                        child: Text(
                          '여기에 서명해주세요',
                          style: TextStyle(
                            color: AppColors.textTertiary,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    // 지우기 버튼
                    if (_signaturePoints.isNotEmpty)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: GestureDetector(
                          onTap: _clearSignature,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: const Icon(
                              Icons.refresh,
                              size: 16,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // 완료 버튼
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _signaturePoints.isEmpty ? null : widget.onComplete,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text('$nextSession회차 수업 완료'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 서명 그리기 Painter
class _SignaturePainter extends CustomPainter {
  final List<Offset> points;

  _SignaturePainter(this.points);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.0;

    for (int i = 0; i < points.length - 1; i++) {
      if (points[i] != Offset.infinite && points[i + 1] != Offset.infinite) {
        canvas.drawLine(points[i], points[i + 1], paint);
      }
    }
  }

  @override
  bool shouldRepaint(_SignaturePainter oldDelegate) => true;
}

/// Firebase 인증 카드 위젯
class _FirebaseVerificationCard extends StatelessWidget {
  final verification_model.Verification verification;
  final String memberName;
  final IconData icon;
  final VoidCallback onTap;

  const _FirebaseVerificationCard({
    required this.verification,
    required this.memberName,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 90,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            // 이미지 영역
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(11)),
                ),
                child: verification.imageUrl.isNotEmpty
                    ? ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(11)),
                        child: Image.network(
                          verification.imageUrl,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          errorBuilder: (context, error, stackTrace) => Icon(
                            icon,
                            size: 32,
                            color: AppColors.primary.withValues(alpha: 0.5),
                          ),
                        ),
                      )
                    : Icon(
                        icon,
                        size: 32,
                        color: AppColors.primary.withValues(alpha: 0.5),
                      ),
              ),
            ),
            // 정보 영역
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                children: [
                  Text(
                    memberName,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _getTypeLabel(),
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getTypeLabel() {
    if (verification.type == enums.VerificationType.meal) {
      switch (verification.mealType) {
        case enums.MealType.breakfast:
          return '아침';
        case enums.MealType.lunch:
          return '점심';
        case enums.MealType.dinner:
          return '저녁';
        case enums.MealType.snack:
          return '간식';
        default:
          return '식단';
      }
    }
    return '운동';
  }
}

/// Firebase 인증 상세 시트
class _FirebaseVerificationDetailSheet extends StatefulWidget {
  final verification_model.Verification verification;
  final String memberName;
  final IconData icon;

  const _FirebaseVerificationDetailSheet({
    required this.verification,
    required this.memberName,
    required this.icon,
  });

  @override
  State<_FirebaseVerificationDetailSheet> createState() => _FirebaseVerificationDetailSheetState();
}

class _FirebaseVerificationDetailSheetState extends State<_FirebaseVerificationDetailSheet> {
  final TextEditingController _feedbackController = TextEditingController();
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    // 기존 코멘트가 있으면 표시
    if (widget.verification.trainerComment != null) {
      _feedbackController.text = widget.verification.trainerComment!;
    }
  }

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  String _getTypeLabel() {
    if (widget.verification.type == enums.VerificationType.meal) {
      switch (widget.verification.mealType) {
        case enums.MealType.breakfast:
          return '아침';
        case enums.MealType.lunch:
          return '점심';
        case enums.MealType.dinner:
          return '저녁';
        case enums.MealType.snack:
          return '간식';
        default:
          return '식단';
      }
    }
    return '운동';
  }

  String _getTimeString() {
    final time = widget.verification.createdAt;
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  void _sendFeedback() {
    final feedback = _feedbackController.text.trim();
    if (feedback.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('피드백 내용을 입력해주세요')),
      );
      return;
    }

    setState(() => _isSending = true);

    // TODO: Firebase에 피드백 저장
    Future.delayed(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${widget.memberName}님에게 피드백을 보냈습니다'),
          backgroundColor: AppColors.success,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // 핸들바
            Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // 헤더
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                    child: Text(
                      widget.memberName.isNotEmpty ? widget.memberName[0] : '?',
                      style: const TextStyle(
                        fontSize: 18,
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
                          widget.memberName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(widget.icon, size: 16, color: AppColors.textSecondary),
                            const SizedBox(width: 4),
                            Text(
                              '${_getTypeLabel()} · ${_getTimeString()}',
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
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const Divider(height: 24),
            // 내용
            Expanded(
              child: SingleChildScrollView(
                controller: scrollController,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 이미지 영역
                    Container(
                      width: double.infinity,
                      height: 200,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: widget.verification.imageUrl.isNotEmpty
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Image.network(
                                widget.verification.imageUrl,
                                fit: BoxFit.cover,
                                width: double.infinity,
                                height: double.infinity,
                                errorBuilder: (context, error, stackTrace) => Center(
                                  child: Icon(
                                    widget.icon,
                                    size: 64,
                                    color: AppColors.primary.withValues(alpha: 0.3),
                                  ),
                                ),
                              ),
                            )
                          : Center(
                              child: Icon(
                                widget.icon,
                                size: 64,
                                color: AppColors.primary.withValues(alpha: 0.3),
                              ),
                            ),
                    ),
                    const SizedBox(height: 20),
                    // 피드백 작성 영역
                    const Text(
                      '트레이너 피드백',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _feedbackController,
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText: '회원에게 전달할 피드백을 작성해주세요...',
                        hintStyle: const TextStyle(color: AppColors.textTertiary),
                        filled: true,
                        fillColor: AppColors.surface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.primary, width: 2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // 피드백 보내기 버튼
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _isSending ? null : _sendFeedback,
                        icon: _isSending
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : const Icon(Icons.send),
                        label: Text(_isSending ? '전송 중...' : '피드백 보내기'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
