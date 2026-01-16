import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/models/enums.dart';
import '../../../data/services/firestore_service.dart';
import '../../../providers/auth/auth_provider.dart';
import '../body_records/member_body_record_screen.dart';

class MemberMyInfoScreen extends ConsumerStatefulWidget {
  const MemberMyInfoScreen({super.key});

  @override
  ConsumerState<MemberMyInfoScreen> createState() => _MemberMyInfoScreenState();
}

class _MemberMyInfoScreenState extends ConsumerState<MemberMyInfoScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final FirestoreService _firestoreService = FirestoreService();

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

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('내 정보')),
        body: const Center(child: Text('로그인이 필요합니다')),
      );
    }

    if (user.trainerId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('내 정보')),
        body: const Center(child: Text('트레이너와 연결되지 않았습니다')),
      );
    }

    // 실시간 스트림으로 회원 데이터 가져오기
    return StreamBuilder<Map<String, dynamic>?>(
      stream: _firestoreService.myPTInfoStream(user.id, user.trainerId!).map((member) => member?.toJson()),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: AppBar(title: const Text('내 정보')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        final memberData = snapshot.data;
        final currentSession = memberData?['currentSession'] as int? ?? 0;
        final totalSessions = memberData?['totalSessions'] as int? ?? 0;
        final remainingSessions = totalSessions - currentSession;
        final goalStr = memberData?['goal'] as String? ?? 'diet';
        final goal = MemberGoal.values.firstWhere(
          (e) => e.value == goalStr,
          orElse: () => MemberGoal.diet,
        );

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => context.pop(),
            ),
            title: const Text('내 정보'),
          ),
          body: Column(
            children: [
              // 프로필 헤더
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                color: AppColors.surface,
                child: Column(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          user.name.isNotEmpty ? user.name[0] : '?',
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      user.name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: _getGoalColor(goal).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        goal.label,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: _getGoalColor(goal),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // PT 진행 상황
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildStatItem('진행 회차', '$currentSession회'),
                        Container(
                          width: 1,
                          height: 30,
                          color: AppColors.border,
                        ),
                        _buildStatItem('총 회차', '$totalSessions회'),
                        Container(
                          width: 1,
                          height: 30,
                          color: AppColors.border,
                        ),
                        _buildStatItem('잔여 회차', '$remainingSessions회'),
                      ],
                    ),
                  ],
                ),
              ),

              // 탭바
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

              // 탭 내용
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _OverviewTab(memberData: memberData, user: user),
                    _PtRecordTab(userId: user.id, trainerId: user.trainerId),
                    _CurriculumTab(
                      currentSession: currentSession,
                      userId: user.id,
                      trainerId: user.trainerId!,
                    ),
                    _InBodyTab(memberId: user.id),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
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

  Color _getGoalColor(MemberGoal goal) {
    switch (goal) {
      case MemberGoal.diet:
        return Colors.orange;
      case MemberGoal.bulk:
        return Colors.blue;
      case MemberGoal.rehab:
        return Colors.green;
      case MemberGoal.posture:
        return Colors.purple;
      case MemberGoal.etc:
        return Colors.teal;
    }
  }
}

// 개요 탭
class _OverviewTab extends StatelessWidget {
  final Map<String, dynamic>? memberData;
  final dynamic user;

  const _OverviewTab({required this.memberData, required this.user});

