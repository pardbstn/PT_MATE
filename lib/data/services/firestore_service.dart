import 'dart:io';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../../providers/members/members_provider.dart';
import 'local_storage_service.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Collections
  CollectionReference<Map<String, dynamic>> get _usersCollection =>
      _firestore.collection('users');

  CollectionReference<Map<String, dynamic>> get _membersCollection =>
      _firestore.collection('members');

  // ===== User Operations =====

  /// 사용자 정보 저장
  Future<void> saveUser(User user) async {
    await _usersCollection.doc(user.id).set(user.toJson());
  }

  /// 사용자 정보 가져오기
  Future<User?> getUser(String userId) async {
    final doc = await _usersCollection.doc(userId).get();
    if (doc.exists && doc.data() != null) {
      return User.fromJson(doc.data()!);
    }
    return null;
  }

  /// 사용자 정보 업데이트
  Future<void> updateUser(String userId, Map<String, dynamic> data) async {
    await _usersCollection.doc(userId).update(data);
  }

  /// 트레이너의 회원 목록 가져오기
  Future<List<User>> getMembersByTrainer(String trainerId) async {
    final snapshot = await _usersCollection
        .where('trainerId', isEqualTo: trainerId)
        .where('role', isEqualTo: 'member')
        .get();

    return snapshot.docs
        .map((doc) => User.fromJson(doc.data()))
        .toList();
  }

  /// 사용자 역할 업데이트
  Future<void> updateUserRole(String userId, String role) async {
    await _usersCollection.doc(userId).update({'role': role});
  }

  /// 사용자 이름 업데이트
  Future<void> updateUserName(String userId, String name) async {
    await _usersCollection.doc(userId).update({'name': name});
  }

  // ===== Body Record (인바디) Operations =====

  /// 인바디 기록 저장
  Future<void> saveBodyRecord(String memberId, Map<String, dynamic> record) async {
    await _usersCollection
        .doc(memberId)
        .collection('bodyRecords')
        .doc(record['id'] as String)
        .set(record);
  }

  /// 인바디 기록 목록 가져오기
  Future<List<Map<String, dynamic>>> getBodyRecords(String memberId) async {
    final snapshot = await _usersCollection
        .doc(memberId)
        .collection('bodyRecords')
        .orderBy('date', descending: true)
        .get();

    return snapshot.docs.map((doc) => doc.data()).toList();
  }

  /// 인바디 기록 삭제
  Future<void> deleteBodyRecord(String memberId, String recordId) async {
    await _usersCollection
        .doc(memberId)
        .collection('bodyRecords')
        .doc(recordId)
        .delete();
  }

  /// 인바디 기록 실시간 스트림
  Stream<List<Map<String, dynamic>>> bodyRecordsStream(String memberId) {
    return _usersCollection
        .doc(memberId)
        .collection('bodyRecords')
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  // ===== Member Operations =====

  /// 트레이너의 회원 저장 (trainerId 기준 서브컬렉션)
  Future<void> saveMember(String trainerId, Member member) async {
    await _membersCollection
        .doc(trainerId)
        .collection('memberList')
        .doc(member.id)
        .set(member.toJson());
  }

  /// 트레이너의 회원 목록 가져오기
  Future<List<Member>> getMembers(String trainerId) async {
    final snapshot = await _membersCollection
        .doc(trainerId)
        .collection('memberList')
        .get();

    return snapshot.docs
        .map((doc) => Member.fromJson(doc.data()))
        .toList();
  }

  /// 회원 정보 업데이트
  Future<void> updateMember(String trainerId, Member member) async {
    await _membersCollection
        .doc(trainerId)
        .collection('memberList')
        .doc(member.id)
        .update(member.toJson());
  }

  /// 회원 삭제
  Future<void> deleteMember(String trainerId, String memberId) async {
    await _membersCollection
        .doc(trainerId)
        .collection('memberList')
        .doc(memberId)
        .delete();
  }

  /// 회원 실시간 스트림
  Stream<List<Member>> membersStream(String trainerId) {
    return _membersCollection
        .doc(trainerId)
        .collection('memberList')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Member.fromJson(doc.data())).toList());
  }

  // ===== Local Storage Operations =====

  final _localStorage = LocalStorageService.instance;

  /// 인증 사진/영상 로컬 저장
  Future<String> uploadVerificationImage({
    required String memberId,
    required String type,
    required File imageFile,
  }) async {
    return await _localStorage.saveVerificationImage(
      memberId: memberId,
      type: type,
      imageFile: imageFile,
    );
  }

  /// 인증 사진/영상 업로드 (웹용 - Uint8List 기반)
  Future<String> uploadVerificationImageBytes({
    required String memberId,
    required String type,
    required Uint8List imageBytes,
    required String fileName,
  }) async {
    return await _localStorage.saveVerificationImageBytes(
      memberId: memberId,
      type: type,
      imageBytes: imageBytes,
      fileName: fileName,
    );
  }

  /// 프로필 이미지 로컬 저장
  Future<String> uploadProfileImage({
    required String userId,
    required File imageFile,
  }) async {
    return await _localStorage.saveProfileImage(
      userId: userId,
      imageFile: imageFile,
    );
  }

  /// 신체기록 이미지 업로드
  Future<String> uploadBodyRecordImage({
    required String memberId,
    required String type,
    required File imageFile,
  }) async {
    return await _localStorage.saveBodyRecordImage(
      memberId: memberId,
      type: type,
      imageFile: imageFile,
    );
  }

  /// 채팅 이미지 업로드
  Future<String> uploadChatImage({
    required String chatRoomId,
    required String senderId,
    required File imageFile,
  }) async {
    return await _localStorage.saveChatImage(
      chatRoomId: chatRoomId,
      senderId: senderId,
      imageFile: imageFile,
    );
  }

  // ===== Invite Code Operations =====

  CollectionReference<Map<String, dynamic>> get _inviteCodesCollection =>
      _firestore.collection('inviteCodes');

  /// 초대 코드 생성 (트레이너용 - 일반)
  Future<String> generateInviteCode(String trainerId) async {
    final code = _generateRandomCode(6);
    final expiresAt = DateTime.now().add(const Duration(days: 7));

    await _inviteCodesCollection.doc(code).set({
      'trainerId': trainerId,
      'code': code,
      'createdAt': DateTime.now().toIso8601String(),
      'expiresAt': expiresAt.toIso8601String(),
      'used': false,
    });

    return code;
  }

  /// 회원별 고유 초대 코드 생성 (회원 등록 시)
  Future<String> generateMemberInviteCode(String trainerId, String memberId) async {
    final code = _generateRandomCode(6);
    final expiresAt = DateTime.now().add(const Duration(days: 30)); // 30일 유효

    await _inviteCodesCollection.doc(code).set({
      'trainerId': trainerId,
      'memberId': memberId, // 특정 회원에게 할당된 코드
      'code': code,
      'createdAt': DateTime.now().toIso8601String(),
      'expiresAt': expiresAt.toIso8601String(),
      'used': false,
    });

    return code;
  }

  /// 로컬에서 생성된 초대 코드를 Firestore에 저장
  Future<void> saveMemberInviteCode(String trainerId, String memberId, String code) async {
    final expiresAt = DateTime.now().add(const Duration(days: 1)); // 24시간 유효

    await _inviteCodesCollection.doc(code).set({
      'trainerId': trainerId,
      'memberId': memberId,
      'code': code,
      'createdAt': DateTime.now().toIso8601String(),
      'expiresAt': expiresAt.toIso8601String(),
      'used': false,
    });
  }

  /// 만료된 초대 코드 삭제
  Future<void> cleanupExpiredInviteCodes() async {
    try {
      final now = DateTime.now().toIso8601String();
      final expiredDocs = await _inviteCodesCollection
          .where('expiresAt', isLessThan: now)
          .get();

      for (final doc in expiredDocs.docs) {
        await doc.reference.delete();
      }
      debugPrint('만료된 초대코드 ${expiredDocs.docs.length}개 삭제됨');
    } catch (e) {
      debugPrint('만료 코드 정리 실패: $e');
    }
  }

  /// 초대 코드 확인 (회원용)
  Future<Map<String, String>?> verifyInviteCode(String code) async {
    final doc = await _inviteCodesCollection.doc(code).get();
    if (!doc.exists || doc.data() == null) return null;

    final data = doc.data()!;
    final expiresAt = DateTime.parse(data['expiresAt'] as String);
    final used = data['used'] as bool;

    if (used || expiresAt.isBefore(DateTime.now())) return null;

    return {
      'trainerId': data['trainerId'] as String,
      'memberId': data['memberId'] as String? ?? '', // 특정 회원에게 할당된 경우
    };
  }

  /// 초대 코드 사용 처리
  Future<void> useInviteCode(String code, String usedByUserId) async {
    await _inviteCodesCollection.doc(code).update({
      'used': true,
      'usedByUserId': usedByUserId,
      'usedAt': DateTime.now().toIso8601String(),
    });
  }

  /// 회원의 초대코드 재생성 (만료 시)
  Future<String> regenerateMemberInviteCode(String trainerId, String memberId, String? oldCode) async {
    // 기존 코드 무효화
    if (oldCode != null) {
      try {
        await _inviteCodesCollection.doc(oldCode).update({'used': true});
      } catch (e) {
        // 기존 코드가 없을 수 있음
      }
    }

    // 새 코드 생성
    return generateMemberInviteCode(trainerId, memberId);
  }

  /// 랜덤 코드 생성
  String _generateRandomCode(int length) {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final random = Random();
    return List.generate(length, (_) => chars[random.nextInt(chars.length)]).join();
  }

  // ===== Member PT Info Operations =====

  /// 회원이 자신의 PT 정보 가져오기 (트레이너에게 등록된 정보)
  Future<Member?> getMyPTInfo(String memberId, String trainerId) async {
    final snapshot = await _membersCollection
        .doc(trainerId)
        .collection('memberList')
        .where('userId', isEqualTo: memberId)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;
    return Member.fromJson(snapshot.docs.first.data());
  }

  /// 회원의 PT 정보 실시간 스트림 (트레이너가 업데이트하면 자동 반영)
  Stream<Member?> myPTInfoStream(String memberId, String trainerId) {
    return _membersCollection
        .doc(trainerId)
        .collection('memberList')
        .where('userId', isEqualTo: memberId)
        .limit(1)
        .snapshots()
        .map((snapshot) {
          if (snapshot.docs.isEmpty) return null;
          return Member.fromJson(snapshot.docs.first.data());
        });
  }

  /// 트레이너 정보 가져오기
  Future<User?> getTrainer(String trainerId) async {
    return await getUser(trainerId);
  }

  /// 회원 정보에 userId 연결 (앱 사용자와 트레이너가 등록한 회원 연결)
  Future<void> linkUserToMember(String trainerId, String memberId, String userId) async {
    await _membersCollection
        .doc(trainerId)
        .collection('memberList')
        .doc(memberId)
        .update({'userId': userId});
  }

  // ===== Chat Room Operations =====

  CollectionReference<Map<String, dynamic>> get _chatRoomsCollection =>
      _firestore.collection('chatRooms');

  /// 채팅방 생성 또는 가져오기
  Future<String> getOrCreateChatRoom({
    required String trainerId,
    required String memberId,
    required String trainerName,
    required String memberName,
  }) async {
    // 채팅방 ID는 고정된 형식 사용 (인덱스 없이 직접 조회 가능)
    final chatRoomId = '${trainerId}_$memberId';

    // 기존 채팅방 확인 (문서 ID로 직접 접근)
    final existingRoom = await _chatRoomsCollection.doc(chatRoomId).get();

    if (existingRoom.exists) {
      return chatRoomId;
    }

    // 새 채팅방 생성
    await _chatRoomsCollection.doc(chatRoomId).set({
      'id': chatRoomId,
      'trainerId': trainerId,
      'memberId': memberId,
      'trainerName': trainerName,
      'memberName': memberName,
      'createdAt': DateTime.now().toIso8601String(),
      'lastMessage': '',
      'lastMessageTime': DateTime.now().toIso8601String(),
      'unreadCountTrainer': 0,
      'unreadCountMember': 0,
    });

    return chatRoomId;
  }

  /// 채팅방 정보 가져오기
  Future<Map<String, dynamic>?> getChatRoom(String chatRoomId) async {
    final doc = await _chatRoomsCollection.doc(chatRoomId).get();
    return doc.exists ? doc.data() : null;
  }

  /// 회원의 채팅방 목록 가져오기
  Future<List<Map<String, dynamic>>> getMemberChatRooms(String memberId) async {
    final snapshot = await _chatRoomsCollection
        .where('memberId', isEqualTo: memberId)
        .get();

    return snapshot.docs.map((doc) => doc.data()).toList();
  }

  /// 트레이너의 채팅방 목록 가져오기
  Future<List<Map<String, dynamic>>> getTrainerChatRooms(String trainerId) async {
    final snapshot = await _chatRoomsCollection
        .where('trainerId', isEqualTo: trainerId)
        .get();

    return snapshot.docs.map((doc) => doc.data()).toList();
  }

  /// 회원의 채팅방 스트림
  Stream<List<Map<String, dynamic>>> memberChatRoomsStream(String memberId) {
    return _chatRoomsCollection
        .where('memberId', isEqualTo: memberId)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  /// 트레이너의 채팅방 스트림
  Stream<List<Map<String, dynamic>>> trainerChatRoomsStream(String trainerId) {
    return _chatRoomsCollection
        .where('trainerId', isEqualTo: trainerId)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  /// 메시지 전송
  Future<void> sendMessage({
    required String chatRoomId,
    required String senderId,
    required String content,
    required bool isTrainer,
    String? imageUrl,
  }) async {
    final messageRef = _chatRoomsCollection
        .doc(chatRoomId)
        .collection('messages')
        .doc();

    final messageType = imageUrl != null ? 'image' : 'text';

    await messageRef.set({
      'id': messageRef.id,
      'senderId': senderId,
      'content': content,
      'messageType': messageType,
      if (imageUrl != null) 'imageUrl': imageUrl,
      'createdAt': DateTime.now().toIso8601String(),
      'isRead': false,
    });

    // 채팅방 마지막 메시지 업데이트
    final lastMessage = imageUrl != null ? '[사진]' : content;
    await _chatRoomsCollection.doc(chatRoomId).update({
      'lastMessage': lastMessage,
      'lastMessageTime': DateTime.now().toIso8601String(),
      if (isTrainer) 'unreadCountMember': FieldValue.increment(1)
      else 'unreadCountTrainer': FieldValue.increment(1),
    });
  }

  /// 메시지 스트림
  Stream<List<Map<String, dynamic>>> messagesStream(String chatRoomId) {
    return _chatRoomsCollection
        .doc(chatRoomId)
        .collection('messages')
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  /// 읽음 처리
  Future<void> markMessagesAsRead(String chatRoomId, bool isTrainer) async {
    await _chatRoomsCollection.doc(chatRoomId).update({
      if (isTrainer) 'unreadCountTrainer': 0
      else 'unreadCountMember': 0,
    });
  }

  // ===== Reregistration Survey Operations =====

  CollectionReference<Map<String, dynamic>> get _surveysCollection =>
      _firestore.collection('reregistrationSurveys');

  CollectionReference<Map<String, dynamic>> get _notificationsCollection =>
      _firestore.collection('notifications');

  /// 재등록 설문 제출
  Future<void> submitReregistrationSurvey({
    required String memberId,
    required String memberName,
    required String trainerId,
    required String response, // 'yes', 'maybe', 'no'
    String? feedback,
  }) async {
    final surveyId = DateTime.now().millisecondsSinceEpoch.toString();

    // 설문 결과 저장
    await _surveysCollection.doc(surveyId).set({
      'id': surveyId,
      'memberId': memberId,
      'memberName': memberName,
      'trainerId': trainerId,
      'response': response,
      'feedback': feedback,
      'createdAt': DateTime.now().toIso8601String(),
      'isRead': false,
    });

    // 트레이너에게 알림 생성
    final notificationId = DateTime.now().millisecondsSinceEpoch.toString();
    String responseText;
    switch (response) {
      case 'yes':
        responseText = '재등록 의사 있음';
        break;
      case 'maybe':
        responseText = '고민 중';
        break;
      case 'no':
        responseText = '재등록 의사 없음';
        break;
      default:
        responseText = response;
    }

    await _notificationsCollection.doc(notificationId).set({
      'id': notificationId,
      'userId': trainerId,
      'type': 'reregistration_survey',
      'title': '재등록 의사 확인',
      'body': '$memberName 회원님이 재등록 설문을 제출했습니다: $responseText',
      'data': {
        'memberId': memberId,
        'memberName': memberName,
        'surveyId': surveyId,
        'response': response,
      },
      'createdAt': DateTime.now().toIso8601String(),
      'isRead': false,
    });
  }

  /// 트레이너의 알림 목록 가져오기
  Stream<List<Map<String, dynamic>>> trainerNotificationsStream(String trainerId) {
    return _notificationsCollection
        .where('userId', isEqualTo: trainerId)
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  /// 알림 읽음 처리
  Future<void> markNotificationAsRead(String notificationId) async {
    await _notificationsCollection.doc(notificationId).update({'isRead': true});
  }

  /// 트레이너의 재등록 설문 목록 가져오기
  Future<List<Map<String, dynamic>>> getReregistrationSurveys(String trainerId) async {
    final snapshot = await _surveysCollection
        .where('trainerId', isEqualTo: trainerId)
        .get();

    final surveys = snapshot.docs.map((doc) => doc.data()).toList()
      ..sort((a, b) => (b['createdAt'] as String).compareTo(a['createdAt'] as String));

    return surveys;
  }

  // 피드백 요청 컬렉션
  CollectionReference<Map<String, dynamic>> get _feedbackRequestsCollection =>
      _firestore.collection('feedbackRequests');

  /// 피드백 요청 저장
  Future<void> saveFeedbackRequest({
    required String memberId,
    required String memberName,
    required String trainerId,
    required String exerciseName,
    required String question,
    required String mediaType,
    String? mediaUrl,
  }) async {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    await _feedbackRequestsCollection.doc(id).set({
      'id': id,
      'memberId': memberId,
      'memberName': memberName,
      'trainerId': trainerId,
      'exerciseName': exerciseName,
      'question': question,
      'mediaType': mediaType,
      'mediaUrl': mediaUrl,
      'status': 'pending',
      'createdAt': DateTime.now().toIso8601String(),
    });

    // 트레이너에게 알림 생성
    final notificationId = DateTime.now().millisecondsSinceEpoch.toString();
    await _notificationsCollection.doc(notificationId).set({
      'id': notificationId,
      'userId': trainerId,
      'type': 'feedback_request',
      'title': '피드백 요청',
      'body': '$memberName님이 $exerciseName 피드백을 요청했습니다',
      'data': {
        'feedbackRequestId': id,
        'memberId': memberId,
        'memberName': memberName,
      },
      'isRead': false,
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  /// 트레이너의 피드백 요청 목록 (실시간 스트림)
  Stream<List<Map<String, dynamic>>> feedbackRequestsStream(String trainerId) {
    return _feedbackRequestsCollection
        .where('trainerId', isEqualTo: trainerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  /// 피드백 요청에 답변
  Future<void> replyToFeedbackRequest(String requestId, String reply) async {
    await _feedbackRequestsCollection.doc(requestId).update({
      'status': 'replied',
      'trainerReply': reply,
      'repliedAt': DateTime.now().toIso8601String(),
    });
  }

  // 세션 기록 컬렉션
  CollectionReference<Map<String, dynamic>> get _sessionRecordsCollection =>
      _firestore.collection('sessionRecords');

  /// PT 세션 기록 저장 (전자서명 포함)
  Future<void> saveSessionRecord({
    required String trainerId,
    required String memberId,
    required String memberName,
    required int sessionNumber,
    required int totalSessions,
    required List<Map<String, double>> signaturePoints,
    String? focus,
    String? note,
  }) async {
    final id = '${memberId}_$sessionNumber';
    debugPrint('[FirestoreService] saveSessionRecord: id=$id, memberId=$memberId, sessionNumber=$sessionNumber');
    await _sessionRecordsCollection.doc(id).set({
      'id': id,
      'trainerId': trainerId,
      'memberId': memberId,
      'memberName': memberName,
      'sessionNumber': sessionNumber,
      'totalSessions': totalSessions,
      'signaturePoints': signaturePoints,
      'focus': focus ?? '',
      'note': note ?? '',
      'completedAt': DateTime.now().toIso8601String(),
    });
    debugPrint('[FirestoreService] saveSessionRecord 완료: id=$id');
  }

  /// 회원의 세션 기록 목록 가져오기
  Future<List<Map<String, dynamic>>> getSessionRecords(String memberId) async {
    final snapshot = await _sessionRecordsCollection
        .where('memberId', isEqualTo: memberId)
        .get();

    final records = snapshot.docs.map((doc) => doc.data()).toList();
    // 클라이언트에서 정렬 (복합 인덱스 필요 없음)
    records.sort((a, b) => (b['sessionNumber'] as int? ?? 0).compareTo(a['sessionNumber'] as int? ?? 0));
    return records;
  }

  /// 회원의 세션 기록 실시간 스트림
  Stream<List<Map<String, dynamic>>> sessionRecordsStream(String memberId) {
    return _sessionRecordsCollection
        .where('memberId', isEqualTo: memberId)
        .snapshots()
        .map((snapshot) {
          final records = snapshot.docs.map((doc) => doc.data()).toList();
          // 클라이언트에서 정렬
          records.sort((a, b) => (b['sessionNumber'] as int? ?? 0).compareTo(a['sessionNumber'] as int? ?? 0));
          return records;
        });
  }

  /// 회원(앱 사용자)의 회원 데이터 가져오기 (userId로 조회)
  Future<Map<String, dynamic>?> getMemberDataByUserId(String trainerId, String userId) async {
    final snapshot = await _membersCollection
        .doc(trainerId)
        .collection('memberList')
        .where('userId', isEqualTo: userId)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;
    return snapshot.docs.first.data();
  }

  /// 회원(앱 사용자)의 세션 기록 가져오기 (userId로 조회)
  Future<List<Map<String, dynamic>>> getSessionRecordsByUserId(String userId) async {
    // 먼저 userId로 memberId 찾기
    final userDoc = await _usersCollection.doc(userId).get();
    if (!userDoc.exists) return [];

    final trainerId = userDoc.data()?['trainerId'] as String?;
    if (trainerId == null) return [];

    // trainerId로 해당 트레이너의 회원 목록에서 userId와 연결된 memberId 찾기
    final memberSnapshot = await _membersCollection
        .doc(trainerId)
        .collection('memberList')
        .where('userId', isEqualTo: userId)
        .limit(1)
        .get();

    if (memberSnapshot.docs.isEmpty) return [];
    final memberId = memberSnapshot.docs.first.data()['id'] as String?;
    if (memberId == null) return [];

    // memberId로 세션 기록 조회
    return getSessionRecords(memberId);
  }

  // ===== Curriculum Operations =====

  CollectionReference<Map<String, dynamic>> get _curriculumPhasesCollection =>
      _firestore.collection('curriculum_phases');

  /// 회원의 커리큘럼 구간 목록 가져오기
  Future<List<Map<String, dynamic>>> getCurriculumPhases(String memberId) async {
    final snapshot = await _curriculumPhasesCollection
        .where('memberId', isEqualTo: memberId)
        .get();
    final phases = snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
    // 클라이언트에서 정렬 (복합 인덱스 필요 없음)
    phases.sort((a, b) => (a['orderIndex'] as int? ?? 0).compareTo(b['orderIndex'] as int? ?? 0));
    return phases;
  }

  /// 커리큘럼 구간 저장
  Future<void> saveCurriculumPhase(Map<String, dynamic> phase) async {
    final id = phase['id'] as String?;
    if (id != null && id.isNotEmpty) {
      await _curriculumPhasesCollection.doc(id).set(phase);
    } else {
      final docRef = await _curriculumPhasesCollection.add(phase);
      await docRef.update({'id': docRef.id});
    }
  }

  /// 커리큘럼 구간 수정
  Future<void> updateCurriculumPhase(String phaseId, Map<String, dynamic> data) async {
    await _curriculumPhasesCollection.doc(phaseId).update(data);
  }

  /// 커리큘럼 구간 삭제
  Future<void> deleteCurriculumPhase(String phaseId) async {
    await _curriculumPhasesCollection.doc(phaseId).delete();
  }

  /// 기본 커리큘럼 구간 생성 (회원에게 초기 구간이 없을 때)
  Future<void> createDefaultCurriculumPhases(String memberId) async {
    final existingPhases = await getCurriculumPhases(memberId);

    // 중복 체크: 이미 구간이 있으면 생성하지 않음
    if (existingPhases.isNotEmpty) {
      // 중복 구간 정리 (같은 orderIndex를 가진 구간이 여러개 있으면 하나만 남김)
      await _cleanupDuplicatePhases(memberId, existingPhases);
      return;
    }

    final defaultPhases = [
      {
        'memberId': memberId,
        'name': '자세 습득',
        'purpose': '운동 동작 이해, 부상 방지',
        'startSession': 1,
        'endSession': 6,
        'orderIndex': 0,
      },
      {
        'memberId': memberId,
        'name': '근비대',
        'purpose': '근육량 증가, 점진적 중량 증가',
        'startSession': 7,
        'endSession': 18,
        'orderIndex': 1,
      },
      {
        'memberId': memberId,
        'name': '강도 상승',
        'purpose': '고중량 훈련, 퍼포먼스 향상',
        'startSession': 19,
        'endSession': 26,
        'orderIndex': 2,
      },
    ];

    for (final phase in defaultPhases) {
      await saveCurriculumPhase(phase);
    }
  }

  /// 중복 커리큘럼 구간 정리 (orderIndex 기준으로 중복 제거)
  Future<void> _cleanupDuplicatePhases(String memberId, List<Map<String, dynamic>> phases) async {
    final seenOrderIndices = <int>{};
    final duplicateIds = <String>[];

    for (final phase in phases) {
      final orderIndex = phase['orderIndex'] as int? ?? 0;
      final id = phase['id'] as String?;

      if (seenOrderIndices.contains(orderIndex)) {
        // 이미 같은 orderIndex가 있으면 중복으로 표시
        if (id != null) {
          duplicateIds.add(id);
        }
      } else {
        seenOrderIndices.add(orderIndex);
      }
    }

    // 중복된 구간 삭제
    for (final id in duplicateIds) {
      try {
        await deleteCurriculumPhase(id);
        debugPrint('중복 커리큘럼 구간 삭제: $id');
      } catch (e) {
        debugPrint('중복 커리큘럼 삭제 실패: $e');
      }
    }
  }

  /// 모든 중복 커리큘럼 구간 정리 (수동 호출용)
  Future<void> cleanupAllDuplicateCurriculumPhases(String memberId) async {
    final phases = await getCurriculumPhases(memberId);
    await _cleanupDuplicatePhases(memberId, phases);
  }

  // ===== Session Title (회차별 운동 이름) Operations =====

  CollectionReference<Map<String, dynamic>> get _sessionTitlesCollection =>
      _firestore.collection('session_titles');

  /// 회차별 운동 이름 저장
  Future<void> saveSessionTitle(String memberId, int sessionNumber, String title) async {
    final docId = '${memberId}_$sessionNumber';
    await _sessionTitlesCollection.doc(docId).set({
      'memberId': memberId,
      'sessionNumber': sessionNumber,
      'title': title,
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }

  /// 회차별 운동 이름 가져오기
  Future<String?> getSessionTitle(String memberId, int sessionNumber) async {
    final docId = '${memberId}_$sessionNumber';
    final doc = await _sessionTitlesCollection.doc(docId).get();
    if (doc.exists) {
      return doc.data()?['title'] as String?;
    }
    return null;
  }

  /// 회원의 모든 회차별 운동 이름 가져오기
  Future<Map<int, String>> getAllSessionTitles(String memberId) async {
    final snapshot = await _sessionTitlesCollection
        .where('memberId', isEqualTo: memberId)
        .get();

    final result = <int, String>{};
    for (final doc in snapshot.docs) {
      final sessionNumber = doc.data()['sessionNumber'] as int?;
      final title = doc.data()['title'] as String?;
      if (sessionNumber != null && title != null) {
        result[sessionNumber] = title;
      }
    }
    return result;
  }
}
