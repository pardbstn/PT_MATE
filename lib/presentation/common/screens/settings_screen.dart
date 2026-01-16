import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_colors.dart';
import '../../../providers/auth/auth_provider.dart';
import '../../router/app_routes.dart';

// 사용자 이름을 관리하는 Provider
final userNameProvider = StateProvider<String>((ref) {
  final user = ref.watch(currentUserProvider);
  return user?.name ?? '홍길동';
});

// 알림 설정 Provider
final notificationSettingsProvider = StateNotifierProvider<NotificationSettingsNotifier, NotificationSettings>((ref) {
  return NotificationSettingsNotifier();
});

class NotificationSettings {
  final bool pushEnabled;
  final bool mealReminder;
  final bool exerciseReminder;
  final bool scheduleReminder;
  final bool commentNotification;

  const NotificationSettings({
    this.pushEnabled = true,
    this.mealReminder = true,
    this.exerciseReminder = true,
    this.scheduleReminder = true,
    this.commentNotification = true,
  });

  NotificationSettings copyWith({
    bool? pushEnabled,
    bool? mealReminder,
    bool? exerciseReminder,
    bool? scheduleReminder,
    bool? commentNotification,
  }) {
    return NotificationSettings(
      pushEnabled: pushEnabled ?? this.pushEnabled,
      mealReminder: mealReminder ?? this.mealReminder,
      exerciseReminder: exerciseReminder ?? this.exerciseReminder,
      scheduleReminder: scheduleReminder ?? this.scheduleReminder,
      commentNotification: commentNotification ?? this.commentNotification,
    );
  }
}

