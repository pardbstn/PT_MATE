import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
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

class MealCameraScreen extends ConsumerStatefulWidget {
  const MealCameraScreen({super.key});

  @override
  ConsumerState<MealCameraScreen> createState() => _MealCameraScreenState();
}

class _MealCameraScreenState extends ConsumerState<MealCameraScreen> {
  String _selectedMealType = 'breakfast';
  File? _imageFile;
  Uint8List? _imageBytes; // 웹용 이미지 바이트
  String? _imageFileName; // 웹용 파일 이름
  bool _isUploading = false;

  // 영어 값 -> 한글 라벨 매핑
  final _mealTypeLabels = {
    'breakfast': '아침',
    'lunch': '점심',
    'dinner': '저녁',
    'snack': '간식',
  };
  final _imagePicker = ImagePicker();
  final _firestoreService = FirestoreService();

  MealType get _mealTypeEnum {
    switch (_selectedMealType) {
      case 'breakfast':
        return MealType.breakfast;
      case 'lunch':
        return MealType.lunch;
      case 'dinner':
        return MealType.dinner;
      case 'snack':
        return MealType.snack;
      default:
        return MealType.breakfast;
    }
  }

  /// 이미지가 선택되었는지 확인 (웹/모바일 모두 지원)
  bool get _hasImage => kIsWeb ? _imageBytes != null : _imageFile != null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('식단 기록'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 사진 촬영/선택
            const Text(
              '사진',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: _isUploading ? null : _showImageSourceDialog,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.border,
                    style: BorderStyle.solid,
                  ),
                ),
                child: _hasImage
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            // 웹에서는 Image.memory, 모바일에서는 Image.file 사용
                            kIsWeb
                                ? Image.memory(_imageBytes!, fit: BoxFit.cover)
                                : Image.file(_imageFile!, fit: BoxFit.cover),
                            Positioned(
                              top: 8,
                              right: 8,
                              child: IconButton(
                                onPressed: () {
                                  setState(() {
                                    _imageFile = null;
                                    _imageBytes = null;
                                    _imageFileName = null;
                                  });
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
                            '사진을 추가해주세요',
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

            // 식사 종류 선택
            const Text(
              '식사 종류',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: _mealTypeLabels.entries.map((entry) {
                final isSelected = _selectedMealType == entry.key;
                return ChoiceChip(
                  label: Text(entry.value), // 한글 라벨 표시
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() => _selectedMealType = entry.key); // 영어 값 저장
                    }
                  },
                  selectedColor: AppColors.primary.withValues(alpha: 0.2),
                  labelStyle: TextStyle(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.textPrimary,
                    fontWeight: isSelected
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 32),

            // 기록하기 버튼
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: (_hasImage && !_isUploading)
                    ? _submitVerification
                    : null,
                child: _isUploading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('기록하기'),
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
            final mealVerifications = verifications
                .where((v) => v.type == VerificationType.meal)
                .toList();

            if (mealVerifications.isEmpty) {
              return _buildEmptyRecordsState();
            }

            return SizedBox(
              height: 140,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: mealVerifications.length,
                itemBuilder: (context, index) {
                  final verification = mealVerifications[index];
                  return _PreviousRecordCard(verification: verification);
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
            Icons.photo_library_outlined,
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
            '첫 번째 식단을 기록해보세요!',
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
        if (kIsWeb) {
          // 웹: XFile에서 바이트 읽기
          final bytes = await pickedFile.readAsBytes();
          setState(() {
            _imageBytes = bytes;
            _imageFileName = pickedFile.name;
          });
        } else {
          // 모바일: File 객체 사용
          setState(() {
            _imageFile = File(pickedFile.path);
          });
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('이미지를 불러올 수 없습니다: $e')));
      }
    }
  }

  Future<void> _submitVerification() async {
    if (!_hasImage) return;

    setState(() => _isUploading = true);

    try {
      final user = ref.read(currentUserProvider);
      if (user == null) {
        throw Exception('로그인이 필요합니다');
      }

      // Supabase Storage에 이미지 업로드 (웹/모바일 분기)
      String imageUrl;
      if (kIsWeb) {
        imageUrl = await _firestoreService.uploadVerificationImageBytes(
          memberId: user.id,
          type: 'meal_$_selectedMealType',
          imageBytes: _imageBytes!,
          fileName: _imageFileName ?? 'image.jpg',
        );
      } else {
        imageUrl = await _firestoreService.uploadVerificationImage(
          memberId: user.id,
          type: 'meal_$_selectedMealType',
          imageFile: _imageFile!,
        );
      }

      // Firestore에 인증 기록 저장
      final verificationNotifier = ref.read(
        verificationNotifierProvider(user.id).notifier,
      );
      await verificationNotifier.addMealVerification(
        trainerId: user.trainerId ?? '',
        mealType: _mealTypeEnum,
        imageUrl: imageUrl,
      );

      // 트레이너에게 알림 전송
      if (user.trainerId != null && user.trainerId!.isNotEmpty) {
        final notificationNotifier = ref.read(
          notificationNotifierProvider.notifier,
        );
        await notificationNotifier.sendVerificationNotification(
          trainerId: user.trainerId!,
          memberName: user.name,
          verificationType: '식단(${_mealTypeLabels[_selectedMealType]})',
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('식단이 기록되었습니다!')));
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('업로드 실패: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUploading = false);
      }
    }
  }
}

class _PreviousRecordCard extends StatelessWidget {
  final Verification verification;

  const _PreviousRecordCard({required this.verification});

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
                  Text(
                    _mealTypeLabel,
                    style: const TextStyle(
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
          child: Icon(Icons.restaurant, size: 32, color: AppColors.textTertiary),
        ),
      );
    }

    // 웹이거나 네트워크 URL이면 Image.network 사용
    if (kIsWeb || _isNetworkUrl) {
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
            child: Icon(Icons.restaurant, size: 32, color: AppColors.textTertiary),
          ),
        ),
      );
    }

    // 모바일에서 로컬 파일인 경우
    return Image.file(
      File(verification.imageUrl),
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => Container(
        color: AppColors.background,
        child: const Center(
          child: Icon(Icons.restaurant, size: 32, color: AppColors.textTertiary),
        ),
      ),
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
          body: Stack(
            children: [
              Center(
                child: InteractiveViewer(
                  minScale: 0.5,
                  maxScale: 4.0,
                  child: _buildFullScreenImage(),
                ),
              ),
              if (verification.trainerComment != null &&
                  verification.trainerComment!.isNotEmpty)
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 32,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.comment, size: 16, color: Colors.white),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            verification.trainerComment!,
                            style: const TextStyle(fontSize: 13, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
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

    if (!kIsWeb && verification.imageUrl.isNotEmpty) {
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
}
