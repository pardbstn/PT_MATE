import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../providers/curriculum/curriculum_provider.dart';

class AddExerciseScreen extends ConsumerStatefulWidget {
  final String memberId;
  final int sessionNumber;

  const AddExerciseScreen({
    super.key,
    required this.memberId,
    required this.sessionNumber,
  });

  @override
  ConsumerState<AddExerciseScreen> createState() => _AddExerciseScreenState();
}

class _AddExerciseScreenState extends ConsumerState<AddExerciseScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  // 임시 데이터
  final _recentExercises = ['랫풀다운', '데드리프트', '벤치프레스'];
  final _exercisesByCategory = {
    '등': ['랫풀다운', '데드리프트', '시티드 로우', '바벨 로우', '풀업'],
    '가슴': ['벤치프레스', '인클라인 프레스', '덤벨 플라이', '케이블 크로스오버'],
    '하체': ['스쿼트', '레그프레스', '레그컬', '레그익스텐션', '런지'],
    '어깨': ['숄더프레스', '사이드레터럴레이즈', '프론트레이즈', '페이스풀'],
    '팔': ['바벨컬', '트라이셉스 푸시다운', '해머컬', '스컬크러셔'],
  };

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _selectExercise(String name) {
    // 운동 선택 후 추가 정보 입력
    _showExerciseDetailDialog(name);
  }

  void _showExerciseDetailDialog(String name) {
    final weightController = TextEditingController(text: '20');
    final repsController = TextEditingController(text: '10');
    final setsController = TextEditingController(text: '3');
    final memoController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(name),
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
                  labelText: '메모 (선택)',
                  hintText: '폼 주의사항 등',
                ),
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
            onPressed: () {
              // 운동 추가
              final exercise = Exercise(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                name: name,
                weight: double.tryParse(weightController.text) ?? 20,
                reps: int.tryParse(repsController.text) ?? 10,
                sets: int.tryParse(setsController.text) ?? 3,
                memo: memoController.text.isEmpty ? null : memoController.text,
              );
              ref.read(curriculumProvider.notifier).addExercise(
                widget.memberId,
                widget.sessionNumber,
                exercise,
              );
              Navigator.pop(context);
              context.pop(); // 운동 추가 화면도 닫기
              ScaffoldMessenger.of(this.context).showSnackBar(
                SnackBar(content: Text('$name이(가) 추가되었습니다')),
              );
            },
            child: const Text('추가'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('운동 추가'),
      ),
      body: Column(
        children: [
          // 검색바
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: InputDecoration(
                hintText: '운동 검색',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
              ),
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 최근 사용
                  if (_searchQuery.isEmpty) ...[
                    const Text(
                      '최근 사용',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _recentExercises.map((name) {
                        return ActionChip(
                          label: Text(name),
                          onPressed: () => _selectExercise(name),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                    const Divider(),
                    const SizedBox(height: 16),
                  ],

                  // 카테고리별 운동
                  ..._exercisesByCategory.entries.map((entry) {
                    final filteredExercises = entry.value.where((e) =>
                        e.toLowerCase().contains(_searchQuery.toLowerCase())).toList();

                    if (_searchQuery.isNotEmpty && filteredExercises.isEmpty) {
                      return const SizedBox.shrink();
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entry.key,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...(_searchQuery.isEmpty ? entry.value : filteredExercises).map((name) {
                          return ListTile(
                            title: Text(name),
                            trailing: const Icon(Icons.add, color: AppColors.primary),
                            onTap: () => _selectExercise(name),
                            contentPadding: EdgeInsets.zero,
                          );
                        }),
                        const SizedBox(height: 16),
                      ],
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
