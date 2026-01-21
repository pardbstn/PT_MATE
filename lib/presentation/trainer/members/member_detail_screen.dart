import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/models/enums.dart';
import '../../../data/services/firestore_service.dart';
import '../../../providers/auth/auth_provider.dart';
import '../../../providers/members/members_provider.dart';
import '../../../providers/sessions/sessions_provider.dart';
import '../../router/app_routes.dart';
import '../../common/widgets/goal_badge.dart';

class MemberDetailScreen extends ConsumerStatefulWidget {
  final String memberId;

  const MemberDetailScreen({super.key, required this.memberId});

  @override
  ConsumerState<MemberDetailScreen> createState() => _MemberDetailScreenState();
}

class _MemberDetailScreenState extends ConsumerState<MemberDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showDeleteConfirmDialog(BuildContext ctx, WidgetRef ref, Member member) {
    showDialog(
      context: ctx,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('회원 삭제'),
        content: Text(
          '${member.name} 회원을 삭제하시겠습니까?\n\n삭제된 회원 정보는 복구할 수 없습니다.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              await ref.read(membersProvider.notifier).deleteMember(member.id);
              if (mounted) {
                context.pop(); // 상세 화면 닫기
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${member.name} 회원이 삭제되었습니다')),
                );
              }
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('삭제'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final member = ref.watch(memberByIdProvider(widget.memberId));

    if (member == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('회원을 찾을 수 없습니다')),
      );
    }

    final remainingSessions = member.totalSessions - member.currentSession;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('회원 상세'),
        actions: [
          // DM 버튼 - 연결 상태에 따라 아이콘/색상 변경
          Stack(
            children: [
              IconButton(
                icon: Icon(
                  Icons.chat_bubble_outline,
                  color: member.isLinked ? null : Colors.grey,
                ),
                onPressed: () async {
                  // 회원이 앱에 연결되었는지 확인
                  if (!member.isLinked) {
                    // 미연결 회원: 초대 화면으로 이동
                    context.push(AppRoutes.trainerMemberInvitePath(widget.memberId));
                    return;
                  }

                  // 해당 회원과의 채팅방을 찾거나 생성
                  final trainer = ref.read(currentUserProvider);
                  if (trainer == null) return;

                  try {
                    final firestoreService = FirestoreService();
                    final chatRoomId = await firestoreService.getOrCreateChatRoom(
                      trainerId: trainer.id,
                      memberId: member.userId!,
                      trainerName: trainer.name,
                      memberName: member.name,
                    );

                    if (context.mounted) {
                      context.push(AppRoutes.trainerChatRoomPath(chatRoomId));
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('채팅방 생성 실패: $e'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  }
                },
                tooltip: member.isLinked ? '메시지 보내기' : '앱 초대하기',
              ),
              // 미연결 표시 뱃지
              if (!member.isLinked)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: Colors.orange,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                  ),
                ),
            ],
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'invite':
                  context.push(AppRoutes.trainerMemberInvitePath(widget.memberId));
                  break;
                case 'delete':
                  _showDeleteConfirmDialog(context, ref, member);
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'invite', child: Text('앱 초대')),
              const PopupMenuItem(
                value: 'delete',
                child: Text('회원 삭제', style: TextStyle(color: AppColors.error)),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // 회원 요약 헤더
          Container(
            padding: const EdgeInsets.all(20),
            color: AppColors.surface,
            child: Row(
              children: [
                // 프로필 이미지
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.person,
                    size: 32,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 16),
                // 회원 정보
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            member.name,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 8),
                          GoalBadge(goal: member.goal),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'PT ${member.totalSessions}회 · 잔여 $remainingSessions회',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // 탭 바
          Container(
            color: AppColors.surface,
            child: TabBar(
              controller: _tabController,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textSecondary,
              indicatorColor: AppColors.primary,
              tabs: const [
                Tab(text: '개요'),
                Tab(text: 'PT기록'),
                Tab(text: '커리큘럼'),
                Tab(text: '인바디'),
              ],
            ),
          ),
          // 탭 콘텐츠
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _OverviewTab(
                  member: member,
                  memberId: widget.memberId,
                ),
                _PtRecordTab(memberId: widget.memberId),
                _CurriculumTab(memberId: widget.memberId),
                _BodyRecordTab(userId: member.userId),
              ],
            ),
          ),
        ],
      ),
      // 수업 완료 버튼
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: ElevatedButton(
            onPressed: () {
              _showSignatureDialog(context, ref, member);
            },
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 52),
            ),
            child: Text('${member.currentSession + 1}회차 수업 완료'),
          ),
        ),
      ),
    );
  }

}

// 개요 탭
class _OverviewTab extends ConsumerStatefulWidget {
  final Member member;
  final String memberId;

