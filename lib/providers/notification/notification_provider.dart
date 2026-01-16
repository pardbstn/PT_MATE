import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/services/fcm_service.dart';
import '../auth/auth_provider.dart';

// FCM 서비스 Provider
final fcmServiceProvider = Provider<FCMService>((ref) {
  return FCMService();
});

// 알림 목록 스트림 Provider
final notificationsStreamProvider =
    StreamProvider.family<List<Map<String, dynamic>>, String>((ref, userId) {
  final fcmService = ref.watch(fcmServiceProvider);
  return fcmService.getNotificationsStream(userId);
});

// 현재 사용자 알림 목록
final userNotificationsProvider =
    StreamProvider<List<Map<String, dynamic>>>((ref) {
  final authState = ref.watch(authProvider);
  final userId = authState.user?.id;

  if (userId == null) {
    return Stream.value([]);
  }

  final fcmService = ref.watch(fcmServiceProvider);
  return fcmService.getNotificationsStream(userId);
});

// 읽지 않은 알림 개수 Provider
final unreadNotificationCountProvider = StreamProvider<int>((ref) {
  final authState = ref.watch(authProvider);
  final userId = authState.user?.id;

  if (userId == null) {
    return Stream.value(0);
  }

  final fcmService = ref.watch(fcmServiceProvider);
  return fcmService.getUnreadCount(userId);
});

// 알림 모델
class AppNotification {
  final String id;
  final String targetUserId;
  final String title;
  final String body;
  final String type;
  final Map<String, dynamic>? data;
  final bool read;
  final DateTime createdAt;
  final DateTime? readAt;

  AppNotification({
    required this.id,
    required this.targetUserId,
    required this.title,
    required this.body,
    required this.type,
    this.data,
    required this.read,
    required this.createdAt,
    this.readAt,
  });

  factory AppNotification.fromMap(Map<String, dynamic> map) {
    return AppNotification(
      id: map['id'] as String,
      targetUserId: map['targetUserId'] as String,
      title: map['title'] as String,
      body: map['body'] as String,
      type: map['type'] as String,
      data: map['data'] as Map<String, dynamic>?,
      read: map['read'] as bool,
      createdAt: DateTime.parse(map['createdAt'] as String),
      readAt:
          map['readAt'] != null ? DateTime.parse(map['readAt'] as String) : null,
    );
  }
}

// 알림 관리 Notifier
class NotificationNotifier extends StateNotifier<AsyncValue<List<AppNotification>>> {
  final FCMService _fcmService;
  final String? userId;

  NotificationNotifier(this._fcmService, this.userId)
      : super(const AsyncValue.loading()) {
    if (userId != null) {
      _listenNotifications();
    }
  }

  void _listenNotifications() {
    _fcmService.getNotificationsStream(userId!).listen(
      (notifications) {
        state = AsyncValue.data(
          notifications.map((n) => AppNotification.fromMap(n)).toList(),
        );
      },
      onError: (e, st) {
        state = AsyncValue.error(e, st);
      },
    );
  }

  Future<void> markAsRead(String notificationId) async {
    await _fcmService.markAsRead(notificationId);
  }

  Future<void> markAllAsRead() async {
    if (userId != null) {
      await _fcmService.markAllAsRead(userId!);
    }
  }

  // 인증 완료 알림 보내기
  Future<void> sendVerificationNotification({
    required String trainerId,
    required String memberName,
    required String verificationType,
  }) async {
    await _fcmService.notifyVerificationSubmitted(
      trainerId: trainerId,
      memberName: memberName,
      verificationType: verificationType,
    );
  }

  // 코멘트 알림 보내기
  Future<void> sendCommentNotification({
    required String memberId,
    required String trainerName,
    required String comment,
  }) async {
    await _fcmService.notifyCommentAdded(
      memberId: memberId,
      trainerName: trainerName,
      comment: comment,
    );
  }

  // 일정 알림 보내기
  Future<void> sendScheduleNotification({
    required String memberId,
    required String trainerName,
    required DateTime scheduledAt,
  }) async {
    await _fcmService.notifyScheduleCreated(
      memberId: memberId,
      trainerName: trainerName,
      scheduledAt: scheduledAt,
    );
  }
}

// 알림 StateNotifier Provider
final notificationNotifierProvider =
    StateNotifierProvider<NotificationNotifier, AsyncValue<List<AppNotification>>>((ref) {
  final fcmService = ref.watch(fcmServiceProvider);
  final authState = ref.watch(authProvider);
  final userId = authState.user?.id;
  return NotificationNotifier(fcmService, userId);
});
