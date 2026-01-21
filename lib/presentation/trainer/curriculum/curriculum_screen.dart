import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/services/firestore_service.dart';
import '../../../providers/members/members_provider.dart';
import '../../router/app_routes.dart';

class CurriculumScreen extends ConsumerStatefulWidget {
  final String memberId;

  const CurriculumScreen({super.key, required this.memberId});

  @override
  ConsumerState<CurriculumScreen> createState() => _CurriculumScreenState();
}

class _CurriculumScreenState extends ConsumerState<CurriculumScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  List<Map<String, dynamic>> _phases = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCurriculumPhases();
  }

  Future<void> _loadCurriculumPhases() async {
    setState(() => _isLoading = true);
    try {
      // 먼저 중복 구간 정리
      await _firestoreService.cleanupAllDuplicateCurriculumPhases(widget.memberId);
      // 기본 구간이 없으면 Firebase에 생성
      await _firestoreService.createDefaultCurriculumPhases(widget.memberId);
      // Firebase에서 구간 로드
      final phases = await _firestoreService.getCurriculumPhases(widget.memberId);
      setState(() {
        _phases = phases;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('커리큘럼 로드 오류: $e');
      // Firebase 오류 시에도 기본 구간 생성 시도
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
    final member = ref.watch(memberByIdProvider(widget.memberId));
    final currentSession = member?.currentSession ?? 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('커리큘럼'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddPhaseDialog(),
          ),
        ],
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
                                '커리큘럼 구간이 없습니다',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                '오른쪽 상단 + 버튼을 눌러 구간을 추가하세요',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.textTertiary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                    // 구간별 리스트
                    ..._phases.map((phase) => _PhaseSection(
                      phase: phase,
                      currentSession: currentSession,
                      memberId: widget.memberId,
                      onEdit: () => _showEditPhaseDialog(phase),
                      onDelete: () => _deletePhase(phase['id'] as String),
                    )),
                  ],
                ),
              ),
            ),
    );
  }

  void _showAddPhaseDialog() {
    final nameController = TextEditingController();
    final descController = TextEditingController();
    final startSessionController = TextEditingController();
    final endSessionController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('구간 추가'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: '구간 이름',
                  hintText: '예: 자세 습득, 근비대',
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: descController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: '목적',
                  hintText: '이 구간의 목적을 입력하세요',
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: startSessionController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: '시작 회차',
                        hintText: '1',
                      ),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Text('~', style: TextStyle(fontSize: 18)),
                  ),
                  Expanded(
                    child: TextField(
                      controller: endSessionController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: '종료 회차',
                        hintText: '6',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('취소'),
          ),
          ElevatedButton(
            onPressed: () async {
              final startSession = int.tryParse(startSessionController.text);
              final endSession = int.tryParse(endSessionController.text);

              if (nameController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('구간 이름을 입력해주세요')),
                );
                return;
              }

              if (startSession == null || endSession == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('회차를 올바르게 입력해주세요')),
                );
                return;
              }

              if (startSession > endSession) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('시작 회차가 종료 회차보다 클 수 없습니다')),
                );
                return;
              }

              await _firestoreService.saveCurriculumPhase({
                'memberId': widget.memberId,
                'name': nameController.text,
                'purpose': descController.text,
                'startSession': startSession,
                'endSession': endSession,
                'orderIndex': _phases.length,
              });

              if (!context.mounted) return;
              Navigator.pop(context);
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('구간이 추가되었습니다')),
              );
              _loadCurriculumPhases();
            },
            child: const Text('추가'),
          ),
        ],
      ),
    );
  }

  void _showEditPhaseDialog(Map<String, dynamic> phase) {
    final nameController = TextEditingController(text: phase['name'] as String? ?? '');
    final descController = TextEditingController(text: phase['purpose'] as String? ?? '');
    final startSessionController = TextEditingController(text: (phase['startSession'] ?? '').toString());
    final endSessionController = TextEditingController(text: (phase['endSession'] ?? '').toString());
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('구간 수정'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  enabled: !isLoading,
                  decoration: const InputDecoration(
                    labelText: '구간 이름',
                    hintText: '예: 자세 습득, 근비대',
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: descController,
                  maxLines: 2,
                  enabled: !isLoading,
                  decoration: const InputDecoration(
                    labelText: '목적',
                    hintText: '이 구간의 목적을 입력하세요',
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: startSessionController,
                        keyboardType: TextInputType.number,
                        enabled: !isLoading,
                        decoration: const InputDecoration(
                          labelText: '시작 회차',
                          hintText: '1',
                        ),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: Text('~', style: TextStyle(fontSize: 18)),
                    ),
                    Expanded(
                      child: TextField(
                        controller: endSessionController,
                        keyboardType: TextInputType.number,
                        enabled: !isLoading,
                        decoration: const InputDecoration(
                          labelText: '종료 회차',
                          hintText: '6',
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: isLoading ? null : () => Navigator.pop(dialogContext),
              child: const Text('취소'),
            ),
            ElevatedButton(
              onPressed: isLoading ? null : () async {
                final startSession = int.tryParse(startSessionController.text);
                final endSession = int.tryParse(endSessionController.text);

                if (nameController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('구간 이름을 입력해주세요')),
                  );
                  return;
                }

                if (startSession == null || endSession == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('회차를 올바르게 입력해주세요')),
                  );
                  return;
                }

                if (startSession > endSession) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('시작 회차가 종료 회차보다 클 수 없습니다')),
                  );
                  return;
                }

                setDialogState(() => isLoading = true);

                try {
                  final phaseId = phase['id'] as String?;
                  final orderIndex = phase['orderIndex'] as int? ?? 0;
                  final oldEndSession = phase['endSession'] as int? ?? 0;

                  // 기존 Firebase 문서 업데이트
                  await _firestoreService.updateCurriculumPhase(phaseId!, {
                    'name': nameController.text,
                    'purpose': descController.text,
                    'startSession': startSession,
                    'endSession': endSession,
                  });

                  // 다음 구간들의 시작 회차 자동 조정
                  if (endSession != oldEndSession) {
                    final diff = endSession - oldEndSession;
                    for (final otherPhase in _phases) {
                      final otherIndex = otherPhase['orderIndex'] as int? ?? 0;
                      if (otherIndex > orderIndex) {
                        final otherId = otherPhase['id'] as String?;
                        if (otherId != null) {
                          final otherStart = otherPhase['startSession'] as int? ?? 0;
                          final otherEnd = otherPhase['endSession'] as int? ?? 0;
                          await _firestoreService.updateCurriculumPhase(otherId, {
                            'startSession': otherStart + diff,
                            'endSession': otherEnd + diff,
                          });
                        }
                      }
                    }
                  }

                  if (!dialogContext.mounted) return;
                  Navigator.pop(dialogContext);
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('구간이 수정되었습니다')),
                  );
                  _loadCurriculumPhases();
                } catch (e) {
                  setDialogState(() => isLoading = false);
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('수정 실패: $e')),
                  );
                }
              },
              child: isLoading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('저장'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deletePhase(String phaseId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('구간 삭제'),
        content: const Text('이 구간을 삭제하시겠습니까?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('취소'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('삭제'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _firestoreService.deleteCurriculumPhase(phaseId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('구간이 삭제되었습니다')),
        );
        _loadCurriculumPhases();
      }
    }
  }
}

