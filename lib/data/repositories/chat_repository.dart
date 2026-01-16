import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/chat.dart';

abstract class ChatRepository {
  Future<List<ChatRoom>> getChatRooms(String userId);
  Future<ChatRoom?> getChatRoom(String chatRoomId);
  Future<ChatRoom> getOrCreateChatRoom(String trainerId, String memberId, String memberName, String trainerName);
  Future<List<Message>> getMessages(String chatRoomId);
  Stream<List<Message>> messagesStream(String chatRoomId);
  Stream<List<ChatRoom>> chatRoomsStream(String userId);
  Future<Message> sendMessage(Message message);
  Future<void> markAsRead(String chatRoomId, String userId);
}

class ChatRepositoryImpl implements ChatRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _chatRoomsCollection =>
      _firestore.collection('chatRooms');

  CollectionReference<Map<String, dynamic>> get _messagesCollection =>
      _firestore.collection('messages');

  @override
  Future<List<ChatRoom>> getChatRooms(String userId) async {
    // trainerId 또는 memberId가 userId인 채팅방 조회
    final trainerSnapshot = await _chatRoomsCollection
        .where('trainerId', isEqualTo: userId)
        .get();

    final memberSnapshot = await _chatRoomsCollection
        .where('memberId', isEqualTo: userId)
        .get();

    final Map<String, ChatRoom> roomsMap = {};

    for (final doc in trainerSnapshot.docs) {
      final room = _chatRoomFromDoc(doc);
      roomsMap[room.id] = room;
    }

    for (final doc in memberSnapshot.docs) {
      final room = _chatRoomFromDoc(doc);
      roomsMap[room.id] = room;
    }

    final rooms = roomsMap.values.toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

    return rooms;
  }

  @override
  Stream<List<ChatRoom>> chatRoomsStream(String userId) {
    // 트레이너 또는 회원으로 참여한 채팅방 실시간 스트림
    return _chatRoomsCollection
        .where('participants', arrayContains: userId)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => _chatRoomFromDoc(doc))
            .toList());
  }

  ChatRoom _chatRoomFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return ChatRoom(
      id: data['id'] as String,
      trainerId: data['trainerId'] as String,
      memberId: data['memberId'] as String,
      lastMessage: data['lastMessage'] != null
          ? Message.fromJson(data['lastMessage'] as Map<String, dynamic>)
          : null,
      unreadCount: (data['unreadCount'] as int?) ?? 0,
      updatedAt: DateTime.parse(data['updatedAt'] as String),
    );
  }

  @override
  Future<ChatRoom?> getChatRoom(String chatRoomId) async {
    final doc = await _chatRoomsCollection.doc(chatRoomId).get();
    if (!doc.exists) return null;
    return _chatRoomFromDoc(doc);
  }

  @override
  Future<ChatRoom> getOrCreateChatRoom(
    String trainerId,
    String memberId,
    String memberName,
    String trainerName,
  ) async {
    // 기존 채팅방 찾기
    final existingSnapshot = await _chatRoomsCollection
        .where('trainerId', isEqualTo: trainerId)
        .where('memberId', isEqualTo: memberId)
        .limit(1)
        .get();

    if (existingSnapshot.docs.isNotEmpty) {
      return _chatRoomFromDoc(existingSnapshot.docs.first);
    }

    // 새 채팅방 생성
    final chatRoomId = '${trainerId}_$memberId';
    final now = DateTime.now();

    final chatRoom = ChatRoom(
      id: chatRoomId,
      trainerId: trainerId,
      memberId: memberId,
      lastMessage: null,
      unreadCount: 0,
      updatedAt: now,
    );

    await _chatRoomsCollection.doc(chatRoomId).set({
      'id': chatRoomId,
      'trainerId': trainerId,
      'memberId': memberId,
      'memberName': memberName,
      'trainerName': trainerName,
      'participants': [trainerId, memberId],
      'lastMessage': null,
      'unreadCount': 0,
      'updatedAt': now.toIso8601String(),
      'createdAt': now.toIso8601String(),
    });

    return chatRoom;
  }

  @override
  Future<List<Message>> getMessages(String chatRoomId) async {
    final snapshot = await _messagesCollection
        .where('chatRoomId', isEqualTo: chatRoomId)
        .orderBy('sentAt', descending: false)
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      return Message(
        id: data['id'] as String,
        chatRoomId: data['chatRoomId'] as String,
        senderId: data['senderId'] as String,
        content: data['content'] as String,
        imageUrl: data['imageUrl'] as String?,
        isRead: (data['isRead'] as bool?) ?? false,
        sentAt: DateTime.parse(data['sentAt'] as String),
      );
    }).toList();
  }

  @override
  Stream<List<Message>> messagesStream(String chatRoomId) {
    return _messagesCollection
        .where('chatRoomId', isEqualTo: chatRoomId)
        .orderBy('sentAt', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
              final data = doc.data();
              return Message(
                id: data['id'] as String,
                chatRoomId: data['chatRoomId'] as String,
                senderId: data['senderId'] as String,
                content: data['content'] as String,
                imageUrl: data['imageUrl'] as String?,
                isRead: (data['isRead'] as bool?) ?? false,
                sentAt: DateTime.parse(data['sentAt'] as String),
              );
            }).toList());
  }

  @override
  Future<Message> sendMessage(Message message) async {
    // 메시지 저장
    await _messagesCollection.doc(message.id).set({
      'id': message.id,
      'chatRoomId': message.chatRoomId,
      'senderId': message.senderId,
      'content': message.content,
      'imageUrl': message.imageUrl,
      'isRead': message.isRead,
      'sentAt': message.sentAt.toIso8601String(),
    });

    // 채팅방의 마지막 메시지 및 updatedAt 업데이트
    await _chatRoomsCollection.doc(message.chatRoomId).update({
      'lastMessage': {
        'id': message.id,
        'chatRoomId': message.chatRoomId,
        'senderId': message.senderId,
        'content': message.content,
        'imageUrl': message.imageUrl,
        'isRead': message.isRead,
        'sentAt': message.sentAt.toIso8601String(),
      },
      'updatedAt': message.sentAt.toIso8601String(),
    });

    // 상대방의 unreadCount 증가
    final chatRoom = await getChatRoom(message.chatRoomId);
    if (chatRoom != null) {
      final otherUserId = message.senderId == chatRoom.trainerId
          ? chatRoom.memberId
          : chatRoom.trainerId;

      // unreadCount를 수신자 기준으로 관리
      await _chatRoomsCollection.doc(message.chatRoomId).update({
        'unreadCount_$otherUserId': FieldValue.increment(1),
      });
    }

    return message;
  }

  @override
  Future<void> markAsRead(String chatRoomId, String userId) async {
    // 해당 사용자의 unreadCount 초기화
    await _chatRoomsCollection.doc(chatRoomId).update({
      'unreadCount_$userId': 0,
    });

    // 읽지 않은 메시지들을 읽음 처리
    final unreadMessages = await _messagesCollection
        .where('chatRoomId', isEqualTo: chatRoomId)
        .where('isRead', isEqualTo: false)
        .get();

    final batch = _firestore.batch();
    for (final doc in unreadMessages.docs) {
      final senderId = doc.data()['senderId'] as String;
      // 자신이 보낸 메시지가 아닌 것만 읽음 처리
      if (senderId != userId) {
        batch.update(doc.reference, {'isRead': true});
      }
    }
    await batch.commit();
  }
}
