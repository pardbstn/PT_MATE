import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/services/firestore_service.dart';
import '../../../providers/auth/auth_provider.dart';
import '../../../providers/member/member_pt_provider.dart';

class MemberCurriculumScreen extends ConsumerStatefulWidget {
  const MemberCurriculumScreen({super.key});

  @override
  ConsumerState<MemberCurriculumScreen> createState() => _MemberCurriculumScreenState();
}

class _MemberCurriculumScreenState extends ConsumerState<MemberCurriculumScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  List<Map<String, dynamic>> _phases = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCurriculumPhases();
  }

  Future<void> _loadCurriculumPhases() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    setState(() => _isLoading = true);
    try {
      // Firebase에서 구간 로드 (읽기 전용 - 기본 구간 생성하지 않음)
      final phases = await _firestoreService.getCurriculumPhases(user.id);
      setState(() {
        _phases = phases;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('커리큘럼 로드 오류: $e');
      setState(() {
        _phases = [];
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('커리큘럼 로드 실패: $e')),
        );
      }
    }
  }

  String _getPhaseName(int session) {
    for (final phase in _phases) {
      final start = phase['startSession'] as int? ?? 0;
      final end = phase['endSession'] as int? ?? 0;
      if (session >= start && session <= end) {
        return phase['name'] as String? ?? '';
      }
    }
    if (session <= 6) return '자세 습득 단계';
    if (session <= 18) return '근비대 단계';
    return '강도 상승 단계';
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('로그인이 필요합니다')),
      );
    }

    final hasTrainer = user.trainerId != null && user.trainerId!.isNotEmpty;

    // PT 정보 가져오기
    final ptInfo = hasTrainer
        ? ref.watch(memberPTProvider(MemberPTParams(
            memberId: user.id,
            trainerId: user.trainerId!,
          )))
        : null;

    final currentSession = ptInfo?.currentSession ?? 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('내 커리큘럼'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadCurriculumPhases,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 현재 진행 상황
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.location_on, color: AppColors.primary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '현재: $currentSession회차 (${_getPhaseName(currentSession)})',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // 구간이 없을 때
                    if (_phases.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(32),
                        child: Center(
                          child: Column(
                            children: [
                              Icon(Icons.folder_open, size: 64, color: AppColors.textTertiary),
                              const SizedBox(height: 16),
                              const Text(
                                '아직 커리큘럼이 설정되지 않았습니다',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                '트레이너가 커리큘럼을 설정하면 여기에 표시됩니다',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.textTertiary,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),

                    // 구간별 리스트 (읽기 전용)
                    ..._phases.map((phase) => _ReadOnlyPhaseSection(
                      phase: phase,
                      currentSession: currentSession,
                      memberId: user.id,
                    )),
                  ],
                ),
              ),
            ),
    );
  }
}

class _ReadOnlyPhaseSection extends StatefulWidget {
  final Map<String, dynamic> phase;
  final int currentSession;
  final String memberId;

  const _ReadOnlyPhaseSection({
    required this.phase,
    required this.currentSession,
    required this.memberId,
  });

  @override
  State<_ReadOnlyPhaseSection> createState() => _ReadOnlyPhaseSectionState();
}

class _ReadOnlyPhaseSectionState extends State<_ReadOnlyPhaseSection> {
  final FirestoreService _firestoreService = FirestoreService();
  Map<int, String> _customTitles = {};

  @override
  void initState() {
    super.initState();
    _loadCustomTitles();
  }

  Future<void> _loadCustomTitles() async {
    final titles = await _firestoreService.getAllSessionTitles(widget.memberId);
    if (mounted) {
      setState(() => _customTitles = titles);
    }
  }

  String _getDefaultTitle(int sessionNum) {
    if (sessionNum % 3 == 1) return '하체 운동';
    if (sessionNum % 3 == 2) return '상체 운동';
    return '등/코어 운동';
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.phase['name'] as String? ?? '';
    final purpose = widget.phase['purpose'] as String? ?? '';
    final startSession = widget.phase['startSession'] as int? ?? 1;
    final endSession = widget.phase['endSession'] as int? ?? 1;

    // 해당 구간의 회차 리스트 생성
    final sessions = List.generate(
      endSession - startSession + 1,
      (i) => startSession + i,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 구간 헤더 (읽기 전용 - 탭 기능 없음)
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$name ($startSession~$endSession회차)',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (purpose.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        purpose,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 회차 리스트 (읽기 전용)
        ...sessions.map((sessionNum) {
          final isCurrent = sessionNum == widget.currentSession;
          final isCompleted = sessionNum < widget.currentSession;

          // 커스텀 타이틀이 있으면 사용, 없으면 기본값
          final sessionTitle = _customTitles[sessionNum] ?? _getDefaultTitle(sessionNum);

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: isCurrent
                        ? AppColors.primary
                        : isCompleted
                            ? AppColors.success
                            : AppColors.border,
                    shape: BoxShape.circle,
                  ),
                  child: isCompleted || isCurrent
                      ? const Icon(Icons.check, size: 14, color: Colors.white)
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          '$sessionNum회차 - $sessionTitle',
                          style: TextStyle(
                            fontSize: 14,
                            color: sessionNum <= widget.currentSession
                                ? AppColors.textPrimary
                                : AppColors.textTertiary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isCurrent) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            '현재',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                      if (isCompleted) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.success,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            '완료',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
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
        const SizedBox(height: 24),
      ],
    );
  }
}
