import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/models/verification.dart';
import '../../../data/models/enums.dart';
import '../../../data/repositories/verification_repository.dart';
import '../../../providers/auth/auth_provider.dart';
import '../../../providers/verification/verification_provider.dart';
import '../../../providers/members/members_provider.dart';
import '../../../providers/notification/notification_provider.dart';

class VerificationFeedScreen extends ConsumerStatefulWidget {
  final String? memberId;

  const VerificationFeedScreen({super.key, this.memberId});

  @override
  ConsumerState<VerificationFeedScreen> createState() => _VerificationFeedScreenState();
}

class _VerificationFeedScreenState extends ConsumerState<VerificationFeedScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _deleteAllVerifications(BuildContext context) async {
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('모든 인증 기록 삭제'),
        content: const Text('모든 인증 기록(더미 데이터 포함)을 삭제하시겠습니까?\n이 작업은 되돌릴 수 없습니다.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('취소'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('삭제'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        final repository = VerificationRepositoryImpl();
        final count = await repository.deleteAllVerifications();

        if (mounted) {
          scaffoldMessenger.showSnackBar(
            SnackBar(content: Text('$count개의 인증 기록이 삭제되었습니다')),
          );
          // 데이터 새로고침
          final user = ref.read(currentUserProvider);
          if (user != null) {
            ref.read(trainerVerificationNotifierProvider(user.id).notifier).loadVerifications();
          }
        }
      } catch (e) {
        if (mounted) {
          scaffoldMessenger.showSnackBar(
            SnackBar(content: Text('삭제 실패: $e'), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final trainerId = user?.id ?? '';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('인증 피드'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: () => _deleteAllVerifications(context),
            tooltip: '모든 인증 삭제',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: '식단'),
            Tab(text: '운동'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _MealFeedTab(trainerId: trainerId, memberId: widget.memberId),
          _ExerciseFeedTab(trainerId: trainerId, memberId: widget.memberId),
        ],
      ),
    );
  }
}

class _MealFeedTab extends ConsumerWidget {
  final String trainerId;
  final String? memberId;

