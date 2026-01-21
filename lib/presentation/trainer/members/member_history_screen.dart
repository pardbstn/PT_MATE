import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';

class MemberHistoryScreen extends ConsumerWidget {
  final String memberId;

  const MemberHistoryScreen({super.key, required this.memberId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 임시 데이터
    final history = [
      _SessionHistory(sessionNumber: 3, date: '2025.01.08', title: '등 운동', attended: true),
      _SessionHistory(sessionNumber: 2, date: '2025.01.06', title: '가슴 운동', attended: true),
      _SessionHistory(sessionNumber: 1, date: '2025.01.03', title: '등 운동', attended: true),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('수업 이력'),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: history.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final item = history[index];
          return _HistoryCard(history: item);
        },
      ),
    );
  }
}

class _SessionHistory {
  final int sessionNumber;
  final String date;
  final String title;
  final bool attended;

  _SessionHistory({
    required this.sessionNumber,
    required this.date,
    required this.title,
    required this.attended,
  });
}

class _HistoryCard extends StatelessWidget {
  final _SessionHistory history;

  const _HistoryCard({required this.history});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: history.attended
                  ? AppColors.success.withValues(alpha: 0.1)
                  : AppColors.error.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '${history.sessionNumber}',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: history.attended ? AppColors.success : AppColors.error,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${history.sessionNumber}회차 · ${history.title}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  history.date,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: history.attended
                  ? AppColors.success.withValues(alpha: 0.1)
                  : AppColors.error.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              history.attended ? '출석' : '결석',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: history.attended ? AppColors.success : AppColors.error,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
