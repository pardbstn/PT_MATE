import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/chat.dart';
import '../../data/repositories/chat_repository.dart';
import '../../data/services/firestore_service.dart';

// Repository Provider
final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepositoryImpl();
});

// 채팅방 목록 Provider (Future)
final chatRoomsProvider = FutureProvider.family<List<ChatRoom>, String>((ref, userId) async {
  final repository = ref.watch(chatRepositoryProvider);
  return repository.getChatRooms(userId);
});

// 채팅방 목록 실시간 스트림 Provider
final chatRoomsStreamProvider = StreamProvider.family<List<ChatRoom>, String>((ref, userId) {
  final repository = ref.watch(chatRepositoryProvider);
  return repository.chatRoomsStream(userId);
});

// 채팅방 상세 Provider
final chatRoomProvider = FutureProvider.family<ChatRoom?, String>((ref, chatRoomId) async {
  final repository = ref.watch(chatRepositoryProvider);
  return repository.getChatRoom(chatRoomId);
});

// 메시지 목록 Provider (Future)
final messagesProvider = FutureProvider.family<List<Message>, String>((ref, chatRoomId) async {
  final repository = ref.watch(chatRepositoryProvider);
  return repository.getMessages(chatRoomId);
});

// 메시지 실시간 스트림 Provider
final messagesStreamProvider = StreamProvider.family<List<Message>, String>((ref, chatRoomId) {
  final repository = ref.watch(chatRepositoryProvider);
  return repository.messagesStream(chatRoomId);
});

// 채팅 관리 StateNotifier
class ChatNotifier extends StateNotifier<AsyncValue<List<Message>>> {
  final ChatRepository _repository;
  final String chatRoomId;

  ChatNotifier(this._repository, this.chatRoomId) : super(const AsyncValue.loading()) {
    _subscribeToMessages();
  }

  void _subscribeToMessages() {
    _repository.messagesStream(chatRoomId).listen(
      (messages) {
        state = AsyncValue.data(messages);
      },
      onError: (e, st) {
        state = AsyncValue.error(e, st);
      },
    );
  }

  Future<void> sendMessage({
    required String senderId,
    required String content,
    String? imageUrl,
  }) async {
    try {
      final message = Message(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        chatRoomId: chatRoomId,
        senderId: senderId,
        content: content,
        imageUrl: imageUrl,
        sentAt: DateTime.now(),
      );
      await _repository.sendMessage(message);
      // 실시간 스트림으로 자동 업데이트되므로 loadMessages 불필요
    } catch (e) {
      rethrow;
    }
  }

  Future<void> markAsRead(String userId) async {
    try {
      await _repository.markAsRead(chatRoomId, userId);
    } catch (e) {
      rethrow;
    }
  }
}

// StateNotifier Provider
final chatNotifierProvider = StateNotifierProvider.family<ChatNotifier, AsyncValue<List<Message>>, String>(
  (ref, chatRoomId) {
    final repository = ref.watch(chatRepositoryProvider);
    return ChatNotifier(repository, chatRoomId);
  },
);

// 채팅방 목록 StateNotifier
class ChatRoomsNotifier extends StateNotifier<AsyncValue<List<ChatRoom>>> {
  final ChatRepository _repository;
  final String userId;

  ChatRoomsNotifier(this._repository, this.userId) : super(const AsyncValue.loading()) {
    _subscribeToChatRooms();
  }

  void _subscribeToChatRooms() {
    _repository.chatRoomsStream(userId).listen(
      (rooms) {
        state = AsyncValue.data(rooms);
      },
      onError: (e, st) {
        state = AsyncValue.error(e, st);
      },
    );
  }

  Future<void> refresh() async {
    // 실시간 스트림이므로 별도 refresh 불필요
    // 필요시 일회성 로드
    try {
      final rooms = await _repository.getChatRooms(userId);
      state = AsyncValue.data(rooms);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

// 채팅방 목록 StateNotifier Provider
final chatRoomsNotifierProvider = StateNotifierProvider.family<ChatRoomsNotifier, AsyncValue<List<ChatRoom>>, String>(
  (ref, userId) {
    final repository = ref.watch(chatRepositoryProvider);
    return ChatRoomsNotifier(repository, userId);
  },
);

// 트레이너 읽지 않은 메시지 총 개수 Provider
final trainerUnreadCountProvider = StreamProvider.family<int, String>((ref, trainerId) {
  final firestoreService = FirestoreService();
  return firestoreService.trainerChatRoomsStream(trainerId).map((rooms) {
    int totalUnread = 0;
    for (final room in rooms) {
      totalUnread += (room['unreadCountTrainer'] as int?) ?? 0;
    }
    return totalUnread;
  });
});

// 회원 읽지 않은 메시지 총 개수 Provider
final memberUnreadCountProvider = StreamProvider.family<int, String>((ref, memberId) {
  final firestoreService = FirestoreService();
  return firestoreService.memberChatRoomsStream(memberId).map((rooms) {
    int totalUnread = 0;
    for (final room in rooms) {
      totalUnread += (room['unreadCountMember'] as int?) ?? 0;
    }
    return totalUnread;
  });
});
