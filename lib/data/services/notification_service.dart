/// 알림 서비스
/// 푸시 알림 및 로컬 알림 처리
abstract class NotificationService {
  Future<void> initialize();
  Future<void> requestPermission();
  Future<void> showLocalNotification({
    required String title,
    required String body,
    String? payload,
  });
  Future<void> scheduleNotification({
    required String title,
    required String body,
    required DateTime scheduledAt,
    String? payload,
  });
  Future<void> cancelNotification(int id);
  Future<void> cancelAllNotifications();
}

class NotificationServiceImpl implements NotificationService {
  @override
  Future<void> initialize() async {
    // TODO: 실제 알림 서비스 초기화
  }

  @override
  Future<void> requestPermission() async {
    // TODO: 알림 권한 요청
  }

  @override
  Future<void> showLocalNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    // TODO: 로컬 알림 표시
  }

  @override
  Future<void> scheduleNotification({
    required String title,
    required String body,
    required DateTime scheduledAt,
    String? payload,
  }) async {
    // TODO: 예약 알림 설정
  }

  @override
  Future<void> cancelNotification(int id) async {
    // TODO: 알림 취소
  }

  @override
  Future<void> cancelAllNotifications() async {
    // TODO: 모든 알림 취소
  }
}