class NotificationSettingsNotifier extends StateNotifier<NotificationSettings> {
  NotificationSettingsNotifier() : super(const NotificationSettings()) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    state = NotificationSettings(
      pushEnabled: prefs.getBool('push_enabled') ?? true,
      mealReminder: prefs.getBool('meal_reminder') ?? true,
      exerciseReminder: prefs.getBool('exercise_reminder') ?? true,
      scheduleReminder: prefs.getBool('schedule_reminder') ?? true,
      commentNotification: prefs.getBool('comment_notification') ?? true,
    );
  }

  Future<void> setPushEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('push_enabled', value);
    state = state.copyWith(pushEnabled: value);
  }

  Future<void> setMealReminder(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('meal_reminder', value);
    state = state.copyWith(mealReminder: value);
  }

  Future<void> setExerciseReminder(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('exercise_reminder', value);
    state = state.copyWith(exerciseReminder: value);
  }

  Future<void> setScheduleReminder(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('schedule_reminder', value);
    state = state.copyWith(scheduleReminder: value);
  }

  Future<void> setCommentNotification(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('comment_notification', value);
    state = state.copyWith(commentNotification: value);
  }
}

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final userName = ref.watch(userNameProvider);
    final user = ref.watch(currentUserProvider);
    final roleText = user?.role.value == 'trainer' ? '트레이너' : '회원';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('설정'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // 프로필 섹션
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.person,
                    size: 32,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        roleText,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () {
                    _showEditNameDialog(context, ref, userName);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // 설정 메뉴들
          const Text(
            '일반',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          _SettingsItem(
            icon: Icons.notifications_outlined,
            title: '알림 설정',
            onTap: () {
              _showNotificationSettings(context);
            },
          ),
          _SettingsItem(
            icon: Icons.lock_outline,
            title: '비밀번호 변경',
            onTap: () {
              _showChangePasswordDialog(context);
            },
          ),
          // 회원일 경우에만 트레이너 변경 메뉴 표시
          if (user?.role.value == 'member')
            _SettingsItem(
              icon: Icons.swap_horiz,
              title: '트레이너 변경',
              onTap: () {
                context.push(AppRoutes.memberEnterInviteCode);
              },
            ),
          _SettingsItem(
            icon: Icons.language,
            title: '언어',
            trailing: const Text(
              '한국어',
              style: TextStyle(
                color: AppColors.textSecondary,
              ),
            ),
            onTap: () {},
          ),
          const SizedBox(height: 24),

          const Text(
            '앱 정보',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          _SettingsItem(
            icon: Icons.info_outline,
            title: '앱 버전',
            trailing: const Text(
              '1.0.0',
              style: TextStyle(
                color: AppColors.textSecondary,
              ),
            ),
            onTap: () {},
          ),
          _SettingsItem(
            icon: Icons.description_outlined,
            title: '이용약관',
            onTap: () {},
          ),
          _SettingsItem(
            icon: Icons.privacy_tip_outlined,
            title: '개인정보처리방침',
            onTap: () {},
          ),
          const SizedBox(height: 24),

          // 로그아웃 버튼
          OutlinedButton(
            onPressed: () {
              _showLogoutDialog(context, ref);
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.error,
              side: const BorderSide(color: AppColors.error),
            ),
            child: const Text('로그아웃'),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () {
              _showDeleteAccountDialog(context);
            },
            child: const Text(
              '회원 탈퇴',
              style: TextStyle(
                color: AppColors.textTertiary,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showNotificationSettings(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => Consumer(
        builder: (consumerContext, ref, child) {
          final settings = ref.watch(notificationSettingsProvider);
          final notifier = ref.read(notificationSettingsProvider.notifier);

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '알림 설정',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SwitchListTile(
                    value: settings.pushEnabled,
                    onChanged: (v) => notifier.setPushEnabled(v),
                    title: const Text('푸시 알림'),
                    subtitle: const Text('모든 알림을 켜거나 끕니다'),
                    contentPadding: EdgeInsets.zero,
                  ),
                  const Divider(),
                  SwitchListTile(
                    value: settings.mealReminder && settings.pushEnabled,
                    onChanged: settings.pushEnabled
                        ? (v) => notifier.setMealReminder(v)
                        : null,
                    title: const Text('식단 인증 알림'),
                    subtitle: const Text('회원의 식단 인증 시 알림'),
                    contentPadding: EdgeInsets.zero,
                  ),
                  SwitchListTile(
                    value: settings.exerciseReminder && settings.pushEnabled,
                    onChanged: settings.pushEnabled
                        ? (v) => notifier.setExerciseReminder(v)
                        : null,
                    title: const Text('운동 인증 알림'),
                    subtitle: const Text('회원의 운동 인증 시 알림'),
                    contentPadding: EdgeInsets.zero,
                  ),
                  SwitchListTile(
                    value: settings.scheduleReminder && settings.pushEnabled,
                    onChanged: settings.pushEnabled
                        ? (v) => notifier.setScheduleReminder(v)
                        : null,
                    title: const Text('수업 일정 알림'),
                    subtitle: const Text('PT 일정 전 알림'),
                    contentPadding: EdgeInsets.zero,
                  ),
                  SwitchListTile(
                    value: settings.commentNotification && settings.pushEnabled,
                    onChanged: settings.pushEnabled
                        ? (v) => notifier.setCommentNotification(v)
                        : null,
                    title: const Text('코멘트 알림'),
                    subtitle: const Text('트레이너 피드백 알림'),
                    contentPadding: EdgeInsets.zero,
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('알림 설정이 저장되었습니다')),
                        );
                      },
                      child: const Text('확인'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context) {
    final currentPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('비밀번호 변경'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: currentPasswordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: '현재 비밀번호',
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: newPasswordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: '새 비밀번호',
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: confirmPasswordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: '새 비밀번호 확인',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('취소'),
          ),
          ElevatedButton(
            onPressed: () {
              if (newPasswordController.text != confirmPasswordController.text) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('새 비밀번호가 일치하지 않습니다')),
                );
                return;
              }
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('비밀번호가 변경되었습니다')),
              );
            },
            child: const Text('변경'),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('로그아웃'),
        content: const Text('정말 로그아웃 하시겠습니까?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('취소'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              ref.read(authProvider.notifier).signOut();
              context.go(AppRoutes.login);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('로그아웃'),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('회원 탈퇴'),
        content: const Text(
          '정말 탈퇴하시겠습니까?\n로그아웃되며 계정 데이터 삭제가 필요한 경우 관리자에게 문의하세요.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('취소'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(dialogContext);

              // 로그아웃 처리
              ref.read(authProvider.notifier).signOut();
              if (!context.mounted) return;
              context.go(AppRoutes.login);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('로그아웃 되었습니다'),
                  backgroundColor: AppColors.success,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('탈퇴'),
          ),
        ],
      ),
    );
  }

  void _showEditNameDialog(BuildContext context, WidgetRef ref, String currentName) {
    final nameController = TextEditingController(text: currentName);
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('이름 변경'),
          content: TextField(
            controller: nameController,
            autofocus: true,
            enabled: !isLoading,
            decoration: const InputDecoration(
              labelText: '이름',
              hintText: '변경할 이름을 입력하세요',
            ),
          ),
          actions: [
            TextButton(
              onPressed: isLoading ? null : () => Navigator.pop(dialogContext),
              child: const Text('취소'),
            ),
            ElevatedButton(
              onPressed: isLoading ? null : () async {
                final newName = nameController.text.trim();
                if (newName.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('이름을 입력해주세요')),
                  );
                  return;
                }

                setDialogState(() => isLoading = true);

                try {
                  // authProvider를 통해 이름 업데이트 (Firestore + Firebase Auth + 로컬 상태)
                  await ref.read(authProvider.notifier).updateUserName(newName);
                  // userNameProvider도 업데이트
                  ref.read(userNameProvider.notifier).state = newName;

                  if (!context.mounted) return;
                  Navigator.pop(dialogContext);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('이름이 "$newName"(으)로 변경되었습니다'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                } catch (e) {
                  setDialogState(() => isLoading = false);
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('이름 변경 실패: $e'),
                      backgroundColor: AppColors.error,
                    ),
                  );
                }
              },
              child: isLoading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('저장'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget? trailing;
  final VoidCallback onTap;

  const _SettingsItem({
    required this.icon,
    required this.title,
    this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          children: [
            Icon(icon, color: AppColors.textSecondary),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                ),
              ),
            ),
            trailing ??
                const Icon(
                  Icons.chevron_right,
                  color: AppColors.textTertiary,
                ),
          ],
        ),
      ),
    );
  }
}