  @override
  Widget build(BuildContext context) {
    final startDateStr = memberData?['startDate'] as String?;
    final startDate = startDateStr != null ? DateTime.tryParse(startDateStr) : null;
    final expirationDateStr = memberData?['expirationDate'] as String?;
    final expirationDate = expirationDateStr != null ? DateTime.tryParse(expirationDateStr) : null;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 기본 정보
          const Text(
            '기본 정보',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                _InfoRow(label: '이름', value: user.name),
                const Divider(height: 24),
                _InfoRow(
                  label: '시작일',
                  value: startDate != null
                      ? '${startDate.year}.${startDate.month.toString().padLeft(2, '0')}.${startDate.day.toString().padLeft(2, '0')}'
                      : '-',
                ),
                if (expirationDate != null) ...[
                  const Divider(height: 24),
                  _InfoRow(
                    label: '만료일',
                    value: '${expirationDate.year}.${expirationDate.month.toString().padLeft(2, '0')}.${expirationDate.day.toString().padLeft(2, '0')}',
                  ),
                ],
                const Divider(height: 24),
                _InfoRow(
                  label: '성별',
                  value: memberData?['gender'] ?? '-',
                ),
                const Divider(height: 24),
                _InfoRow(
                  label: '나이',
                  value: memberData?['age'] != null ? '${memberData!['age']}세' : '-',
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // PT 정보
          const Text(
            'PT 정보',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                _InfoRow(
                  label: '진행 회차',
                  value: '${memberData?['currentSession'] ?? 0}회',
                ),
                const Divider(height: 24),
                _InfoRow(
                  label: '총 회차',
                  value: '${memberData?['totalSessions'] ?? 0}회',
                ),
                const Divider(height: 24),
                _InfoRow(
                  label: '잔여 회차',
                  value: '${(memberData?['totalSessions'] ?? 0) - (memberData?['currentSession'] ?? 0)}회',
                ),
              ],
            ),
          ),
        ],
      ),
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

// PT 기록 탭 - 실시간 스트림 기반 (userId로 memberId 조회 후 기록 표시)
class _PtRecordTab extends StatefulWidget {
  final String? userId;
  final String? trainerId;

  const _PtRecordTab({required this.userId, required this.trainerId});

  @override
  State<_PtRecordTab> createState() => _PtRecordTabState();
}

class _PtRecordTabState extends State<_PtRecordTab> {
  final FirestoreService _firestoreService = FirestoreService();
  String? _memberId;
  bool _isLoading = true;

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

