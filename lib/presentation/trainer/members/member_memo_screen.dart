import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';

class MemberMemoScreen extends ConsumerStatefulWidget {
  final String memberId;

  const MemberMemoScreen({super.key, required this.memberId});

  @override
  ConsumerState<MemberMemoScreen> createState() => _MemberMemoScreenState();
}

class _MemberMemoScreenState extends ConsumerState<MemberMemoScreen> {
  bool _isEditing = false;
  final _jointController = TextEditingController();
  final _cautionController = TextEditingController();
  final _lifestyleController = TextEditingController();
  final _etcController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // 임시 데이터 로드
    _jointController.text = '· 우측 어깨 회전근개 약함\n· 허리 디스크 이력 (L4-L5)\n· 좌측 무릎 연골 손상';
    _cautionController.text = '· 오버헤드 프레스 주의\n· 데드리프트 시 허리 중립\n· 스쿼트 깊이 제한';
    _lifestyleController.text = '· 사무직 (하루 8시간 좌식)\n· 수면 평균 6시간\n· 음주 주 1-2회';
    _etcController.text = '재활 목적으로 시작했으나 근력 향상에도 관심 있음';
  }

  @override
  void dispose() {
    _jointController.dispose();
    _cautionController.dispose();
    _lifestyleController.dispose();
    _etcController.dispose();
    super.dispose();
  }

  void _toggleEdit() {
    setState(() => _isEditing = !_isEditing);
  }

  void _handleSave() {
    // 저장 로직
    setState(() => _isEditing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('저장되었습니다')),
    );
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
        title: const Text('관리 메모'),
        actions: [
          if (_isEditing)
            TextButton(
              onPressed: _handleSave,
              child: const Text('저장'),
            )
          else
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: _toggleEdit,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _MemoSection(
              icon: Icons.healing,
              iconColor: AppColors.error,
              title: '관절/통증 상태',
              controller: _jointController,
              isEditing: _isEditing,
            ),
            const SizedBox(height: 20),
            _MemoSection(
              icon: Icons.warning_amber,
              iconColor: AppColors.warning,
              title: '주의 사항',
              controller: _cautionController,
              isEditing: _isEditing,
            ),
            const SizedBox(height: 20),
            _MemoSection(
              icon: Icons.schedule,
              iconColor: AppColors.primary,
              title: '생활 습관',
              controller: _lifestyleController,
              isEditing: _isEditing,
            ),
            const SizedBox(height: 20),
            _MemoSection(
              icon: Icons.note_alt,
              iconColor: AppColors.textSecondary,
              title: '기타 메모',
              controller: _etcController,
              isEditing: _isEditing,
            ),
          ],
        ),
      ),
    );
  }
}

class _MemoSection extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final TextEditingController controller;
  final bool isEditing;

  const _MemoSection({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.controller,
    required this.isEditing,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: iconColor),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (isEditing)
          TextFormField(
            controller: controller,
            maxLines: 4,
            decoration: const InputDecoration(
              hintText: '내용을 입력해주세요',
            ),
          )
        else
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(
              controller.text.isEmpty ? '내용 없음' : controller.text,
              style: TextStyle(
                fontSize: 14,
                color: controller.text.isEmpty
                    ? AppColors.textTertiary
                    : AppColors.textPrimary,
                height: 1.5,
              ),
            ),
          ),
      ],
    );
  }
}
