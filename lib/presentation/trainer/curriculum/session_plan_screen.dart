import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../providers/curriculum/curriculum_provider.dart';
import '../../router/app_routes.dart';

class SessionPlanScreen extends ConsumerStatefulWidget {
  final String memberId;
  final int sessionNumber;

  const SessionPlanScreen({
    super.key,
    required this.memberId,
    required this.sessionNumber,
  });

  @override
  ConsumerState<SessionPlanScreen> createState() => _SessionPlanScreenState();
}

class _SessionPlanScreenState extends ConsumerState<SessionPlanScreen> {
  bool _isEditMode = false;

  void _toggleEditMode() {
    setState(() {
      _isEditMode = !_isEditMode;
    });
  }

  void _deleteExercise(int index) {
    ref.read(curriculumProvider.notifier).deleteExercise(
      widget.memberId,
      widget.sessionNumber,
      index,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('운동이 삭제되었습니다')),
    );
  }

  void _reorderExercise(int oldIndex, int newIndex) {
    ref.read(curriculumProvider.notifier).reorderExercises(
      widget.memberId,
      widget.sessionNumber,
      oldIndex,
      newIndex,
    );
  }

  void _updateExercise(int index, Exercise updated) {
    ref.read(curriculumProvider.notifier).updateExercise(
      widget.memberId,
      widget.sessionNumber,
      index,
      updated,
    );
  }

  @override
  Widget build(BuildContext context) {
    final sessionPlan = ref.watch(sessionPlanProvider((widget.memberId, widget.sessionNumber)));
    final exercises = sessionPlan?.exercises ?? [];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: Text('${widget.sessionNumber}회차 · ${sessionPlan?.title ?? '운동'}'),
        actions: [
          TextButton(
            onPressed: _toggleEditMode,
            child: Text(
              _isEditMode ? '완료' : '편집',
              style: TextStyle(
                color: _isEditMode ? AppColors.success : AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // 헤더
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            color: AppColors.surface,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sessionPlan?.phase ?? '기본 단계',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '목적: ${sessionPlan?.purpose ?? '운동 목표'}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          if (_isEditMode)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              color: AppColors.primary.withValues(alpha: 0.1),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, size: 18, color: AppColors.primary),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '드래그하여 순서 변경, 탭하여 수정, 삭제 버튼으로 삭제',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // 운동 리스트
          Expanded(
            child: exercises.isEmpty
                ? const Center(
                    child: Text(
                      '운동을 추가해주세요',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  )
                : _isEditMode
                    ? ReorderableListView.builder(
                        padding: const EdgeInsets.all(20),
                        itemCount: exercises.length,
                        onReorder: _reorderExercise,
                        itemBuilder: (context, index) {
                          final exercise = exercises[index];
                          return Padding(
                            key: ValueKey(exercise.id),
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _EditableExerciseCard(
                              index: index + 1,
                              exercise: exercise,
                              onTap: () => _showEditDialog(context, index, exercise),
                              onDelete: () => _deleteExercise(index),
                            ),
                          );
                        },
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(20),
                        itemCount: exercises.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final exercise = exercises[index];
                          return _ExerciseCard(
                            index: index + 1,
                            exercise: exercise,
                            onTap: () => _showEditDialog(context, index, exercise),
                          );
                        },
                      ),
          ),

          // 운동 추가 버튼
          Padding(
            padding: const EdgeInsets.all(20),
            child: OutlinedButton.icon(
              onPressed: () {
                context.push(AppRoutes.trainerMemberAddExercisePath(
                    widget.memberId, widget.sessionNumber));
              },
              icon: const Icon(Icons.add),
              label: const Text('운동 추가'),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(BuildContext context, int index, Exercise exercise) {
    final weightController =
        TextEditingController(text: exercise.weight.toString());
    final repsController =
        TextEditingController(text: exercise.reps.toString());
    final setsController =
        TextEditingController(text: exercise.sets.toString());
    final memoController = TextEditingController(text: exercise.memo ?? '');
    bool applyToFuture = true;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text('${exercise.name} 수정'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: weightController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: '무게',
                          suffixText: 'kg',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: repsController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: '반복',
                          suffixText: '회',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: setsController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: '세트',
                          suffixText: '세트',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: memoController,
                  decoration: const InputDecoration(
                    labelText: '메모',
                    hintText: '폼 주의사항 등',
                  ),
                ),
                const SizedBox(height: 16),
                CheckboxListTile(
                  value: applyToFuture,
                  onChanged: (v) =>
                      setDialogState(() => applyToFuture = v ?? true),
                  title: const Text('다음 회차부터 적용'),
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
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
              onPressed: () {
                final updated = Exercise(
                  id: exercise.id,
                  name: exercise.name,
                  weight: double.tryParse(weightController.text) ?? exercise.weight,
                  reps: int.tryParse(repsController.text) ?? exercise.reps,
                  sets: int.tryParse(setsController.text) ?? exercise.sets,
                  memo: memoController.text.isEmpty ? null : memoController.text,
                );
                _updateExercise(index, updated);
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(this.context).showSnackBar(
                  const SnackBar(content: Text('운동이 수정되었습니다')),
                );
              },
              child: const Text('저장'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  final int index;
  final Exercise exercise;
  final VoidCallback? onTap;

  const _ExerciseCard({
    required this.index,
    required this.exercise,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '$index. ${exercise.name}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Icon(
                  Icons.edit_outlined,
                  size: 18,
                  color: AppColors.textTertiary,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${exercise.weight}kg · ${exercise.reps}회 · ${exercise.sets}세트',
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            if (exercise.memo != null) ...[
              const SizedBox(height: 8),
              Text(
                exercise.memo!,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.primary,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _EditableExerciseCard extends StatelessWidget {
  final int index;
  final Exercise exercise;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const _EditableExerciseCard({
    required this.index,
    required this.exercise,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          // 드래그 핸들
          const Icon(
            Icons.drag_handle,
            color: AppColors.textTertiary,
          ),
          const SizedBox(width: 12),
          // 운동 정보
          Expanded(
            child: InkWell(
              onTap: onTap,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$index. ${exercise.name}',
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
                ],
              ),
            ),
          ),
          // 삭제 버튼
          IconButton(
            icon: const Icon(Icons.delete_outline, color: AppColors.error),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('운동 삭제'),
                  content: Text('${exercise.name}을(를) 삭제하시겠습니까?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('취소'),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.error,
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        onDelete?.call();
                      },
                      child: const Text('삭제'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
