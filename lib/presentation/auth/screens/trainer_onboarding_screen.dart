import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../router/app_routes.dart';

class TrainerOnboardingScreen extends ConsumerStatefulWidget {
  const TrainerOnboardingScreen({super.key});

  @override
  ConsumerState<TrainerOnboardingScreen> createState() => _TrainerOnboardingScreenState();
}

class _TrainerOnboardingScreenState extends ConsumerState<TrainerOnboardingScreen> {
  final _gymController = TextEditingController();

  @override
  void dispose() {
    _gymController.dispose();
    super.dispose();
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
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                '기본 정보를 입력해주세요',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 32),

              // Gym Name Field
              TextFormField(
                controller: _gymController,
                decoration: const InputDecoration(
                  labelText: '소속 헬스장 (선택)',
                  hintText: '헬스장 이름을 입력해주세요',
                ),
              ),
              const Spacer(),

              // Start Button
              ElevatedButton(
                onPressed: () {
                  context.go(AppRoutes.trainerHome);
                },
                child: const Text('시작하기'),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
