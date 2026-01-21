import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/models/enums.dart';
import '../../../providers/auth/auth_provider.dart';
import '../../router/app_routes.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    debugPrint('🚀 SplashScreen: _checkAuth started');

    try {
      await ref.read(authProvider.notifier).checkAuthStatus();
    } catch (e) {
      debugPrint('🚀 SplashScreen: checkAuthStatus error: $e');
    }

    debugPrint('🚀 SplashScreen: checkAuthStatus completed');

    if (!mounted) {
      debugPrint('🚀 SplashScreen: not mounted, returning');
      return;
    }

    final authState = ref.read(authProvider);
    debugPrint('🚀 SplashScreen: authState.status = ${authState.status}');

    // Firebase Auth 로그인 체크
    if (authState.status == AuthStatus.authenticated) {
      final user = authState.user;
      debugPrint('🚀 SplashScreen: user role = ${user?.role}');
      if (user?.role == UserRole.trainer) {
        debugPrint('🚀 SplashScreen: navigating to trainerHome');
        context.go(AppRoutes.trainerHome);
      } else if (user?.role == UserRole.member) {
        debugPrint('🚀 SplashScreen: navigating to memberHome');
        context.go(AppRoutes.memberHome);
      } else {
        debugPrint('🚀 SplashScreen: navigating to roleSelection');
        context.go(AppRoutes.roleSelection);
      }
    } else {
      debugPrint('🚀 SplashScreen: navigating to login');
      context.go(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.fitness_center,
                size: 40,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'PTmate',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 48),
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
