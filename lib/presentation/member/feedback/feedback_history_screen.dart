import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/models/verification.dart';
import '../../../data/models/enums.dart';
import '../../../providers/auth/auth_provider.dart';
import '../../../providers/verification/verification_provider.dart';

class FeedbackHistoryScreen extends ConsumerStatefulWidget {
  const FeedbackHistoryScreen({super.key});

  @override
  ConsumerState<FeedbackHistoryScreen> createState() =>
      _FeedbackHistoryScreenState();
}

class _FeedbackHistoryScreenState extends ConsumerState<FeedbackHistoryScreen> {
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
        title: const Text('트레이너 피드백'),
      ),
      body: user == null
          ? const Center(child: Text('로그인이 필요합니다'))
          : _FeedbackListContent(memberId: user.id),
    );
  }
}

class _FeedbackListContent extends ConsumerWidget {
  final String memberId;

  const _FeedbackListContent({required this.memberId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final verificationsAsync = ref.watch(verificationNotifierProvider(memberId));

    return verificationsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('오류: $e')),
      data: (verifications) {
        // Filter only verifications with trainer comments
        final feedbackVerifications = verifications
            .where((v) =>
                v.trainerComment != null && v.trainerComment!.isNotEmpty)
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

        if (feedbackVerifications.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.chat_bubble_outline,
                  size: 64,
                  color: AppColors.textTertiary,
                ),
                const SizedBox(height: 16),
                const Text(
                  '아직 받은 피드백이 없어요',
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  '식단이나 운동을 인증하면\n트레이너가 피드백을 남겨줄 거예요',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textTertiary,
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
            itemCount: feedbackVerifications.length,
            itemBuilder: (context, index) {
              final verification = feedbackVerifications[index];
              return _FeedbackCard(verification: verification);
            },
          ),
        );
      },
    );
  }
}

class _FeedbackCard extends StatelessWidget {
  final Verification verification;

  const _FeedbackCard({required this.verification});

  String get _typeText {
    if (verification.type == VerificationType.meal) {
      switch (verification.mealType) {
        case MealType.breakfast:
          return '아침 식단';
        case MealType.lunch:
          return '점심 식단';
        case MealType.dinner:
          return '저녁 식단';
        case MealType.snack:
          return '간식';
        default:
          return '식단';
      }
    } else {
      return '운동 인증';
    }
  }

  IconData get _typeIcon {
    return verification.type == VerificationType.meal
        ? Icons.restaurant
        : Icons.fitness_center;
  }

  Color get _typeColor {
    return verification.type == VerificationType.meal
        ? AppColors.success
        : AppColors.primary;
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

  Widget _buildThumbnail() {
    if (verification.imageUrl.isEmpty) {
      return Icon(
        _typeIcon,
        size: 24,
        color: AppColors.textTertiary,
      );
    }

    if (_isNetworkUrl) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          verification.imageUrl,
          fit: BoxFit.cover,
          width: 56,
          height: 56,
          errorBuilder: (context, error, stackTrace) => Icon(
            _typeIcon,
            size: 24,
            color: AppColors.textTertiary,
          ),
        ),
      );
    }

    if (_isLocalFile && _fileExists) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.file(
          File(verification.imageUrl),
          fit: BoxFit.cover,
          width: 56,
          height: 56,
          errorBuilder: (context, error, stackTrace) => Icon(
            _typeIcon,
            size: 24,
            color: AppColors.textTertiary,
          ),
        ),
      );
    }

    return Icon(
      _typeIcon,
      size: 24,
      color: AppColors.textTertiary,
    );
  }

  Widget _buildFullImage({required double height}) {
    if (verification.imageUrl.isEmpty) {
      return Center(
        child: Icon(
          _typeIcon,
          size: 80,
          color: AppColors.textTertiary,
        ),
      );
    }

    if (_isNetworkUrl) {
      return Image.network(
        verification.imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Center(
          child: Icon(
            _typeIcon,
            size: 80,
            color: AppColors.textTertiary,
          ),
        ),
      );
    }

    if (_isLocalFile && _fileExists) {
      return Image.file(
        File(verification.imageUrl),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Center(
          child: Icon(
            _typeIcon,
            size: 80,
            color: AppColors.textTertiary,
          ),
        ),
      );
    }

    return Center(
      child: Icon(
        _typeIcon,
        size: 80,
        color: AppColors.textTertiary,
      ),
    );
  }

  void _showDetailDialog(BuildContext context) {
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
                  // Image
                  ClipRRect(
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(16)),
                    child: Container(
                      height: 280,
                      width: double.infinity,
                      color: AppColors.border,
                      child: _buildFullImage(height: 280),
                    ),
                  ),
                  // Content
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
                                color: _typeColor.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(_typeIcon, size: 14, color: _typeColor),
                                  const SizedBox(width: 4),
                                  Text(
                                    _typeText,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: _typeColor,
                                    ),
                                  ),
                                ],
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
                        const SizedBox(height: 16),
                        // Feedback section
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.chat_bubble,
                                      size: 16, color: AppColors.primary),
                                  const SizedBox(width: 8),
                                  const Text(
                                    '트레이너 피드백',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                verification.trainerComment!,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppColors.textPrimary,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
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
    return InkWell(
      onTap: () => _showDetailDialog(context),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Thumbnail
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(8),
              ),
              child: _buildThumbnail(),
            ),
            const SizedBox(width: 12),
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: _typeColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          _typeText,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: _typeColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '$_dateText $_timeText',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Feedback preview
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.chat_bubble_outline,
                        size: 14,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          verification.trainerComment!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Chevron
            const Padding(
              padding: EdgeInsets.only(top: 16),
              child: Icon(
                Icons.chevron_right,
                size: 20,
                color: AppColors.textTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
