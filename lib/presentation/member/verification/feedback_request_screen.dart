import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/services/firestore_service.dart';
import '../../../providers/auth/auth_provider.dart';

class FeedbackRequestScreen extends ConsumerStatefulWidget {
  const FeedbackRequestScreen({super.key});

  @override
  ConsumerState<FeedbackRequestScreen> createState() => _FeedbackRequestScreenState();
}

class _FeedbackRequestScreenState extends ConsumerState<FeedbackRequestScreen> {
  final _exerciseNameController = TextEditingController();
  final _questionController = TextEditingController();
  bool _hasMedia = false;
  String _mediaType = ''; // 'photo' or 'video'

  @override
  void dispose() {
    _exerciseNameController.dispose();
    _questionController.dispose();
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
        title: const Text('피드백 요청'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 운동 이름
            Row(
              children: [
                const Text(
                  '운동 이름',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    '필수',
                    style: TextStyle(
                      fontSize: 10,
                      color: AppColors.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _exerciseNameController,
              decoration: const InputDecoration(
                hintText: '예: 스쿼트, 데드리프트',
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 24),

            // 사진/영상 촬영/선택
            Row(
              children: [
                const Text(
                  '사진 또는 영상',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    '필수',
                    style: TextStyle(
                      fontSize: 10,
                      color: AppColors.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: () {
                _showMediaSourceDialog();
              },
              borderRadius: BorderRadius.circular(16),
              child: Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: _hasMedia
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          color: AppColors.warning.withValues(alpha: 0.1),
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  _mediaType == 'photo' ? Icons.image : Icons.play_circle_outline,
                                  size: 64,
                                  color: AppColors.warning,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _mediaType == 'photo' ? '사진이 선택되었습니다' : '영상이 선택되었습니다',
                                  style: const TextStyle(
                                    color: AppColors.warning,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                TextButton(
                                  onPressed: () {
                                    setState(() {
                                      _hasMedia = false;
                                      _mediaType = '';
                                    });
                                  },
                                  child: const Text('다시 선택'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.photo_camera,
                                size: 40,
                                color: AppColors.textTertiary,
                              ),
                              const SizedBox(width: 16),
                              Icon(
                                Icons.videocam,
                                size: 40,
                                color: AppColors.textTertiary,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            '자세 사진 또는 영상을 올려주세요',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            '영상: 10초~30초 권장',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textTertiary,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 24),

            // 트레이너에게 질문
            Row(
              children: [
                const Text(
                  '트레이너에게 질문',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    '필수',
                    style: TextStyle(
                      fontSize: 10,
                      color: AppColors.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _questionController,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: '예: 무릎이 안쪽으로 들어가는 것 같은데 괜찮나요?\n허리 각도가 맞는지 확인해주세요.',
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 24),

            // 안내 문구
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 20,
                    color: AppColors.warning,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '트레이너가 영상을 확인하고 자세에 대한 피드백을 드려요!',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.warning,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // 피드백 요청하기 버튼
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _canSubmit()
                    ? () {
                        _submitRequest();
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.warning,
                ),
                child: const Text('피드백 요청하기'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _canSubmit() {
    return _exerciseNameController.text.isNotEmpty &&
        _hasMedia &&
        _questionController.text.isNotEmpty;
  }

  void _showMediaSourceDialog() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                '사진 선택',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('사진 촬영'),
              onTap: () {
                Navigator.pop(context);
                setState(() {
                  _hasMedia = true;
                  _mediaType = 'photo';
                });
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('갤러리에서 선택'),
              onTap: () {
                Navigator.pop(context);
                setState(() {
                  _hasMedia = true;
                  _mediaType = 'photo';
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submitRequest() async {
    final user = ref.read(currentUserProvider);
    if (user == null || user.trainerId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('트레이너 연결이 필요합니다')),
      );
      return;
    }

    try {
      final firestoreService = FirestoreService();
      await firestoreService.saveFeedbackRequest(
        memberId: user.id,
        memberName: user.name,
        trainerId: user.trainerId!,
        exerciseName: _exerciseNameController.text,
        question: _questionController.text,
        mediaType: _mediaType,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('피드백 요청이 전송되었습니다!')),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('요청 실패: $e')),
        );
      }
    }
  }
}
