import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/verification.dart';
import '../../../data/services/firestore_service.dart';
import '../../../providers/auth/auth_provider.dart';
import '../../../providers/verification/verification_provider.dart';
import '../../../providers/notification/notification_provider.dart';

class ExerciseCameraScreen extends ConsumerStatefulWidget {
  const ExerciseCameraScreen({super.key});

  @override
  ConsumerState<ExerciseCameraScreen> createState() => _ExerciseCameraScreenState();
}

class _ExerciseCameraScreenState extends ConsumerState<ExerciseCameraScreen> {
  File? _imageFile;
  bool _isUploading = false;

  final _imagePicker = ImagePicker();
  final _firestoreService = FirestoreService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('운동 인증'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 사진 촬영/선택
            const Text(
              '사진',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: _isUploading ? null : _showImageSourceDialog,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                height: 240,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: _imageFile != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.file(
                              _imageFile!,
                              fit: BoxFit.cover,
                            ),
                            Positioned(
                              top: 8,
                              right: 8,
                              child: IconButton(
                                onPressed: () {
                                  setState(() => _imageFile = null);
                                },
                                icon: const Icon(Icons.close),
                                style: IconButton.styleFrom(
                                  backgroundColor: Colors.black54,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_a_photo,
                            size: 48,
                            color: AppColors.textTertiary,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            '운동 사진을 올려주세요',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 24),

            // 안내 문구
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    size: 20,
                    color: AppColors.success,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '오늘의 운동을 인증해요! 꾸준히 운동하면 목표에 가까워져요.',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.success,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // 인증하기 버튼
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: (_imageFile != null && !_isUploading)
                    ? _submitVerification
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.success,
                ),
                child: _isUploading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('인증하기'),
              ),
            ),
            const SizedBox(height: 32),

            // 이전 기록
            _buildPreviousRecords(),
          ],
        ),
      ),
    );
  }

  Widget _buildPreviousRecords() {
    final user = ref.watch(currentUserProvider);
    if (user == null) return const SizedBox.shrink();

    final verificationsAsync = ref.watch(memberVerificationsProvider(user.id));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '이전 기록',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        verificationsAsync.when(
          loading: () => _buildEmptyRecordsState(),
          error: (error, stackTrace) => _buildEmptyRecordsState(),
          data: (verifications) {
            final exerciseVerifications = verifications
                .where((v) => v.type == VerificationType.exercise)
                .toList();

            if (exerciseVerifications.isEmpty) {
              return _buildEmptyRecordsState();
            }

            return SizedBox(
              height: 140,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: exerciseVerifications.length,
                itemBuilder: (context, index) {
                  final verification = exerciseVerifications[index];
                  return _ExerciseRecordCard(verification: verification);
                },
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildEmptyRecordsState() {
    return Container(
      height: 140,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.fitness_center_outlined,
            size: 36,
            color: AppColors.textTertiary,
          ),
          const SizedBox(height: 8),
          const Text(
            '아직 기록이 없어요',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            '첫 번째 운동을 인증해보세요!',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('카메라로 촬영'),
              onTap: () async {
                Navigator.pop(context);
                await _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('갤러리에서 선택'),
              onTap: () async {
                Navigator.pop(context);
                await _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );
      if (pickedFile != null) {
        setState(() {
          _imageFile = File(pickedFile.path);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('이미지를 불러올 수 없습니다: $e')),
        );
      }
    }
  }

  Future<void> _submitVerification() async {
    if (_imageFile == null) return;

    setState(() => _isUploading = true);

    try {
      final user = ref.read(currentUserProvider);
      if (user == null) {
        throw Exception('로그인이 필요합니다');
      }

      // Supabase Storage에 이미지 업로드
      final imageUrl = await _firestoreService.uploadVerificationImage(
        memberId: user.id,
        type: 'exercise',
        imageFile: _imageFile!,
      );

      // Firestore에 인증 기록 저장
      final verificationNotifier = ref.read(verificationNotifierProvider(user.id).notifier);
      await verificationNotifier.addExerciseVerification(
        trainerId: user.trainerId ?? '',
        imageUrl: imageUrl,
      );

      // 트레이너에게 알림 전송
      if (user.trainerId != null && user.trainerId!.isNotEmpty) {
        final notificationNotifier = ref.read(notificationNotifierProvider.notifier);
        await notificationNotifier.sendVerificationNotification(
          trainerId: user.trainerId!,
          memberName: user.name,
          verificationType: '운동',
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('운동 인증이 완료되었습니다!')),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('업로드 실패: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUploading = false);
      }
    }
  }
}

class _ExerciseRecordCard extends StatelessWidget {
  final Verification verification;

  const _ExerciseRecordCard({required this.verification});

  bool get _isNetworkUrl =>
      verification.imageUrl.startsWith('http://') ||
      verification.imageUrl.startsWith('https://');

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showImageDialog(context),
      child: Container(
        width: 110,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 이미지
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(11)),
              child: SizedBox(
                height: 80,
                width: double.infinity,
                child: _buildImage(),
              ),
            ),
            // 정보
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '운동',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    DateFormat('MM.dd').format(verification.createdAt),
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.textTertiary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImage() {
    if (verification.imageUrl.isEmpty) {
      return Container(
        color: AppColors.background,
        child: const Center(
          child: Icon(Icons.fitness_center, size: 32, color: AppColors.textTertiary),
        ),
      );
    }

    if (_isNetworkUrl) {
      return Image.network(
        verification.imageUrl,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            color: AppColors.background,
            child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
          );
        },
        errorBuilder: (context, error, stackTrace) => Container(
          color: AppColors.background,
          child: const Center(
            child: Icon(Icons.fitness_center, size: 32, color: AppColors.textTertiary),
          ),
        ),
      );
    }

    return Image.file(
      File(verification.imageUrl),
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => Container(
        color: AppColors.background,
        child: const Center(
          child: Icon(Icons.fitness_center, size: 32, color: AppColors.textTertiary),
        ),
      ),
    );
  }

  void _showImageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_isNetworkUrl)
              Image.network(
                verification.imageUrl,
                fit: BoxFit.contain,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return const SizedBox(
                    height: 200,
                    child: Center(child: CircularProgressIndicator()),
                  );
                },
                errorBuilder: (context, error, stackTrace) => const SizedBox(
                  height: 200,
                  child: Center(child: Icon(Icons.error)),
                ),
              )
            else if (verification.imageUrl.isNotEmpty)
              Image.file(
                File(verification.imageUrl),
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => const SizedBox(
                  height: 200,
                  child: Center(child: Icon(Icons.error)),
                ),
              )
            else
              const SizedBox(
                height: 200,
                child: Center(child: Icon(Icons.fitness_center, size: 64)),
              ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    '운동 인증 - ${DateFormat('yyyy.MM.dd HH:mm').format(verification.createdAt)}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  if (verification.trainerComment != null &&
                      verification.trainerComment!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.comment, size: 16, color: AppColors.primary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              verification.trainerComment!,
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('닫기'),
            ),
          ],
        ),
      ),
    );
  }
}
