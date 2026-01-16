import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/models/verification.dart';
import '../../../data/models/enums.dart';
import '../../../providers/auth/auth_provider.dart';
import '../../../providers/verification/verification_provider.dart';

class VerificationHistoryScreen extends ConsumerStatefulWidget {
  const VerificationHistoryScreen({super.key});

  @override
  ConsumerState<VerificationHistoryScreen> createState() =>
      _VerificationHistoryScreenState();
}

class _VerificationHistoryScreenState
    extends ConsumerState<VerificationHistoryScreen>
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

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('인증 기록'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: '식단'),
            Tab(text: '운동'),
          ],
        ),
      ),
      body: user == null
          ? const Center(child: Text('로그인이 필요합니다'))
          : TabBarView(
              controller: _tabController,
              children: [
                _MealHistoryTab(memberId: user.id),
                _ExerciseHistoryTab(memberId: user.id),
              ],
            ),
    );
  }
}

class _MealHistoryTab extends ConsumerWidget {
  final String memberId;

  const _MealHistoryTab({required this.memberId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final verificationsAsync = ref.watch(verificationNotifierProvider(memberId));

    return verificationsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('오류: $e')),
      data: (verifications) {
        final mealVerifications = verifications
            .where((v) => v.type == VerificationType.meal)
            .toList();

        if (mealVerifications.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.restaurant_outlined,
                    size: 40,
                    color: AppColors.success,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  '아직 기록된 식단이 없어요',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  '오늘 먹은 음식을 사진으로 기록해보세요!\n트레이너가 피드백을 남겨드려요 🍽️',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(verificationNotifierProvider(memberId));
          },
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: mealVerifications.length,
            itemBuilder: (context, index) {
              final verification = mealVerifications[index];
              return _MealRecordCard(verification: verification);
            },
          ),
        );
      },
    );
  }
}

class _MealRecordCard extends StatelessWidget {
  final Verification verification;

  const _MealRecordCard({required this.verification});

