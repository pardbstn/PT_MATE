import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/services/firestore_service.dart';
import '../../../providers/auth/auth_provider.dart';

class EnterInviteCodeScreen extends ConsumerStatefulWidget {
  const EnterInviteCodeScreen({super.key});

  @override
  ConsumerState<EnterInviteCodeScreen> createState() => _EnterInviteCodeScreenState();
}

class _EnterInviteCodeScreenState extends ConsumerState<EnterInviteCodeScreen> {
  final _codeController = TextEditingController();
  bool _isVerifying = false;
  String? _errorMessage;
  final _firestoreService = FirestoreService();

  @override
  void dispose() {
    _codeController.dispose();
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
        title: const Text('트레이너 연결'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 안내 문구
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 20,
                    color: AppColors.primary,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '트레이너에게 받은 초대 코드를 입력하세요.\n코드를 입력하면 트레이너와 연결됩니다.',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.primary,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // 코드 입력
            const Text(
              '초대 코드',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _codeController,
              textCapitalization: TextCapitalization.characters,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                letterSpacing: 8,
              ),
              maxLength: 6,
              decoration: InputDecoration(
                hintText: 'XXXXXX',
                hintStyle: TextStyle(
                  color: AppColors.textTertiary,
                  letterSpacing: 8,
                ),
                counterText: '',
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.primary, width: 2),
                ),
                errorText: _errorMessage,
              ),
              onChanged: (value) {
                if (_errorMessage != null) {
                  setState(() => _errorMessage = null);
                }
              },
            ),
            const SizedBox(height: 24),

            // 연결 버튼
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isVerifying ? null : _verifyAndConnect,
                child: _isVerifying
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('트레이너 연결'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _verifyAndConnect() async {
    final code = _codeController.text.trim().toUpperCase();
    if (code.length != 6) {
      setState(() => _errorMessage = '6자리 코드를 입력해주세요');
      return;
    }

    setState(() {
      _isVerifying = true;
      _errorMessage = null;
    });

    try {
      final user = ref.read(currentUserProvider);
      if (user == null) {
        throw Exception('로그인이 필요합니다');
      }

      // 초대 코드 확인
      final codeInfo = await _firestoreService.verifyInviteCode(code);
      if (codeInfo == null) {
        setState(() => _errorMessage = '유효하지 않거나 만료된 코드입니다');
        return;
      }

      final trainerId = codeInfo['trainerId']!;
      final memberId = codeInfo['memberId'] ?? '';

      // 초대 코드 사용 처리
      await _firestoreService.useInviteCode(code, user.id);

      // 사용자 정보에 trainerId 업데이트
      await _firestoreService.updateUser(user.id, {'trainerId': trainerId});

      // 회원 정보에 userId 연결 (memberId가 있는 경우)
      if (memberId.isNotEmpty) {
        await _firestoreService.linkUserToMember(trainerId, memberId, user.id);
      }

      // 트레이너 정보 가져오기
      final trainer = await _firestoreService.getTrainer(trainerId);
      final trainerName = trainer?.name ?? '트레이너';

      // DM 채팅방 자동 생성
      await _firestoreService.getOrCreateChatRoom(
        trainerId: trainerId,
        memberId: user.id,
        trainerName: trainerName,
        memberName: user.name,
      );

      // AuthProvider 상태 업데이트
      ref.read(authProvider.notifier).checkAuthStatus();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('트레이너와 연결되었습니다!')),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _errorMessage = '연결 실패: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isVerifying = false);
      }
    }
  }
}