  const _MealFeedTab({required this.trainerId, this.memberId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 회원 목록에서 연결된 회원들의 userId 추출
    final members = ref.watch(membersProvider);
    final memberUserIds = members
        .where((m) => m.userId != null && m.userId!.isNotEmpty)
        .map((m) => m.userId!)
        .toList();

    // 실시간 스트림 사용
    final verificationsAsync = ref.watch(trainerVerificationsStreamProvider(memberUserIds));
    final repository = ref.watch(verificationRepositoryProvider);

    return verificationsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('오류가 발생했습니다: $error'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => ref.invalidate(trainerVerificationsStreamProvider(memberUserIds)),
              child: const Text('다시 시도'),
            ),
          ],
        ),
      ),
      data: (verifications) {
        var meals = verifications.where((v) => v.type == VerificationType.meal).toList();
        if (memberId != null) {
          meals = meals.where((v) => v.memberId == memberId).toList();
        }

        if (meals.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.restaurant, size: 64, color: AppColors.textTertiary),
                SizedBox(height: 16),
                Text(
                  '아직 식단 인증이 없습니다',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(trainerVerificationsStreamProvider(memberUserIds)),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: meals.length,
            itemBuilder: (context, index) {
              final meal = meals[index];
              return _MealCard(
                verification: meal,
                onAddComment: (comment) async {
                  await repository.addTrainerComment(meal.id, comment);
                },
                onSendNotification: (memberId, comment) async {
                  final user = ref.read(currentUserProvider);
                  final trainerName = user?.name ?? '트레이너';
                  await ref.read(notificationNotifierProvider.notifier).sendCommentNotification(
                    memberId: memberId,
                    trainerName: trainerName,
                    comment: comment,
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}

class _MealCard extends ConsumerWidget {
  final Verification verification;
  final Function(String) onAddComment;
  final Future<void> Function(String memberId, String comment)? onSendNotification;

  const _MealCard({
    required this.verification,
    required this.onAddComment,
    this.onSendNotification,
  });

  String get _mealTypeLabel {
    switch (verification.mealType) {
      case MealType.breakfast:
        return '아침';
      case MealType.lunch:
        return '점심';
      case MealType.dinner:
        return '저녁';
      case MealType.snack:
        return '간식';
      default:
        return '식단';
    }
  }

  bool get _isLocalFile => verification.imageUrl.startsWith('/');
  bool get _isNetworkUrl => verification.imageUrl.startsWith('http');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final members = ref.watch(membersProvider);
    final member = members.where((m) => m.id == verification.memberId).firstOrNull;
    final memberName = member?.name ?? '회원';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 회원 정보 헤더
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                  child: Text(
                    memberName.isNotEmpty ? memberName[0] : '?',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  memberName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                if (!verification.isChecked)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      'NEW',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: Colors.orange,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          // 식단 이미지
          GestureDetector(
            onTap: () => _showImageDialog(context),
            child: Container(
              height: 200,
              width: double.infinity,
              color: AppColors.border,
              child: _buildImage(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        _mealTypeLabel,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      DateFormat('yyyy.MM.dd HH:mm').format(verification.createdAt),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
                if (verification.trainerComment != null && verification.trainerComment!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.comment,
                          size: 16,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            verification.trainerComment!,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _showFeedbackDialog(context),
                      icon: const Icon(Icons.edit, size: 18),
                      label: const Text('피드백 작성'),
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

  Widget _buildImage() {
    if (verification.imageUrl.isEmpty) {
      return const Center(
        child: Icon(Icons.restaurant, size: 48, color: AppColors.textTertiary),
      );
    }

    if (kIsWeb || _isNetworkUrl) {
      return Image.network(
        verification.imageUrl,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return const Center(child: CircularProgressIndicator());
        },
        errorBuilder: (context, error, stackTrace) => const Center(
          child: Icon(Icons.restaurant, size: 48, color: AppColors.textTertiary),
        ),
      );
    }

    if (!kIsWeb && _isLocalFile) {
      return Image.file(
        File(verification.imageUrl),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => const Center(
          child: Icon(Icons.restaurant, size: 48, color: AppColors.textTertiary),
        ),
      );
    }

    return const Center(
      child: Icon(Icons.restaurant, size: 48, color: AppColors.textTertiary),
    );
  }

  void _showImageDialog(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              '$_mealTypeLabel - ${DateFormat('yyyy.MM.dd HH:mm').format(verification.createdAt)}',
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
          ),
          extendBodyBehindAppBar: true,
          body: Center(
            child: InteractiveViewer(
              minScale: 0.5,
              maxScale: 4.0,
              child: _buildFullScreenImage(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFullScreenImage() {
    if (verification.imageUrl.isEmpty) {
      return const Icon(Icons.restaurant, size: 64, color: Colors.white54);
    }

    if (kIsWeb || _isNetworkUrl) {
      return Image.network(
        verification.imageUrl,
        fit: BoxFit.contain,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return const Center(
            child: CircularProgressIndicator(color: Colors.white),
          );
        },
        errorBuilder: (context, error, stackTrace) => const Icon(
          Icons.error,
          size: 64,
          color: Colors.white54,
        ),
      );
    }

    if (!kIsWeb && _isLocalFile) {
      return Image.file(
        File(verification.imageUrl),
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => const Icon(
          Icons.error,
          size: 64,
          color: Colors.white54,
        ),
      );
    }

    return const Icon(Icons.restaurant, size: 64, color: Colors.white54);
  }

  void _showFeedbackDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('피드백 작성'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: '피드백을 입력하세요',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('취소'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                final comment = controller.text.trim();
                onAddComment(comment);
                // Send notification to member
                onSendNotification?.call(verification.memberId, comment);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('피드백이 저장되었습니다')),
                );
              }
            },
            child: const Text('저장'),
          ),
        ],
      ),
    );
  }
}

class _ExerciseFeedTab extends ConsumerWidget {
  final String trainerId;
  final String? memberId;

  const _ExerciseFeedTab({required this.trainerId, this.memberId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 회원 목록에서 연결된 회원들의 userId 추출
    final members = ref.watch(membersProvider);
    final memberUserIds = members
        .where((m) => m.userId != null && m.userId!.isNotEmpty)
        .map((m) => m.userId!)
        .toList();

    // 실시간 스트림 사용
    final verificationsAsync = ref.watch(trainerVerificationsStreamProvider(memberUserIds));
    final repository = ref.watch(verificationRepositoryProvider);

    return verificationsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('오류가 발생했습니다: $error'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => ref.invalidate(trainerVerificationsStreamProvider(memberUserIds)),
              child: const Text('다시 시도'),
            ),
          ],
        ),
      ),
      data: (verifications) {
        var exercises = verifications.where((v) => v.type == VerificationType.exercise).toList();
        if (memberId != null) {
          exercises = exercises.where((v) => v.memberId == memberId).toList();
        }

        if (exercises.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.fitness_center, size: 64, color: AppColors.textTertiary),
                SizedBox(height: 16),
                Text(
                  '아직 운동 인증이 없습니다',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(trainerVerificationsStreamProvider(memberUserIds)),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: exercises.length,
            itemBuilder: (context, index) {
              final exercise = exercises[index];
              return _ExerciseCard(
                verification: exercise,
                onAddComment: (comment) async {
                  await repository.addTrainerComment(exercise.id, comment);
                },
                onSendNotification: (memberId, comment) async {
                  final user = ref.read(currentUserProvider);
                  final trainerName = user?.name ?? '트레이너';
                  await ref.read(notificationNotifierProvider.notifier).sendCommentNotification(
                    memberId: memberId,
                    trainerName: trainerName,
                    comment: comment,
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}

class _ExerciseCard extends ConsumerWidget {
  final Verification verification;
  final Function(String) onAddComment;
  final Future<void> Function(String memberId, String comment)? onSendNotification;

  const _ExerciseCard({
    required this.verification,
    required this.onAddComment,
    this.onSendNotification,
  });

  bool get _isLocalFile => verification.imageUrl.startsWith('/');
  bool get _isNetworkUrl => verification.imageUrl.startsWith('http');
  bool get _isVideo {
    final path = verification.imageUrl.toLowerCase();
    return path.endsWith('.mp4') || path.endsWith('.mov');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final members = ref.watch(membersProvider);
    final member = members.where((m) => m.id == verification.memberId).firstOrNull;
    final memberName = member?.name ?? '회원';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 회원 정보 헤더
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                  child: Text(
                    memberName.isNotEmpty ? memberName[0] : '?',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  memberName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                if (!verification.isChecked)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      'NEW',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: Colors.orange,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          // 운동 인증 이미지
          GestureDetector(
            onTap: () => _showImageDialog(context),
            child: Container(
              height: 200,
              width: double.infinity,
              color: AppColors.border,
              child: Stack(
                children: [
                  Positioned.fill(child: _buildImage()),
                  if (_isVideo)
                    const Center(
                      child: CircleAvatar(
                        radius: 24,
                        backgroundColor: Colors.black54,
                        child: Icon(Icons.play_arrow, color: Colors.white, size: 32),
                      ),
                    ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        _isVideo ? '영상' : '사진',
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      '운동 인증',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      DateFormat('yyyy.MM.dd HH:mm').format(verification.createdAt),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
                if (verification.trainerComment != null && verification.trainerComment!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.comment,
                          size: 16,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            verification.trainerComment!,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _showFeedbackDialog(context),
                      icon: const Icon(Icons.edit, size: 18),
                      label: const Text('피드백 작성'),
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

  Widget _buildImage() {
    if (verification.imageUrl.isEmpty) {
      return const Center(
        child: Icon(Icons.fitness_center, size: 48, color: AppColors.textTertiary),
      );
    }

    if (kIsWeb || _isNetworkUrl) {
      return Image.network(
        verification.imageUrl,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return const Center(child: CircularProgressIndicator());
        },
        errorBuilder: (context, error, stackTrace) => const Center(
          child: Icon(Icons.fitness_center, size: 48, color: AppColors.textTertiary),
        ),
      );
    }

    if (!kIsWeb && _isLocalFile) {
      return Image.file(
        File(verification.imageUrl),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => const Center(
          child: Icon(Icons.fitness_center, size: 48, color: AppColors.textTertiary),
        ),
      );
    }

    return const Center(
      child: Icon(Icons.fitness_center, size: 48, color: AppColors.textTertiary),
    );
  }

  void _showImageDialog(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              '운동 인증 - ${DateFormat('yyyy.MM.dd HH:mm').format(verification.createdAt)}',
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
          ),
          extendBodyBehindAppBar: true,
          body: Center(
            child: InteractiveViewer(
              minScale: 0.5,
              maxScale: 4.0,
              child: _buildFullScreenImage(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFullScreenImage() {
    if (verification.imageUrl.isEmpty) {
      return const Icon(Icons.fitness_center, size: 64, color: Colors.white54);
    }

    if (_isVideo) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.videocam, size: 64, color: Colors.white54),
            SizedBox(height: 8),
            Text('영상 재생은 추후 지원 예정', style: TextStyle(color: Colors.white54)),
          ],
        ),
      );
    }

    if (kIsWeb || _isNetworkUrl) {
      return Image.network(
        verification.imageUrl,
        fit: BoxFit.contain,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return const Center(
            child: CircularProgressIndicator(color: Colors.white),
          );
        },
        errorBuilder: (context, error, stackTrace) => const Icon(
          Icons.error,
          size: 64,
          color: Colors.white54,
        ),
      );
    }

    if (!kIsWeb && _isLocalFile) {
      return Image.file(
        File(verification.imageUrl),
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => const Icon(
          Icons.error,
          size: 64,
          color: Colors.white54,
        ),
      );
    }

    return const Icon(Icons.fitness_center, size: 64, color: Colors.white54);
  }

  void _showFeedbackDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('피드백 작성'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: '피드백을 입력하세요',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('취소'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                final comment = controller.text.trim();
                onAddComment(comment);
                // Send notification to member
                onSendNotification?.call(verification.memberId, comment);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('피드백이 저장되었습니다')),
                );
              }
            },
            child: const Text('저장'),
          ),
        ],
      ),
    );
  }
}