  String get _mealTypeText {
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

  String get _dateText {
    final date = verification.createdAt;
    return '${date.year}.${date.month.toString().padLeft(2, '0')}.${date.day.toString().padLeft(2, '0')}';
  }

  String get _timeText {
    final date = verification.createdAt;
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  bool get _isLocalFile => verification.imageUrl.startsWith('/');

  bool get _isNetworkUrl =>
      verification.imageUrl.startsWith('http://') ||
      verification.imageUrl.startsWith('https://');

  bool get _fileExists {
    if (!_isLocalFile) return false;
    return File(verification.imageUrl).existsSync();
  }

  Widget _buildImage({required double height, BoxFit fit = BoxFit.cover}) {
    if (verification.imageUrl.isEmpty) {
      return const Icon(
        Icons.restaurant,
        size: 80,
        color: AppColors.textTertiary,
      );
    }

    // 네트워크 URL인 경우 (Firebase Storage)
    if (_isNetworkUrl) {
      return Image.network(
        verification.imageUrl,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => const Icon(
          Icons.restaurant,
          size: 80,
          color: AppColors.textTertiary,
        ),
      );
    }

    // 로컬 파일인 경우
    if (_isLocalFile && _fileExists) {
      final file = File(verification.imageUrl);
      return Image.file(
        file,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => const Icon(
          Icons.restaurant,
          size: 80,
          color: AppColors.textTertiary,
        ),
      );
    }

    // 파일이 없거나 로컬 파일이 아닌 경우
    return const Icon(
      Icons.restaurant,
      size: 80,
      color: AppColors.textTertiary,
    );
  }

  void _showImageDetail(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.7,
              ),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(16)),
                    child: Container(
                      height: 300,
                      width: double.infinity,
                      color: AppColors.border,
                      child: _buildImage(height: 300),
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
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                _mealTypeText,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '$_dateText $_timeText',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textTertiary,
                              ),
                            ),
                          ],
                        ),
                        if (verification.trainerComment != null &&
                            verification.trainerComment!.isNotEmpty) ...[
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
                                const Icon(Icons.chat_bubble_outline,
                                    size: 16, color: AppColors.primary),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    verification.trainerComment!,
                                    style: const TextStyle(
                                        fontSize: 13,
                                        color: AppColors.textSecondary),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('닫기', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasFeedback = verification.trainerComment != null &&
        verification.trainerComment!.isNotEmpty;

    return InkWell(
      onTap: () => _showImageDetail(context),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(12)),
              child: Container(
                height: 120,
                width: double.infinity,
                color: AppColors.border,
                child: Stack(
                  children: [
                    if (verification.imageUrl.isNotEmpty && _isNetworkUrl)
                      Positioned.fill(
                        child: Image.network(
                          verification.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const Center(
                            child: Icon(
                              Icons.restaurant,
                              size: 40,
                              color: AppColors.textTertiary,
                            ),
                          ),
                        ),
                      )
                    else if (verification.imageUrl.isNotEmpty && _isLocalFile && _fileExists)
                      Positioned.fill(
                        child: Image.file(
                          File(verification.imageUrl),
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const Center(
                            child: Icon(
                              Icons.restaurant,
                              size: 40,
                              color: AppColors.textTertiary,
                            ),
                          ),
                        ),
                      )
                    else
                      const Center(
                        child: Icon(
                          Icons.restaurant,
                          size: 40,
                          color: AppColors.textTertiary,
                        ),
                      ),
                    Positioned(
                      right: 8,
                      bottom: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.zoom_in, size: 14, color: Colors.white),
                            SizedBox(width: 4),
                            Text(
                              '터치하여 확대',
                              style:
                                  TextStyle(fontSize: 10, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      _mealTypeText,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '$_dateText $_timeText',
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textTertiary),
                  ),
                  const Spacer(),
                  if (hasFeedback)
                    const Icon(Icons.check_circle,
                        size: 16, color: AppColors.success)
                  else
                    const Icon(Icons.access_time,
                        size: 16, color: AppColors.textTertiary),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExerciseHistoryTab extends ConsumerWidget {
  final String memberId;

  const _ExerciseHistoryTab({required this.memberId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final verificationsAsync =
        ref.watch(verificationNotifierProvider(memberId));

    return verificationsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('오류: $e')),
      data: (verifications) {
        final exerciseVerifications = verifications
            .where((v) => v.type == VerificationType.exercise)
            .toList();

        if (exerciseVerifications.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.fitness_center_outlined,
                    size: 40,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  '아직 기록된 운동이 없어요',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  '오늘 운동한 사진을 인증해보세요!\n꾸준한 기록이 성장의 시작이에요 💪',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(verificationNotifierProvider(memberId));
          },
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: exerciseVerifications.length,
            itemBuilder: (context, index) {
              final verification = exerciseVerifications[index];
              return _ExerciseRecordCard(verification: verification);
            },
          ),
        );
      },
    );
  }
}

class _ExerciseRecordCard extends StatelessWidget {
  final Verification verification;

  const _ExerciseRecordCard({required this.verification});

  String get _dateText {
    final date = verification.createdAt;
    return '${date.year}.${date.month.toString().padLeft(2, '0')}.${date.day.toString().padLeft(2, '0')}';
  }

  String get _timeText {
    final date = verification.createdAt;
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  bool get _isVideo {
    final url = verification.imageUrl.toLowerCase();
    return url.contains('.mp4') || url.contains('.mov');
  }

  bool get _isLocalFile => verification.imageUrl.startsWith('/');

  bool get _isNetworkUrl =>
      verification.imageUrl.startsWith('http://') ||
      verification.imageUrl.startsWith('https://');

  bool get _fileExists {
    if (!_isLocalFile) return false;
    return File(verification.imageUrl).existsSync();
  }

  Widget _buildMedia({required double height}) {
    if (verification.imageUrl.isEmpty) {
      return const Icon(
        Icons.fitness_center,
        size: 80,
        color: AppColors.textTertiary,
      );
    }

    if (_isVideo) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.play_circle_outline,
              size: 80,
              color: AppColors.textTertiary,
            ),
            const SizedBox(height: 8),
            const Text(
              '영상 재생',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      );
    }

    // 네트워크 URL인 경우 (Firebase Storage)
    if (_isNetworkUrl) {
      return Image.network(
        verification.imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => const Icon(
          Icons.fitness_center,
          size: 80,
          color: AppColors.textTertiary,
        ),
      );
    }

    // 로컬 파일인 경우
    if (_isLocalFile && _fileExists) {
      return Image.file(
        File(verification.imageUrl),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => const Icon(
          Icons.fitness_center,
          size: 80,
          color: AppColors.textTertiary,
        ),
      );
    }

    return const Icon(
      Icons.fitness_center,
      size: 80,
      color: AppColors.textTertiary,
    );
  }

  void _showMediaDetail(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.7,
              ),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(16)),
                    child: Container(
                      height: 300,
                      width: double.infinity,
                      color: AppColors.border,
                      child: _buildMedia(height: 300),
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
                              '$_dateText $_timeText',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textTertiary,
                              ),
                            ),
                          ],
                        ),
                        if (verification.trainerComment != null &&
                            verification.trainerComment!.isNotEmpty) ...[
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
                                const Icon(Icons.chat_bubble_outline,
                                    size: 16, color: AppColors.primary),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    verification.trainerComment!,
                                    style: const TextStyle(
                                        fontSize: 13,
                                        color: AppColors.textSecondary),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('닫기', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasFeedback = verification.trainerComment != null &&
        verification.trainerComment!.isNotEmpty;

    return InkWell(
      onTap: () => _showMediaDetail(context),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(12)),
              child: Container(
                height: 120,
                width: double.infinity,
                color: AppColors.border,
                child: Stack(
                  children: [
                    if (verification.imageUrl.isNotEmpty && _isNetworkUrl && !_isVideo)
                      Positioned.fill(
                        child: Image.network(
                          verification.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Center(
                            child: Icon(
                              _isVideo
                                  ? Icons.play_circle_outline
                                  : Icons.image,
                              size: 40,
                              color: AppColors.textTertiary,
                            ),
                          ),
                        ),
                      )
                    else if (verification.imageUrl.isNotEmpty &&
                        _isLocalFile &&
                        _fileExists &&
                        !_isVideo)
                      Positioned.fill(
                        child: Image.file(
                          File(verification.imageUrl),
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Center(
                            child: Icon(
                              _isVideo
                                  ? Icons.play_circle_outline
                                  : Icons.image,
                              size: 40,
                              color: AppColors.textTertiary,
                            ),
                          ),
                        ),
                      )
                    else
                      Center(
                        child: Icon(
                          _isVideo ? Icons.play_circle_outline : Icons.image,
                          size: 40,
                          color: AppColors.textTertiary,
                        ),
                      ),
                    Positioned(
                      left: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color:
                              _isVideo ? AppColors.primary : AppColors.success,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _isVideo ? Icons.videocam : Icons.photo_camera,
                              size: 12,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _isVideo ? '영상' : '사진',
                              style: const TextStyle(
                                  fontSize: 10, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      right: 8,
                      bottom: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.zoom_in, size: 14, color: Colors.white),
                            SizedBox(width: 4),
                            Text(
                              '터치하여 확대',
                              style:
                                  TextStyle(fontSize: 10, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '운동 인증',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$_dateText $_timeText',
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.textTertiary),
                        ),
                      ],
                    ),
                  ),
                  if (hasFeedback)
                    const Icon(Icons.check_circle,
                        size: 16, color: AppColors.success)
                  else
                    const Icon(Icons.access_time,
                        size: 16, color: AppColors.textTertiary),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
