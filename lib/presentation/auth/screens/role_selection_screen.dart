import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/models/enums.dart';
import '../../../providers/auth/auth_provider.dart';
import '../../router/app_routes.dart';

class RoleSelectionScreen extends ConsumerWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 60),
              const Text(
                '어떤 역할로 사용하시나요?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 48),

              // Trainer Card
              _RoleCard(
                icon: Icons.school,
                title: 'PT 트레이너',
                description: '회원을 관리합니다',
                onTap: () async {
                  await ref.read(authProvider.notifier).selectRole(UserRole.trainer);
                  if (context.mounted) {
                    // 온보딩 건너뛰고 바로 홈으로 이동
                    context.go(AppRoutes.trainerHome);
                    // [백업] 기존 온보딩 이동: context.go(AppRoutes.trainerOnboarding);
                  }
                },
              ),
              const SizedBox(height: 16),

              // Member Card
              _RoleCard(
                icon: Icons.directions_run,
                title: '회원',
                description: 'PT를 받고 있습니다',
                onTap: () async {
                  await ref.read(authProvider.notifier).selectRole(UserRole.member);
                  if (context.mounted) {
                    // 온보딩 건너뛰고 바로 홈으로 이동
                    context.go(AppRoutes.memberHome);
                    // [백업] 기존 온보딩 이동: context.go(AppRoutes.memberOnboarding);
                  }
                },
              ),
              const Spacer(),

              // Warning
              const Text(
                '* 역할은 이후 변경할 수 없습니다',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textTertiary,
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  const _RoleCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 48,
              color: AppColors.primary,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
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
    );
  }
}