class _PhaseSection extends StatefulWidget {
  final Map<String, dynamic> phase;
  final int currentSession;
  final String memberId;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _PhaseSection({
    required this.phase,
    required this.currentSession,
    required this.memberId,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  State<_PhaseSection> createState() => _PhaseSectionState();
}

class _PhaseSectionState extends State<_PhaseSection> {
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

  void _showEditSessionTitleDialog(int sessionNum, String currentTitle) {
    final controller = TextEditingController(text: currentTitle);
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text('$sessionNum회차 운동 이름'),
          content: TextField(
            controller: controller,
            autofocus: true,
            enabled: !isLoading,
            decoration: InputDecoration(
              labelText: '운동 이름',
              hintText: _getDefaultTitle(sessionNum),
            ),
          ),
          actions: [
            TextButton(
              onPressed: isLoading ? null : () => Navigator.pop(dialogContext),
              child: const Text('취소'),
            ),
            ElevatedButton(
              onPressed: isLoading ? null : () async {
                final newTitle = controller.text.trim();
                if (newTitle.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('운동 이름을 입력해주세요')),
                  );
                  return;
                }

                setDialogState(() => isLoading = true);

                try {
                  await _firestoreService.saveSessionTitle(
                    widget.memberId,
                    sessionNum,
                    newTitle,
                  );
                  if (!dialogContext.mounted) return;
                  Navigator.pop(dialogContext);
                  if (!mounted) return;
                  setState(() {
                    _customTitles[sessionNum] = newTitle;
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('운동 이름이 수정되었습니다')),
                  );
                } catch (e) {
                  setDialogState(() => isLoading = false);
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('수정 실패: $e')),
                  );
                }
              },
              child: isLoading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('저장'),
            ),
          ],
        ),
      ),
    );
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
        // 구간 헤더
        InkWell(
          onTap: widget.onEdit,
          onLongPress: widget.onDelete,
          borderRadius: BorderRadius.circular(12),
          child: Container(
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
                      const SizedBox(height: 4),
                      Text(
                        purpose,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.edit_outlined, size: 18, color: AppColors.textTertiary),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // 회차 리스트
        ...sessions.map((sessionNum) {
          final isCurrent = sessionNum == widget.currentSession;
          final isCompleted = sessionNum < widget.currentSession;

          // 커스텀 타이틀이 있으면 사용, 없으면 기본값
          final sessionTitle = _customTitles[sessionNum] ?? _getDefaultTitle(sessionNum);

          return InkWell(
            onTap: () {
              context.push(AppRoutes.trainerMemberSessionPath(widget.memberId, sessionNum));
            },
            onLongPress: () => _showEditSessionTitleDialog(sessionNum, sessionTitle),
            child: Padding(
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
                            '$sessionNum회차 · $sessionTitle',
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
                  // 수정 아이콘 추가
                  IconButton(
                    icon: const Icon(Icons.edit, size: 16, color: AppColors.textTertiary),
                    onPressed: () => _showEditSessionTitleDialog(sessionNum, sessionTitle),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                  ),
                  const Icon(Icons.chevron_right, color: AppColors.textTertiary, size: 20),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 24),
      ],
    );
  }
}
