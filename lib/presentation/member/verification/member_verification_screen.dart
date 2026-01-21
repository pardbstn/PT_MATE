import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../router/app_routes.dart';

class MemberVerificationScreen extends ConsumerWidget {
  const MemberVerificationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('기록'),
        automaticallyImplyLeading: false,
        actions: [
          TextButton(
            onPressed: () {
              context.push(AppRoutes.memberVerificationHistory);
            },
            child: const Text('기록'),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 식단 기록
            _VerificationCard(
              icon: Icons.restaurant,
              title: '식단 기록',
              description: '오늘 먹은 음식을 기록해요',
              color: AppColors.success,
              onTap: () {
                context.push(AppRoutes.memberMealCamera);
              },
            ),
            const SizedBox(height: 12),

            // 운동 인증
            _VerificationCard(
              icon: Icons.fitness_center,
              title: '운동 인증',
              description: '오늘 운동한 사진/영상을 올려요',
              color: AppColors.primary,
              onTap: () {
                context.push(AppRoutes.memberExerciseCamera);
              },
            ),
            const SizedBox(height: 12),

            // 피드백 요청
            _VerificationCard(
              icon: Icons.chat_bubble_outline,
              title: '피드백 요청',
              description: '트레이너에게 자세 피드백을 요청해요',
              color: AppColors.warning,
              onTap: () {
                context.push(AppRoutes.memberFeedbackRequest);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _VerificationCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color color;
  final VoidCallback onTap;

  const _VerificationCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                size: 28,
                color: color,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: color,
            ),
          ],
        ),
      ),
    );
  }
}
