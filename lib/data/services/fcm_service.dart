import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:device_info_plus/device_info_plus.dart';

/// 백그라운드 메시지 핸들러 (top-level function이어야 함)
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // 백그라운드에서 메시지 수신 시 처리
  debugPrint('백그라운드 메시지 수신: ${message.messageId}');
}

class FCMService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // 알림 채널 (Android)
  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'ptmate_notifications',
    'PTmate 알림',
    description: '트레이너와 회원 간 알림',
    importance: Importance.high,
  );

  /// FCM 초기화
  Future<void> initialize() async {
    // 권한 요청
    await _requestPermission();

    // 로컬 알림 초기화
    await _initLocalNotifications();

    // 포그라운드 메시지 리스너
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // 알림 클릭 시 앱 열기
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpenedApp);

    // 앱 종료 상태에서 알림으로 열린 경우
    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      _handleMessageOpenedApp(initialMessage);
    }
  }

  /// 권한 요청
  Future<void> _requestPermission() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    debugPrint('FCM 권한 상태: ${settings.authorizationStatus}');
  }

  /// 로컬 알림 초기화
  Future<void> _initLocalNotifications() async {
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Android 알림 채널 생성 (웹이 아닐 때만)
    if (!kIsWeb && Platform.isAndroid) {
      await _localNotifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(_channel);
    }
  }

  /// 알림 탭 시 처리
  void _onNotificationTapped(NotificationResponse response) {
    // TODO: 알림 탭 시 화면 이동 로직
    debugPrint('알림 탭: ${response.payload}');
  }

  /// 포그라운드 메시지 처리
  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    debugPrint('포그라운드 메시지: ${message.notification?.title}');

    final notification = message.notification;
    if (notification != null) {
      await _showLocalNotification(
        title: notification.title ?? 'PTmate',
        body: notification.body ?? '',
        payload: message.data.toString(),
      );
    }
  }

  /// 알림 클릭으로 앱 열릴 때 처리
  void _handleMessageOpenedApp(RemoteMessage message) {
    // TODO: 알림 타입에 따른 화면 이동
    debugPrint('알림으로 앱 열림: ${message.data}');
  }

  /// 로컬 알림 표시
  Future<void> _showLocalNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'ptmate_notifications',
      'PTmate 알림',
      channelDescription: '트레이너와 회원 간 알림',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      details,
      payload: payload,
    );
  }

  /// iOS 시뮬레이터인지 확인
  Future<bool> _isIOSSimulator() async {
    if (kIsWeb) return false; // 웹에서는 false 반환
    if (!Platform.isIOS) return false;
    try {
      final deviceInfo = DeviceInfoPlugin();
      final iosInfo = await deviceInfo.iosInfo;
      return !iosInfo.isPhysicalDevice;
    } catch (e) {
      return false;
    }
  }

  /// FCM 토큰 가져오기
  Future<String?> getToken() async {
    // 웹에서는 FCM 토큰 가져오기 건너뛰기
    if (kIsWeb) {
      debugPrint('웹에서는 FCM 토큰을 가져올 수 없습니다.');
      return null;
    }

    // iOS 시뮬레이터에서는 APNS 토큰을 받을 수 없음
    if (await _isIOSSimulator()) {
      debugPrint('iOS 시뮬레이터에서는 FCM 토큰을 가져올 수 없습니다.');
      return null;
    }
    try {
      return await _messaging.getToken();
    } catch (e) {
      debugPrint('FCM 토큰 가져오기 실패: $e');
      return null;
    }
  }

  /// 사용자 FCM 토큰 저장
  Future<void> saveUserToken(String userId) async {
    // 웹에서는 FCM 토큰 저장 건너뛰기
    if (kIsWeb) {
      debugPrint('웹에서는 FCM 토큰 저장 건너뜀');
      return;
    }

    // iOS 시뮬레이터에서는 건너뛰기
    if (await _isIOSSimulator()) {
      debugPrint('iOS 시뮬레이터 - FCM 토큰 저장 건너뜀');
      return;
    }

    final token = await getToken();
    if (token != null) {
      await _firestore.collection('users').doc(userId).update({
        'fcmToken': token,
        'fcmTokenUpdatedAt': DateTime.now().toIso8601String(),
      });
    }
  }

  /// 토큰 갱신 리스너
  void onTokenRefresh(String userId) {
    // 웹에서는 토큰 갱신 리스너 건너뛰기
    if (kIsWeb) {
      debugPrint('웹에서는 FCM 토큰 갱신 리스너 건너뜀');
      return;
    }

    _messaging.onTokenRefresh.listen((newToken) async {
      await _firestore.collection('users').doc(userId).update({
        'fcmToken': newToken,
        'fcmTokenUpdatedAt': DateTime.now().toIso8601String(),
      });
    });
  }

  /// 특정 사용자에게 알림 전송 (Firestore를 통한 트리거)
  Future<void> sendNotification({
    required String targetUserId,
    required String title,
    required String body,
    required String type,
    Map<String, dynamic>? data,
  }) async {
    // Firestore에 알림 문서 저장 (Cloud Functions에서 처리)
    await _firestore.collection('notifications').add({
      'targetUserId': targetUserId,
      'title': title,
      'body': body,
      'type': type, // 'verification', 'comment', 'schedule', etc.
      'data': data,
      'read': false,
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  /// 인증 완료 알림 (회원 → 트레이너)
  Future<void> notifyVerificationSubmitted({
    required String trainerId,
    required String memberName,
    required String verificationType,
  }) async {
    await sendNotification(
      targetUserId: trainerId,
      title: '새 인증 등록',
      body: '$memberName님이 $verificationType 인증을 등록했습니다.',
      type: 'verification',
      data: {'memberName': memberName, 'verificationType': verificationType},
    );
  }

  /// 코멘트 알림 (트레이너 → 회원)
  Future<void> notifyCommentAdded({
    required String memberId,
    required String trainerName,
    required String comment,
  }) async {
    await sendNotification(
      targetUserId: memberId,
      title: '새 코멘트',
      body: '$trainerName 트레이너님이 코멘트를 남겼습니다.',
      type: 'comment',
      data: {'trainerName': trainerName, 'comment': comment},
    );
  }

  /// 일정 알림 (트레이너 → 회원)
  Future<void> notifyScheduleCreated({
    required String memberId,
    required String trainerName,
    required DateTime scheduledAt,
  }) async {
    final dateStr =
        '${scheduledAt.month}/${scheduledAt.day} ${scheduledAt.hour}:${scheduledAt.minute.toString().padLeft(2, '0')}';
    await sendNotification(
      targetUserId: memberId,
      title: '새 일정 등록',
      body: '$trainerName 트레이너님이 $dateStr에 PT 일정을 등록했습니다.',
      type: 'schedule',
      data: {'trainerName': trainerName, 'scheduledAt': scheduledAt.toIso8601String()},
    );
  }

  /// 일정 리마인더 알림
  Future<void> notifyScheduleReminder({
    required String memberId,
    required DateTime scheduledAt,
  }) async {
    await sendNotification(
      targetUserId: memberId,
      title: 'PT 일정 알림',
      body: '1시간 후 PT가 예정되어 있습니다.',
      type: 'reminder',
      data: {'scheduledAt': scheduledAt.toIso8601String()},
    );
  }

  /// 사용자 알림 목록 가져오기
  Stream<List<Map<String, dynamic>>> getNotificationsStream(String userId) {
    return _firestore
        .collection('notifications')
        .where('targetUserId', isEqualTo: userId)
        .limit(50)
        .snapshots()
        .map((snapshot) {
          final docs = snapshot.docs.map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return data;
          }).toList();
          // 클라이언트에서 정렬 (인덱스 없이도 동작)
          docs.sort((a, b) {
            final aDate = a['createdAt'] as String? ?? '';
            final bDate = b['createdAt'] as String? ?? '';
            return bDate.compareTo(aDate);
          });
          return docs;
        });
  }

  /// 알림 읽음 처리
  Future<void> markAsRead(String notificationId) async {
    await _firestore.collection('notifications').doc(notificationId).update({
      'read': true,
      'readAt': DateTime.now().toIso8601String(),
    });
  }

  /// 모든 알림 읽음 처리
  Future<void> markAllAsRead(String userId) async {
    final batch = _firestore.batch();
    final unreadDocs = await _firestore
        .collection('notifications')
        .where('targetUserId', isEqualTo: userId)
        .where('read', isEqualTo: false)
        .get();

    for (final doc in unreadDocs.docs) {
      batch.update(doc.reference, {
        'read': true,
        'readAt': DateTime.now().toIso8601String(),
      });
    }

    await batch.commit();
  }

  /// 읽지 않은 알림 개수
  Stream<int> getUnreadCount(String userId) {
    return _firestore
        .collection('notifications')
        .where('targetUserId', isEqualTo: userId)
        .where('read', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }
}