  const _OverviewTab({
    required this.member,
    required this.memberId,
  });

  @override
  ConsumerState<_OverviewTab> createState() => _OverviewTabState();
}

class _OverviewTabState extends ConsumerState<_OverviewTab> {
  void _showEditDialog(String field, String currentValue, Function(String) onSave) {
    final controller = TextEditingController(text: currentValue);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('$field 수정'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: field == '나이' || field == '총 PT 횟수' ? TextInputType.number : TextInputType.text,
          decoration: InputDecoration(
            labelText: field,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('취소'),
          ),
          ElevatedButton(
            onPressed: () {
              onSave(controller.text);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('저장되었습니다'),
                  backgroundColor: AppColors.success,
                  duration: Duration(seconds: 1),
                ),
              );
            },
            child: const Text('저장'),
          ),
        ],
      ),
    );
  }

  void _showGenderDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('성별 선택'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('남성'),
              // ignore: deprecated_member_use
              leading: Radio<String>(
                value: '남성',
                // ignore: deprecated_member_use
                groupValue: widget.member.gender,
                // ignore: deprecated_member_use
                onChanged: (v) {
                  _updateMember(widget.member.copyWith(gender: v));
                  Navigator.pop(context);
                },
              ),
              onTap: () {
                _updateMember(widget.member.copyWith(gender: '남성'));
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('여성'),
              // ignore: deprecated_member_use
              leading: Radio<String>(
                value: '여성',
                // ignore: deprecated_member_use
                groupValue: widget.member.gender,
                // ignore: deprecated_member_use
                onChanged: (v) {
                  _updateMember(widget.member.copyWith(gender: v));
                  Navigator.pop(context);
                },
              ),
              onTap: () {
                _updateMember(widget.member.copyWith(gender: '여성'));
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showGoalDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('운동 목표 선택'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: MemberGoal.values.map((goal) => ListTile(
            title: Text(goal.label),
            // ignore: deprecated_member_use
            leading: Radio<MemberGoal>(
              value: goal,
              // ignore: deprecated_member_use
              groupValue: widget.member.goal,
              // ignore: deprecated_member_use
              onChanged: (v) {
                if (v != null) {
                  _updateMember(widget.member.copyWith(goal: v));
                  Navigator.pop(context);
                }
              },
            ),
            onTap: () {
              _updateMember(widget.member.copyWith(goal: goal));
              Navigator.pop(context);
            },
          )).toList(),
        ),
      ),
    );
  }

  void _showExtendSessionsDialog(Member member) {
    final controller = TextEditingController();
    int selectedPackage = 10; // 기본 10회

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
              Icon(Icons.add_circle, color: AppColors.primary),
              SizedBox(width: 8),
              Text('PT 횟수 연장'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 현재 정보
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('현재 총 횟수', style: TextStyle(color: AppColors.textSecondary)),
                    Text('${member.totalSessions}회', style: const TextStyle(fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text('추가할 횟수 선택', style: TextStyle(fontWeight: FontWeight.w500)),
              const SizedBox(height: 8),
              // 빠른 선택 버튼들
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [10, 20, 30, 50].map((count) {
                  final isSelected = selectedPackage == count && controller.text.isEmpty;
                  return GestureDetector(
                    onTap: () {
                      setDialogState(() {
                        selectedPackage = count;
                        controller.clear();
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primary : AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected ? AppColors.primary : AppColors.border,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isSelected) ...[
                            const Icon(Icons.check, size: 16, color: Colors.white),
                            const SizedBox(width: 4),
                          ],
                          Text(
                            '$count회',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                              color: isSelected ? Colors.white : AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              // 직접 입력
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: '직접 입력',
                  hintText: '횟수를 입력하세요',
                  suffixText: '회',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
                onChanged: (value) {
                  setDialogState(() {});
                },
              ),
              const SizedBox(height: 16),
              // 연장 후 총 횟수
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('연장 후 총 횟수', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w500)),
                    Text(
                      '${member.totalSessions + (int.tryParse(controller.text) ?? selectedPackage)}회',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('취소'),
            ),
            ElevatedButton(
              onPressed: () {
                final addSessions = int.tryParse(controller.text) ?? selectedPackage;
                final newTotal = member.totalSessions + addSessions;
                _updateMember(member.copyWith(totalSessions: newTotal));
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('PT $addSessions회가 추가되었습니다. (총 $newTotal회)'),
                    backgroundColor: AppColors.success,
                  ),
                );
              },
              child: const Text('연장하기'),
            ),
          ],
        ),
      ),
    );
  }

  void _updateMember(Member updatedMember) {
    ref.read(membersProvider.notifier).updateMember(widget.member.id, updatedMember);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('저장되었습니다'),
        backgroundColor: AppColors.success,
        duration: Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final member = widget.member;
    final remainingSessions = member.totalSessions - member.currentSession;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 회원권 정보
          _EditableInfoCard(
            title: '회원권 정보',
            children: [
              _EditableInfoRow(
                label: '총 PT 횟수',
                value: '${member.totalSessions}회',
                onTap: () => _showEditDialog('총 PT 횟수', member.totalSessions.toString(), (v) {
                  final sessions = int.tryParse(v);
                  if (sessions != null) {
                    _updateMember(member.copyWith(totalSessions: sessions));
                  }
                }),
              ),
              _EditableInfoRow(
                label: '진행 횟수',
                value: '${member.currentSession}회',
                onTap: null, // 자동 계산되므로 편집 불가
              ),
              _EditableInfoRow(
                label: '잔여 횟수',
                value: '$remainingSessions회',
                valueColor: remainingSessions <= 5 ? AppColors.warning : null,
                onTap: null, // 자동 계산되므로 편집 불가
              ),
              _EditableInfoRow(
                label: '시작일',
                value: '${member.startDate.year}.${member.startDate.month.toString().padLeft(2, '0')}.${member.startDate.day.toString().padLeft(2, '0')}',
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: member.startDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                  );
                  if (date != null) {
                    _updateMember(member.copyWith(startDate: date));
                  }
                },
              ),
              const SizedBox(height: 8),
              // PT 연장 버튼
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _showExtendSessionsDialog(member),
                  icon: const Icon(Icons.add_circle_outline, size: 18),
                  label: const Text('PT 횟수 연장'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // 운동 목표
          _EditableInfoCard(
            title: '운동 목표',
            children: [
              _EditableInfoRow(
                label: '목표',
                value: member.goal.label,
                onTap: _showGoalDialog,
              ),
              _EditableInfoRow(
                label: '성별',
                value: member.gender ?? '미설정',
                onTap: _showGenderDialog,
              ),
              _EditableInfoRow(
                label: '나이',
                value: member.age != null ? '${member.age}세' : '미설정',
                onTap: () => _showEditDialog('나이', member.age?.toString() ?? '', (v) {
                  final age = int.tryParse(v);
                  _updateMember(member.copyWith(age: age));
                }),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // 최근 수업
          _EditableInfoCard(
            title: '최근 수업',
            children: [
              _EditableInfoRow(
                label: '마지막 수업일',
                value: '${member.lastSessionDate.year}.${member.lastSessionDate.month.toString().padLeft(2, '0')}.${member.lastSessionDate.day.toString().padLeft(2, '0')}',
                onTap: null, // 자동 업데이트되므로 편집 불가
              ),
            ],
          ),
          const SizedBox(height: 16),

          // 빠른 메뉴
          const Text(
            '빠른 메뉴',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _QuickMenuButton(
                  icon: Icons.camera_alt,
                  label: '인증 피드',
                  onTap: () {
                    context.push(AppRoutes.trainerMemberVerificationPath(widget.memberId));
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _QuickMenuButton(
                  icon: Icons.note_alt,
                  label: '관리 메모',
                  onTap: () {
                    context.push(AppRoutes.trainerMemberMemoPath(widget.memberId));
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _QuickMenuButton(
                  icon: Icons.history,
                  label: '수업 이력',
                  onTap: () {
                    context.push(AppRoutes.trainerMemberHistoryPath(widget.memberId));
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// PT기록 탭 - StreamBuilder로 실시간 업데이트
class _PtRecordTab extends StatefulWidget {
  final String memberId;

  const _PtRecordTab({required this.memberId});

  @override
  State<_PtRecordTab> createState() => _PtRecordTabState();
}

class _PtRecordTabState extends State<_PtRecordTab> {
  final FirestoreService _firestoreService = FirestoreService();
  late Stream<List<Map<String, dynamic>>> _recordsStream;

  @override
  void initState() {
    super.initState();
    _recordsStream = _firestoreService.sessionRecordsStream(widget.memberId);
    debugPrint('[_PtRecordTab] initState: memberId=${widget.memberId}');
  }

  @override
  void didUpdateWidget(covariant _PtRecordTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.memberId != widget.memberId) {
      setState(() {
        _recordsStream = _firestoreService.sessionRecordsStream(widget.memberId);
      });
      debugPrint('[_PtRecordTab] didUpdateWidget: memberId changed to ${widget.memberId}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: _recordsStream,
      builder: (context, snapshot) {
        // 디버그 로그
        debugPrint('PT 기록 스트림: memberId=${widget.memberId}, hasData=${snapshot.hasData}, dataLength=${snapshot.data?.length ?? 0}');

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          debugPrint('PT 기록 스트림 오류: ${snapshot.error}');
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 48, color: AppColors.error),
                const SizedBox(height: 16),
                Text('기록 로드 실패: ${snapshot.error}'),
              ],
            ),
          );
        }

        final records = snapshot.data ?? [];

        if (records.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.history, size: 64, color: AppColors.textTertiary),
                const SizedBox(height: 16),
                const Text(
                  'PT 기록이 없습니다',
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  '수업 완료 시 기록이 자동으로 추가됩니다',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: records.length,
          itemBuilder: (context, index) {
            final record = records[index];
            final completedAt = DateTime.tryParse(record['completedAt'] ?? '') ?? DateTime.now();
            final dateStr = '${completedAt.year}.${completedAt.month.toString().padLeft(2, '0')}.${completedAt.day.toString().padLeft(2, '0')}';
            final hasSignature = (record['signaturePoints'] as List?)?.isNotEmpty ?? false;
            final sessionNum = record['sessionNumber'] as int? ?? 0;
            final focus = record['focus'] as String? ?? '';

            // 운동 종류 결정
            String exerciseType = focus.isNotEmpty ? focus : _getExerciseType(sessionNum);

            return GestureDetector(
              onTap: hasSignature ? () => _showSignatureDetailDialog(
                context,
                sessionNum,
                exerciseType,
                dateStr,
                _convertSignaturePoints(record['signaturePoints']),
              ) : null,
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    // 회차 배지
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$sessionNum',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                          const Text(
                            '회차',
                            style: TextStyle(
                              fontSize: 10,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    // 수업 내용
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            exerciseType,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            dateStr,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          if ((record['note'] as String?)?.isNotEmpty ?? false) ...[
                            const SizedBox(height: 4),
                            Text(
                              record['note'] as String,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textTertiary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                    // 서명 미리보기 (오른쪽)
                    if (hasSignature)
                      Container(
                        width: 80,
                        height: 50,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
                        ),
                        child: Stack(
                          children: [
                            CustomPaint(
                              size: const Size(80, 50),
                              painter: _MiniSignaturePainter(
                                _convertSignaturePoints(record['signaturePoints']),
                              ),
                            ),
                            Positioned(
                              right: 2,
                              bottom: 2,
                              child: Icon(
                                Icons.verified,
                                size: 14,
                                color: AppColors.success,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      Container(
                        width: 80,
                        height: 50,
                        decoration: BoxDecoration(
                          color: AppColors.border.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Center(
                          child: Text(
                            '서명 없음',
                            style: TextStyle(
                              fontSize: 10,
                              color: AppColors.textTertiary,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  String _getExerciseType(int sessionNum) {
    final type = sessionNum % 3;
    if (type == 1) return '하체 운동';
    if (type == 2) return '상체 운동';
    return '등/코어 운동';
  }

  void _showSignatureDetailDialog(
    BuildContext context,
    int sessionNumber,
    String exerciseType,
    String dateStr,
    List<Offset?> points,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '$sessionNumber회차',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                exerciseType,
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              dateStr,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              '회원 서명',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: 280,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border, width: 2),
              ),
              child: CustomPaint(
                painter: _SignatureDetailPainter(points),
                size: const Size(280, 120),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle, size: 16, color: AppColors.success),
                  const SizedBox(width: 6),
                  Text(
                    '서명 확인됨',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColors.success,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('닫기'),
          ),
        ],
      ),
    );
  }

  List<Offset?> _convertSignaturePoints(dynamic points) {
    if (points == null) return [];
    final List<Offset?> result = [];
    for (var point in points) {
      if (point == null || (point['x'] == null && point['y'] == null)) {
        result.add(null);
      } else {
        result.add(Offset(
          (point['x'] as num?)?.toDouble() ?? 0,
          (point['y'] as num?)?.toDouble() ?? 0,
        ));
      }
    }
    return result;
  }
}

// 미니 서명 미리보기 페인터
class _MiniSignaturePainter extends CustomPainter {
  final List<Offset?> points;

  _MiniSignaturePainter(this.points);

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    // 서명 영역 계산
    double minX = double.infinity, maxX = 0, minY = double.infinity, maxY = 0;
    for (var p in points) {
      if (p != null) {
        minX = minX > p.dx ? p.dx : minX;
        maxX = maxX < p.dx ? p.dx : maxX;
        minY = minY > p.dy ? p.dy : minY;
        maxY = maxY < p.dy ? p.dy : maxY;
      }
    }

    if (minX == double.infinity) return;

    final srcWidth = maxX - minX;
    final srcHeight = maxY - minY;
    if (srcWidth <= 0 || srcHeight <= 0) return;

    final scaleX = size.width / srcWidth;
    final scaleY = size.height / srcHeight;
    final scale = scaleX < scaleY ? scaleX : scaleY;

    final paint = Paint()
      ..color = AppColors.success
      ..strokeWidth = 1.0
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < points.length - 1; i++) {
      if (points[i] != null && points[i + 1] != null) {
        final p1 = Offset(
          (points[i]!.dx - minX) * scale,
          (points[i]!.dy - minY) * scale,
        );
        final p2 = Offset(
          (points[i + 1]!.dx - minX) * scale,
          (points[i + 1]!.dy - minY) * scale,
        );
        canvas.drawLine(p1, p2, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// 서명 상세보기 페인터
class _SignatureDetailPainter extends CustomPainter {
  final List<Offset?> points;

  _SignatureDetailPainter(this.points);

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    // 서명 영역 계산
    double minX = double.infinity, maxX = 0, minY = double.infinity, maxY = 0;
    for (var p in points) {
      if (p != null) {
        minX = minX > p.dx ? p.dx : minX;
        maxX = maxX < p.dx ? p.dx : maxX;
        minY = minY > p.dy ? p.dy : minY;
        maxY = maxY < p.dy ? p.dy : maxY;
      }
    }

    if (minX == double.infinity) return;

    final srcWidth = maxX - minX;
    final srcHeight = maxY - minY;
    if (srcWidth <= 0 || srcHeight <= 0) return;

    final scaleX = (size.width - 20) / srcWidth;
    final scaleY = (size.height - 20) / srcHeight;
    final scale = scaleX < scaleY ? scaleX : scaleY;

    final offsetX = (size.width - srcWidth * scale) / 2;
    final offsetY = (size.height - srcHeight * scale) / 2;

    final paint = Paint()
      ..color = Colors.black
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < points.length - 1; i++) {
      if (points[i] != null && points[i + 1] != null) {
        final p1 = Offset(
          (points[i]!.dx - minX) * scale + offsetX,
          (points[i]!.dy - minY) * scale + offsetY,
        );
        final p2 = Offset(
          (points[i + 1]!.dx - minX) * scale + offsetX,
          (points[i + 1]!.dy - minY) * scale + offsetY,
        );
        canvas.drawLine(p1, p2, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// 커리큘럼 탭
class _CurriculumTab extends ConsumerWidget {
  final String memberId;

  const _CurriculumTab({required this.memberId});

  String _getCurrentPhase(int currentSession) {
    if (currentSession < 10) return '자세 습득기 (1-10회차)';
    if (currentSession < 20) return '근비대기 (11-20회차)';
    if (currentSession < 30) return '강도 상승기 (21-30회차)';
    return '유지기 (31회차~)';
  }

  int _getActivePhaseIndex(int currentSession) {
    if (currentSession < 10) return 0;
    if (currentSession < 20) return 1;
    if (currentSession < 30) return 2;
    return 3;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final member = ref.watch(memberByIdProvider(memberId));
    final currentSession = member?.currentSession ?? 0;
    final activePhaseIndex = _getActivePhaseIndex(currentSession);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 현재 단계
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.flag, color: AppColors.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '현재 단계',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      Text(
                        _getCurrentPhase(currentSession),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '현재 $currentSession회 완료',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // 커리큘럼 목록
          const Text(
            '운동 커리큘럼',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          _CurriculumPhaseCard(
            phase: '자세 습득기',
            sessions: '1-10회차',
            isActive: activePhaseIndex == 0,
            isCompleted: activePhaseIndex > 0,
          ),
          const SizedBox(height: 8),
          _CurriculumPhaseCard(
            phase: '근비대기',
            sessions: '11-20회차',
            isActive: activePhaseIndex == 1,
            isCompleted: activePhaseIndex > 1,
          ),
          const SizedBox(height: 8),
          _CurriculumPhaseCard(
            phase: '강도 상승기',
            sessions: '21-30회차',
            isActive: activePhaseIndex == 2,
            isCompleted: activePhaseIndex > 2,
          ),
          const SizedBox(height: 20),

          // 커리큘럼 관리 버튼
          OutlinedButton(
            onPressed: () {
              context.push(AppRoutes.trainerMemberCurriculumPath(memberId));
            },
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
            ),
            child: const Text('커리큘럼 관리'),
          ),
        ],
      ),
    );
  }
}

// 인바디 탭
class _BodyRecordTab extends StatefulWidget {
  final String? userId;

  const _BodyRecordTab({required this.userId});

  @override
  State<_BodyRecordTab> createState() => _BodyRecordTabState();
}

class _BodyRecordTabState extends State<_BodyRecordTab> {
  List<_InBodyRecord> _records = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRecords();
  }

  Future<void> _loadRecords() async {
    // userId가 없으면 (회원이 앱에 연결되지 않음) 로딩 완료 처리
    if (widget.userId == null || widget.userId!.isEmpty) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
      return;
    }

    try {
      final firestoreService = FirestoreService();
      final records = await firestoreService.getBodyRecords(widget.userId!);
      if (mounted) {
        setState(() {
          _records = records.map((r) => _InBodyRecord(
            id: r['id'] as String? ?? '',
            date: (r['date'] as dynamic)?.toDate() ?? DateTime.now(),
            weight: (r['weight'] as num?)?.toDouble() ?? 0,
            muscleMass: (r['muscleMass'] as num?)?.toDouble() ?? 0,
            bodyFatPercent: (r['bodyFatPercent'] as num?)?.toDouble() ?? 0,
            inBodyScore: (r['inBodyScore'] as num?)?.toInt() ?? 0,
          )).toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showAddRecordDialog() {
    final scoreController = TextEditingController();
    final weightController = TextEditingController();
    final muscleController = TextEditingController();
    final fatController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.add_chart, color: AppColors.primary),
            SizedBox(width: 8),
            Text('인바디 기록 추가'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: scoreController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: '인바디 점수',
                  hintText: '예: 75',
                  suffixText: '점',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: weightController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: '체중',
                  hintText: '예: 72.5',
                  suffixText: 'kg',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: muscleController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: '골격근량',
                  hintText: '예: 32.1',
                  suffixText: 'kg',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: fatController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: '체지방률',
                  hintText: '예: 18.5',
                  suffixText: '%',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('취소'),
          ),
          ElevatedButton(
            onPressed: () async {
              final score = int.tryParse(scoreController.text) ?? 0;
              final weight = double.tryParse(weightController.text);
              final muscle = double.tryParse(muscleController.text);
              final fat = double.tryParse(fatController.text);

              if (score > 0 && weight != null && muscle != null && fat != null) {
                // userId 확인
                if (widget.userId == null || widget.userId!.isEmpty) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('회원이 앱에 연결되지 않아 기록을 저장할 수 없습니다'),
                        backgroundColor: Colors.orange,
                      ),
                    );
                  }
                  Navigator.pop(dialogContext);
                  return;
                }
                // Firebase에 저장
                final firestoreService = FirestoreService();
                final recordId = DateTime.now().millisecondsSinceEpoch.toString();
                await firestoreService.saveBodyRecord(widget.userId!, {
                  'id': recordId,
                  'date': DateTime.now(),
                  'weight': weight,
                  'muscleMass': muscle,
                  'bodyFatPercent': fat,
                  'inBodyScore': score,
                });

                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }
                // 데이터 새로고침
                _loadRecords();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('인바디 기록이 추가되었습니다'), backgroundColor: AppColors.success),
                  );
                }
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('모든 항목을 올바르게 입력해주세요')),
                );
              }
            },
            child: const Text('저장'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    // userId가 없으면 (회원이 앱에 연결되지 않음) 안내 메시지 표시
    if (widget.userId == null || widget.userId!.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.link_off, size: 64, color: Colors.grey[400]),
              const SizedBox(height: 16),
              const Text(
                '회원이 아직 앱에 연결되지 않았습니다',
                style: TextStyle(fontSize: 16, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                '회원이 앱에 연결되면 인바디 기록을 함께 볼 수 있습니다',
                style: TextStyle(fontSize: 14, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    final latestRecord = _records.isNotEmpty ? _records.first : null;
    final reversedRecords = _records.reversed.toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 기록 추가 버튼
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '최근 측정',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              TextButton.icon(
                onPressed: _showAddRecordDialog,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('기록 추가'),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 최근 인바디 기록
          if (latestRecord != null)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${latestRecord.date.year}.${latestRecord.date.month.toString().padLeft(2, '0')}.${latestRecord.date.day.toString().padLeft(2, '0')}',
                        style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
                      ),
                      const Text(
                        '가장 최근',
                        style: TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: _BodyStatItem(label: '체중', value: '${latestRecord.weight}kg')),
                      Expanded(child: _BodyStatItem(label: '골격근량', value: '${latestRecord.muscleMass}kg')),
                      Expanded(child: _BodyStatItem(label: '체지방률', value: '${latestRecord.bodyFatPercent}%')),
                    ],
                  ),
                ],
              ),
            )
          else
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: const Center(
                child: Text('기록이 없습니다. 기록을 추가해주세요.', style: TextStyle(color: AppColors.textSecondary)),
              ),
            ),
          const SizedBox(height: 24),

          // 변화 추이 그래프 (3개 나란히)
          const Text(
            '변화 추이',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          if (_records.length >= 2) ...[
            _buildMiniChart('체중', 'kg', reversedRecords, (r) => r.weight, const Color(0xFF81C784)),
            const SizedBox(height: 12),
            _buildMiniChart('골격근량', 'kg', reversedRecords, (r) => r.muscleMass, const Color(0xFFFFB74D)),
            const SizedBox(height: 12),
            _buildMiniChart('체지방률', '%', reversedRecords, (r) => r.bodyFatPercent, const Color(0xFFE57373)),
          ] else
            Container(
              height: 100,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: const Center(
                child: Text('2개 이상의 기록이 있어야 그래프를 표시할 수 있습니다', style: TextStyle(color: AppColors.textTertiary)),
              ),
            ),
          const SizedBox(height: 24),

          // 기록 목록
          const Text(
            '기록 목록',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          ..._records.map((record) => Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Text(
                  '${record.date.year}.${record.date.month.toString().padLeft(2, '0')}.${record.date.day.toString().padLeft(2, '0')}',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                ),
                const Spacer(),
                Text('${record.weight}kg', style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                const SizedBox(width: 16),
                Text('${record.muscleMass}kg', style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                const SizedBox(width: 16),
                Text('${record.bodyFatPercent}%', style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildMiniChart(String title, String unit, List<_InBodyRecord> records, double Function(_InBodyRecord) getValue, Color color) {
    final latestValue = records.isNotEmpty ? getValue(records.last) : 0.0;
    final changeValue = records.length >= 2 ? getValue(records.last) - getValue(records[records.length - 2]) : 0.0;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(title, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
              const Spacer(),
              Text(
                '${latestValue.toStringAsFixed(1)}$unit',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color),
              ),
              if (changeValue != 0) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: changeValue > 0 ? AppColors.success.withValues(alpha: 0.1) : AppColors.error.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    '${changeValue > 0 ? '+' : ''}${changeValue.toStringAsFixed(1)}',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: changeValue > 0 ? AppColors.success : AppColors.error),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 50,
            child: CustomPaint(
              size: const Size(double.infinity, 50),
              painter: _SimpleMiniChartPainter(
                values: records.map(getValue).toList(),
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InBodyRecord {
  final String id;
  final DateTime date;
  final double weight;
  final double muscleMass;
  final double bodyFatPercent;
  final int inBodyScore;

  _InBodyRecord({
    this.id = '',
    required this.date,
    required this.weight,
    required this.muscleMass,
    required this.bodyFatPercent,
    this.inBodyScore = 0,
  });
}

class _SimpleMiniChartPainter extends CustomPainter {
  final List<double> values;
  final Color color;

  _SimpleMiniChartPainter({required this.values, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    final minValue = values.reduce((a, b) => a < b ? a : b) - 2;
    final maxValue = values.reduce((a, b) => a > b ? a : b) + 2;
    final range = maxValue - minValue;

    final linePaint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [color.withValues(alpha: 0.3), color.withValues(alpha: 0.0)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    final stepX = size.width / (values.length - 1).clamp(1, 100);
    final path = Path();
    final fillPath = Path();
    final points = <Offset>[];

    for (int i = 0; i < values.length; i++) {
      final x = i * stepX;
      final y = size.height - ((values[i] - minValue) / range * size.height);
      points.add(Offset(x, y));

      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fillPath.lineTo(x, y);
      }
    }

    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, linePaint);

    // 마지막 포인트 강조
    if (points.isNotEmpty) {
      final lastPoint = points.last;
      canvas.drawCircle(lastPoint, 4, Paint()..color = Colors.white);
      canvas.drawCircle(lastPoint, 3, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// 공통 위젯들
class _EditableInfoCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _EditableInfoCard({required this.title, required this.children});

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
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

class _EditableInfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final VoidCallback? onTap;

  const _EditableInfoRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: valueColor,
                  ),
                ),
                if (onTap != null) ...[
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.edit,
                    size: 14,
                    color: AppColors.textTertiary,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickMenuButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickMenuButton({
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
            Icon(icon, color: AppColors.primary),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CurriculumPhaseCard extends StatelessWidget {
  final String phase;
  final String sessions;
  final bool isActive;
  final bool isCompleted;

  const _CurriculumPhaseCard({
    required this.phase,
    required this.sessions,
    required this.isActive,
    this.isCompleted = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color cardColor = isCompleted
        ? AppColors.success.withValues(alpha: 0.05)
        : isActive
            ? AppColors.primary.withValues(alpha: 0.05)
            : AppColors.surface;
    final Color borderColor = isCompleted
        ? AppColors.success
        : isActive
            ? AppColors.primary
            : AppColors.border;
    final Color dotColor = isCompleted
        ? AppColors.success
        : isActive
            ? AppColors.primary
            : AppColors.textTertiary;
    final Color textColor = isCompleted
        ? AppColors.success
        : isActive
            ? AppColors.primary
            : AppColors.textPrimary;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          isCompleted
              ? const Icon(Icons.check_circle, size: 16, color: AppColors.success)
              : Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  phase,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
                Text(
                  sessions,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (isActive)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                '진행중',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _BodyStatItem extends StatelessWidget {
  final String label;
  final String value;

  const _BodyStatItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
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

// 전자서명 다이얼로그
void _showSignatureDialog(BuildContext context, WidgetRef ref, Member member) {
  showDialog(
    context: context,
    builder: (context) => _SignatureDialog(member: member, ref: ref),
  );
}

class _SignatureDialog extends StatefulWidget {
  final Member member;
  final WidgetRef ref;

  const _SignatureDialog({required this.member, required this.ref});

  @override
  State<_SignatureDialog> createState() => _SignatureDialogState();
}

class _SignatureDialogState extends State<_SignatureDialog> {
  final List<Offset?> _points = [];
  bool _hasSigned = false;
  bool _isSaving = false;

  Future<void> _saveAndComplete() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);

    try {
      final trainerId = widget.ref.read(currentUserProvider)?.id;
      if (trainerId == null) {
        throw Exception('트레이너 정보를 찾을 수 없습니다');
      }

      // 서명 포인트를 저장 가능한 형태로 변환
      final signaturePoints = _points.map((p) {
        if (p == null) return <String, double>{};
        return {'x': p.dx, 'y': p.dy};
      }).toList();

      // 회차에 따른 운동 종류 결정
      final sessionNum = widget.member.currentSession + 1;
      String exerciseType;
      if (sessionNum % 3 == 1) {
        exerciseType = '하체 운동';
      } else if (sessionNum % 3 == 2) {
        exerciseType = '상체 운동';
      } else {
        exerciseType = '등/코어 운동';
      }

      // Firebase에 세션 기록 저장
      final firestoreService = FirestoreService();
      debugPrint('[PT기록 저장] memberId: ${widget.member.id}, sessionNumber: ${widget.member.currentSession + 1}, trainerId: $trainerId');
      await firestoreService.saveSessionRecord(
        trainerId: trainerId,
        memberId: widget.member.id,
        memberName: widget.member.name,
        sessionNumber: widget.member.currentSession + 1,
        totalSessions: widget.member.totalSessions,
        signaturePoints: signaturePoints,
        focus: exerciseType,
      );
      debugPrint('[PT기록 저장 완료] 문서 ID: ${widget.member.id}_${widget.member.currentSession + 1}');

      // 회차 증가 (await로 저장 완료 보장)
      await widget.ref.read(membersProvider.notifier).updateMember(
        widget.member.id,
        widget.member.copyWith(
          currentSession: widget.member.currentSession + 1,
          lastSessionDate: DateTime.now(),
        ),
      );
      // 홈 화면의 오늘 수업도 완료 처리 (로컬 상태 업데이트)
      widget.ref.read(sessionsProvider.notifier).completeSessionByMemberId(widget.member.id);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${widget.member.name}님 ${widget.member.currentSession + 1}회차 수업 완료!'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('저장 실패: $e'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          const Icon(Icons.edit, color: AppColors.primary),
          const SizedBox(width: 8),
          Text('${widget.member.currentSession + 1}회차 수업 완료'),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text(
                  '${widget.member.currentSession + 1}회차',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '총 ${widget.member.totalSessions}회 중',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            '회원 서명',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: 150,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border, width: 2),
            ),
            child: GestureDetector(
              onPanStart: (details) {
                setState(() {
                  _hasSigned = true;
                  _points.add(details.localPosition);
                });
              },
              onPanUpdate: (details) {
                setState(() {
                  _points.add(details.localPosition);
                });
              },
              onPanEnd: (details) {
                setState(() {
                  _points.add(null);
                });
              },
              child: CustomPaint(
                painter: _SignaturePainter(_points),
                size: Size.infinite,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () {
                setState(() {
                  _points.clear();
                  _hasSigned = false;
                });
              },
              child: const Text('다시 서명'),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.pop(context),
          child: const Text('취소'),
        ),
        ElevatedButton(
          onPressed: _hasSigned && !_isSaving ? _saveAndComplete : null,
          child: _isSaving
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
              : const Text('완료'),
        ),
      ],
    );
  }
}

class _SignaturePainter extends CustomPainter {
  final List<Offset?> points;

  _SignaturePainter(this.points);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < points.length - 1; i++) {
      if (points[i] != null && points[i + 1] != null) {
        canvas.drawLine(points[i]!, points[i + 1]!, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SignaturePainter oldDelegate) => true;
}