  void _showSignatureDetailDialog(
    BuildContext context,
    int sessionNumber,
    String dateStr,
    List<Offset?> points,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.verified, color: AppColors.success),
            const SizedBox(width: 8),
            Text('$sessionNumber회차 서명'),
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
            Container(
              width: 280,
              height: 150,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border, width: 2),
              ),
              child: CustomPaint(
                painter: _SignatureDetailPainter(points),
                size: const Size(280, 150),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle, size: 16, color: AppColors.success),
                  SizedBox(width: 6),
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

  @override
  void initState() {
    super.initState();
    _loadMemberId();
  }

  Future<void> _loadMemberId() async {
    if (widget.userId == null || widget.trainerId == null) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      final memberData = await _firestoreService.getMemberDataByUserId(
        widget.trainerId!,
        widget.userId!,
      );
      if (mounted) {
        setState(() {
          _memberId = memberData?['id'] as String?;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('memberId 로드 오류: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_memberId == null) {
      return const Center(child: Text('회원 정보를 찾을 수 없습니다'));
    }

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: _firestoreService.sessionRecordsStream(_memberId!),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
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
            final sessionNum = record['sessionNumber'] as int? ?? 0;
            final focus = record['focus'] as String? ?? '';
            final note = record['note'] as String? ?? '';
            final hasSignature = (record['signaturePoints'] as List?)?.isNotEmpty ?? false;

            // 운동 종류 결정
            String exerciseType;
            if (sessionNum % 3 == 1) {
              exerciseType = '하체 운동';
            } else if (sessionNum % 3 == 2) {
              exerciseType = '상체 운동';
            } else {
              exerciseType = '등/코어 운동';
            }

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
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '$sessionNum회차',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          exerciseType,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.check_circle,
                        color: AppColors.success,
                        size: 20,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.calendar_today, size: 14, color: AppColors.textTertiary),
                      const SizedBox(width: 4),
                      Text(
                        dateStr,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  // 전자서명 표시 영역
                  if (hasSignature) ...[
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: () => _showSignatureDetailDialog(
                        context,
                        sessionNum,
                        dateStr,
                        _convertSignaturePoints(record['signaturePoints']),
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.success.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.verified, size: 16, color: AppColors.success),
                            const SizedBox(width: 6),
                            const Text(
                              '서명 완료',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AppColors.success,
                              ),
                            ),
                            const SizedBox(width: 12),
                            // 미니 서명 미리보기
                            Container(
                              width: 80,
                              height: 30,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: CustomPaint(
                                painter: _MiniSignaturePainter(
                                  _convertSignaturePoints(record['signaturePoints']),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(Icons.zoom_in, size: 16, color: AppColors.success),
                          ],
                        ),
                      ),
                    ),
                  ],
                  if (focus.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      '집중: $focus',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                  if (note.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      '메모: $note',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textTertiary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }
}

// 커리큘럼 탭 - Firebase에서 데이터 로드
class _CurriculumTab extends StatefulWidget {
  final int currentSession;
  final String userId;
  final String trainerId;

  const _CurriculumTab({
    required this.currentSession,
    required this.userId,
    required this.trainerId,
  });

  @override
  State<_CurriculumTab> createState() => _CurriculumTabState();
}

class _CurriculumTabState extends State<_CurriculumTab> {
  final FirestoreService _firestoreService = FirestoreService();
  List<Map<String, dynamic>> _phases = [];
  bool _isLoading = true;
  String? _memberId;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      // userId로 memberId 찾기
      final memberData = await _firestoreService.getMemberDataByUserId(
        widget.trainerId,
        widget.userId,
      );
      _memberId = memberData?['id'] as String?;

      if (_memberId != null) {
        final phases = await _firestoreService.getCurriculumPhases(_memberId!);
        if (mounted) {
          setState(() {
            _phases = phases;
            _isLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    } catch (e) {
      debugPrint('커리큘럼 로드 오류: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _getCurrentPhaseName() {
    for (final phase in _phases) {
      final start = phase['startSession'] as int? ?? 0;
      final end = phase['endSession'] as int? ?? 0;
      if (widget.currentSession >= start && widget.currentSession <= end) {
        return '${phase['name']} ($start-$end회차)';
      }
    }
    if (_phases.isNotEmpty) {
      final last = _phases.last;
      return '${last['name']} 이후';
    }
    return '진행 중';
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_phases.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.timeline, size: 64, color: AppColors.textTertiary),
            const SizedBox(height: 16),
            const Text(
              '커리큘럼이 아직 설정되지 않았습니다',
              style: TextStyle(
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              '트레이너가 커리큘럼을 설정하면\n여기에 표시됩니다',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textTertiary,
              ),
            ),
          ],
        ),
      );
    }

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
                        _getCurrentPhaseName(),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '현재 ${widget.currentSession}회 완료',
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
          ..._phases.map((phase) {
            final name = phase['name'] as String? ?? '';
            final purpose = phase['purpose'] as String? ?? '';
            final start = phase['startSession'] as int? ?? 0;
            final end = phase['endSession'] as int? ?? 0;
            final isActive = widget.currentSession >= start && widget.currentSession <= end;
            final isCompleted = widget.currentSession > end;

            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _CurriculumPhaseCard(
                phase: name,
                sessions: '$start-$end회차',
                purpose: purpose,
                isActive: isActive,
                isCompleted: isCompleted,
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _CurriculumPhaseCard extends StatelessWidget {
  final String phase;
  final String sessions;
  final String? purpose;
  final bool isActive;
  final bool isCompleted;

  const _CurriculumPhaseCard({
    required this.phase,
    required this.sessions,
    this.purpose,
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
                    color: isActive ? AppColors.primary : AppColors.textTertiary,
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
                if (purpose != null && purpose!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    purpose!,
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textTertiary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// 인바디 탭 - bodyRecordProvider를 사용하여 홈 화면과 연동
class _InBodyTab extends ConsumerWidget {
  final String memberId;

  const _InBodyTab({required this.memberId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recordsAsync = ref.watch(bodyRecordProvider(memberId));

    return recordsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('오류가 발생했습니다: $e')),
      data: (records) => _buildContent(context, ref, records),
    );
  }

  Widget _buildContent(BuildContext context, WidgetRef ref, List<BodyRecordItem> records) {
    if (records.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.monitor_weight_outlined,
              size: 64,
              color: AppColors.textTertiary,
            ),
            const SizedBox(height: 16),
            const Text(
              '인바디 기록을 하여\n그래프로 확인해보세요',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _showAddRecordDialog(context, ref),
              icon: const Icon(Icons.add),
              label: const Text('기록 추가'),
            ),
          ],
        ),
      );
    }

    final reversedRecords = records.reversed.toList();
    final latestRecord = records.first;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 최근 기록 요약
          _buildLatestSummary(latestRecord),
          const SizedBox(height: 24),

          // 변화 추이 그래프 섹션
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '변화 추이',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton.icon(
                onPressed: () => _showAddRecordDialog(context, ref),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('기록 추가'),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // 4개의 그래프를 2x2 그리드로 표시
          Row(
            children: [
              Expanded(
                child: _buildMiniChart(
                  title: '인바디 점수',
                  unit: '점',
                  records: reversedRecords,
                  getValue: (r) => r.inBodyScore.toDouble(),
                  color: const Color(0xFF4FC3F7),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMiniChart(
                  title: '체중',
                  unit: 'kg',
                  records: reversedRecords,
                  getValue: (r) => r.weight,
                  color: const Color(0xFF81C784),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildMiniChart(
                  title: '골격근량',
                  unit: 'kg',
                  records: reversedRecords,
                  getValue: (r) => r.muscleMass,
                  color: const Color(0xFFFFB74D),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMiniChart(
                  title: '체지방률',
                  unit: '%',
                  records: reversedRecords,
                  getValue: (r) => r.bodyFatPercent,
                  color: const Color(0xFFE57373),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // 기록 목록
          const Text(
            '기록 목록',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ...records.map((record) => _buildRecordItem(context, ref, record)),
        ],
      ),
    );
  }

  Widget _buildLatestSummary(BodyRecordItem record) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                '최근 측정',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  '가장 최근',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _formatDate(record.date),
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildSummaryItem('체중', '${record.weight}kg'),
              _buildSummaryItem('골격근량', '${record.muscleMass}kg'),
              _buildSummaryItem('체지방률', '${record.bodyFatPercent}%'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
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

  Widget _buildMiniChart({
    required String title,
    required String unit,
    required List<BodyRecordItem> records,
    required double Function(BodyRecordItem) getValue,
    required Color color,
  }) {
    final latestValue = records.isNotEmpty ? getValue(records.last) : 0.0;
    final changeValue = records.length >= 2
        ? getValue(records.last) - getValue(records[records.length - 2])
        : 0.0;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Text(
                '${latestValue.toStringAsFixed(1)}$unit',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const Spacer(),
              if (changeValue != 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: changeValue > 0
                        ? AppColors.success.withValues(alpha: 0.1)
                        : AppColors.error.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    '${changeValue > 0 ? '+' : ''}${changeValue.toStringAsFixed(1)}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: changeValue > 0 ? AppColors.success : AppColors.error,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 60,
            child: _MiniLineChart(
              records: records,
              getValue: getValue,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecordItem(BuildContext context, WidgetRef ref, BodyRecordItem record) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Text(
            _formatDate(record.date),
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildRecordValue('${record.inBodyScore}점'),
                _buildRecordValue('${record.weight}kg'),
                _buildRecordValue('${record.muscleMass}kg'),
                _buildRecordValue('${record.bodyFatPercent}%'),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, size: 20, color: AppColors.textTertiary),
            onPressed: () => _deleteRecord(context, ref, record),
          ),
        ],
      ),
    );
  }

  Widget _buildRecordValue(String value) {
    return Text(
      value,
      style: const TextStyle(
        fontSize: 13,
        color: AppColors.textSecondary,
      ),
    );
  }

  void _showAddRecordDialog(BuildContext context, WidgetRef ref) {
    final scoreController = TextEditingController();
    final weightController = TextEditingController();
    final muscleController = TextEditingController();
    final fatController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('인바디 기록 추가'),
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
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: weightController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: '체중',
                  hintText: '예: 70.5',
                  suffixText: 'kg',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: muscleController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: '골격근량',
                  hintText: '예: 32.5',
                  suffixText: 'kg',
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
              final weight = double.tryParse(weightController.text) ?? 0;
              final muscle = double.tryParse(muscleController.text) ?? 0;
              final fat = double.tryParse(fatController.text) ?? 0;

              if (score > 0 && weight > 0 && muscle > 0 && fat > 0) {
                final record = BodyRecordItem(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  date: DateTime.now(),
                  weight: weight,
                  muscleMass: muscle,
                  bodyFatPercent: fat,
                  inBodyScore: score,
                );
                // Firebase에 저장
                await FirestoreService().saveBodyRecord(memberId, record.toJson());
                if (!context.mounted) return;
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('인바디 기록이 추가되었습니다')),
                );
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

  void _deleteRecord(BuildContext context, WidgetRef ref, BodyRecordItem record) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('기록 삭제'),
        content: Text('${_formatDate(record.date)} 기록을 삭제하시겠습니까?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('취소'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () async {
              // Firebase에서 삭제
              await FirestoreService().deleteBodyRecord(memberId, record.id);
              if (!context.mounted) return;
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('기록이 삭제되었습니다')),
              );
            },
            child: const Text('삭제'),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.year}.${date.month.toString().padLeft(2, '0')}.${date.day.toString().padLeft(2, '0')}';
  }
}

class _MiniLineChart extends StatelessWidget {
  final List<BodyRecordItem> records;
  final double Function(BodyRecordItem) getValue;
  final Color color;

  const _MiniLineChart({
    required this.records,
    required this.getValue,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    if (records.isEmpty) {
      return const Center(child: Text('데이터 없음', style: TextStyle(fontSize: 12)));
    }

    final values = records.map(getValue).toList();
    final minValue = values.reduce((a, b) => a < b ? a : b) - 5;
    final maxValue = values.reduce((a, b) => a > b ? a : b) + 5;

    return CustomPaint(
      size: const Size(double.infinity, 60),
      painter: _MiniChartPainter(
        values: values,
        minValue: minValue,
        maxValue: maxValue,
        color: color,
      ),
    );
  }
}

class _MiniChartPainter extends CustomPainter {
  final List<double> values;
  final double minValue;
  final double maxValue;
  final Color color;

  _MiniChartPainter({
    required this.values,
    required this.minValue,
    required this.maxValue,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    final chartHeight = size.height;
    final chartWidth = size.width;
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
        colors: [
          color.withValues(alpha: 0.3),
          color.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, chartWidth, chartHeight))
      ..style = PaintingStyle.fill;

    final stepX = chartWidth / (values.length - 1).clamp(1, 100);
    final path = Path();
    final fillPath = Path();
    final points = <Offset>[];

    for (int i = 0; i < values.length; i++) {
      final x = i * stepX;
      final y = chartHeight - ((values[i] - minValue) / range * chartHeight);
      points.add(Offset(x, y));

      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, chartHeight);
        fillPath.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fillPath.lineTo(x, y);
      }
    }

    fillPath.lineTo(chartWidth, chartHeight);
    fillPath.close();

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, linePaint);

    if (points.isNotEmpty) {
      final lastPoint = points.last;
      canvas.drawCircle(
        lastPoint,
        4,
        Paint()..color = Colors.white,
      );
      canvas.drawCircle(
        lastPoint,
        3,
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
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

    final scaleX = (size.width - 8) / srcWidth;
    final scaleY = (size.height - 8) / srcHeight;
    final scale = scaleX < scaleY ? scaleX : scaleY;

    final offsetX = (size.width - srcWidth * scale) / 2;
    final offsetY = (size.height - srcHeight * scale) / 2;

    final paint = Paint()
      ..color = AppColors.success
      ..strokeWidth = 1.0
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
