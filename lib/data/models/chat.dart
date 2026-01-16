import 'package:freezed_annotation/freezed_annotation.dart';

part 'chat.freezed.dart';
part 'chat.g.dart';

@freezed
class ChatRoom with _$ChatRoom {
  const factory ChatRoom({
    required String id,
    required String trainerId,
    required String memberId,
    Message? lastMessage,
    @Default(0) int unreadCount,
    required DateTime updatedAt,
  }) = _ChatRoom;

  factory ChatRoom.fromJson(Map<String, dynamic> json) =>
      _$ChatRoomFromJson(json);
}

@freezed
class Message with _$Message {
  const factory Message({
    required String id,
    required String chatRoomId,
    required String senderId,
    required String content,
    String? imageUrl,
    @Default(false) bool isRead,
    required DateTime sentAt,
  }) = _Message;

  factory Message.fromJson(Map<String, dynamic> json) =>
      _$MessageFromJson(json);
}
