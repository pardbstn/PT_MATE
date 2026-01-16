import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/services/firestore_service.dart';
import '../../../providers/auth/auth_provider.dart';
import '../../router/app_routes.dart';

class MemberChatScreen extends ConsumerStatefulWidget {
  const MemberChatScreen({super.key});

  @override
  ConsumerState<MemberChatScreen> createState() => _MemberChatScreenState();
}

class _MemberChatScreenState extends ConsumerState<MemberChatScreen> {
  final _firestoreService = FirestoreService();
  bool _isCreatingChatRoom = false;

  @override
  void initState() {
    super.initState();
    // 채팅방이 없으면 자동 생성 시도
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _ensureChatRoomExists();
    });
  }

  Future<void> _ensureChatRoomExists() async {
    if (_isCreatingChatRoom) return;

    final user = ref.read(currentUserProvider);
    if (user == null || user.trainerId == null || user.trainerId!.isEmpty) return;

    setState(() => _isCreatingChatRoom = true);

    try {
      // 트레이너 정보 가져오기
      final trainer = await _firestoreService.getTrainer(user.trainerId!);
      final trainerName = trainer?.name ?? '트레이너';

      // 채팅방 생성 또는 가져오기 (이미 있으면 기존 ID 반환)
      await _firestoreService.getOrCreateChatRoom(
        trainerId: user.trainerId!,
        memberId: user.id,
        trainerName: trainerName,
        memberName: user.name,
      );
    } catch (e) {
      // 채팅방 생성 실패 무시
    } finally {
      if (mounted) {
        setState(() => _isCreatingChatRoom = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: user == null
                ? _buildEmptyState()
                : StreamBuilder<List<Map<String, dynamic>>>(
                    stream: _firestoreService.memberChatRoomsStream(user.id),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting || _isCreatingChatRoom) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final chatRooms = snapshot.data ?? [];

                      if (chatRooms.isEmpty) {
                        return _buildEmptyState();
                      }

                      return ListView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemCount: chatRooms.length,
                        itemBuilder: (context, index) {
                          final room = chatRooms[index];
                          return _ChatRoomTile(
                            room: _ChatRoom(
                              id: room['id'] ?? '',
                              trainerId: room['trainerId'] ?? '',
                              trainerName: room['trainerName'] ?? '트레이너',
                              lastMessage: room['lastMessage'] ?? '',
                              lastMessageTime: _formatTime(room['lastMessageTime']),
                              unreadCount: room['unreadCountMember'] ?? 0,
                              trainerImageUrl: '',
                              isCurrent: user.trainerId == room['trainerId'],
                            ),
                            nickname: room['trainerName'] ?? '트레이너',
                            onTap: () => _openChat(
                              room['id'] ?? '',
                              room['trainerId'] ?? '',
                              room['trainerName'] ?? '트레이너',
                              user.trainerId == room['trainerId'],
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  String _formatTime(String? isoTime) {
    if (isoTime == null) return '';
    try {
      final dateTime = DateTime.parse(isoTime);
      final now = DateTime.now();
      final diff = now.difference(dateTime);

      if (diff.inDays == 0) {
        return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
      } else if (diff.inDays < 7) {
        return '${diff.inDays}일 전';
      } else {
        return '${dateTime.year}.${dateTime.month}.${dateTime.day}';
      }
    } catch (e) {
      return '';
    }
  }

  Widget _buildHeader() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              const Text(
                'DM',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => context.push(AppRoutes.settings),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.person,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.chat_bubble_outline,
            size: 64,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 16),
          const Text(
            '아직 대화가 없습니다',
            style: TextStyle(
              fontSize: 16,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            '트레이너와 연결하면 대화를 시작할 수 있습니다',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textTertiary,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            '설정 > 트레이너 변경에서\n초대코드를 입력하세요',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  void _openChat(String chatRoomId, String trainerId, String trainerName, bool isCurrent) {
    final trainer = _Trainer(
      id: trainerId,
      name: trainerName,
      nickname: trainerName,
      imageUrl: '',
      isCurrent: isCurrent,
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => _ChatRoomScreenWithName(
          chatId: chatRoomId,
          trainerName: trainerName,
          trainer: trainer,
          onNicknameChanged: (newNickname) {
            setState(() {
              trainer.nickname = newNickname;
            });
          },
        ),
      ),
    );
  }
}

class _ChatRoomTile extends StatelessWidget {
  final _ChatRoom room;
  final String nickname;
  final VoidCallback onTap;

  const _ChatRoomTile({
    required this.room,
    required this.nickname,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: AppColors.primary.withValues(alpha: 0.1),
              child: Text(
                nickname.isNotEmpty ? nickname[0] : '?',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Flexible(
                              child: Text(
                                nickname,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: room.unreadCount > 0 ? FontWeight.w600 : FontWeight.w500,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (room.isCurrent) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  '담당',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        room.lastMessageTime,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ],
                  ),
                  if (room.lastMessage.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            room.lastMessage,
                            style: TextStyle(
                              fontSize: 14,
                              color: room.unreadCount > 0
                                  ? AppColors.textPrimary
                                  : AppColors.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (room.unreadCount > 0) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.error,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${room.unreadCount}',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Trainer {
  final String id;
  final String name;
  String nickname;
  final String imageUrl;
  bool isCurrent;

  _Trainer({
    required this.id,
    required this.name,
    required this.nickname,
    required this.imageUrl,
    required this.isCurrent,
  });
}

class _ChatRoom {
  final String id;
  final String trainerId;
  final String trainerName;
  String lastMessage;
  String lastMessageTime;
  int unreadCount;
  final String trainerImageUrl;
  bool isCurrent;

  _ChatRoom({
    required this.id,
    required this.trainerId,
    required this.trainerName,
    required this.lastMessage,
    required this.lastMessageTime,
    required this.unreadCount,
    required this.trainerImageUrl,
    required this.isCurrent,
  });
}

// 채팅방 화면
class _ChatRoomScreenWithName extends ConsumerStatefulWidget {
  final String chatId;
  final String trainerName;
  final _Trainer trainer;
  final Function(String) onNicknameChanged;

  const _ChatRoomScreenWithName({
    required this.chatId,
    required this.trainerName,
    required this.trainer,
    required this.onNicknameChanged,
  });

  @override
  ConsumerState<_ChatRoomScreenWithName> createState() => _ChatRoomScreenWithNameState();
}

class _ChatRoomScreenWithNameState extends ConsumerState<_ChatRoomScreenWithName> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  final _firestoreService = FirestoreService();
  late String _displayName;

  String? get _currentUserId => ref.read(currentUserProvider)?.id;

  @override
  void initState() {
    super.initState();
    _displayName = widget.trainer.nickname;
    // 읽음 처리
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _firestoreService.markMessagesAsRead(widget.chatId, false);
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    _messageController.clear();

    if (_currentUserId != null) {
      await _firestoreService.sendMessage(
        chatRoomId: widget.chatId,
        senderId: _currentUserId!,
        content: text,
        isTrainer: false,
      );
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _formatMessageTime(String? isoTime) {
    if (isoTime == null) return '';
    try {
      final dateTime = DateTime.parse(isoTime);
      final now = DateTime.now();
      final diff = now.difference(dateTime);

      if (diff.inMinutes < 1) {
        return '방금';
      } else if (diff.inHours < 1) {
        return '${diff.inMinutes}분 전';
      } else if (diff.inDays == 0) {
        return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
      } else {
        return '${dateTime.month}/${dateTime.day}';
      }
    } catch (e) {
      return '';
    }
  }

  void _showEditNicknameDialog() {
    final nicknameController = TextEditingController(text: _displayName);

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('트레이너 이름 변경'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '원래 이름: ${widget.trainer.name}',
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: nicknameController,
              decoration: const InputDecoration(
                labelText: '표시할 이름',
                hintText: '원하는 이름을 입력하세요',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('취소'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nicknameController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('이름을 입력해주세요')),
                );
                return;
              }

              final newNickname = nicknameController.text.trim();
              setState(() {
                _displayName = newNickname;
              });
              widget.onNicknameChanged(newNickname);

              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('이름이 변경되었습니다'),
                  backgroundColor: AppColors.success,
                ),
              );
            },
            child: const Text('저장'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.primary.withValues(alpha: 0.1),
              child: Text(
                _displayName.isNotEmpty ? _displayName[0] : '?',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _displayName,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (widget.trainer.isCurrent)
              Container(
                margin: const EdgeInsets.only(left: 8),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  '담당',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: _showEditNicknameDialog,
            tooltip: '이름 변경',
          ),
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: _firestoreService.messagesStream(widget.chatId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final messagesData = snapshot.data ?? [];

                if (messagesData.isEmpty) {
                  return const Center(
                    child: Text(
                      '메시지가 없습니다.\n첫 메시지를 보내보세요!',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  );
                }

                // 스크롤을 맨 아래로
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (_scrollController.hasClients) {
                    _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
                  }
                });

                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: messagesData.length,
                  itemBuilder: (context, index) {
                    final msgData = messagesData[index];
                    final isMe = msgData['senderId'] == _currentUserId;
                    final message = _Message(
                      id: msgData['id'] ?? '',
                      content: msgData['content'] ?? '',
                      isMe: isMe,
                      timestamp: _formatMessageTime(msgData['createdAt']),
                    );
                    return _MessageBubble(
                      message: message,
                      trainerName: _displayName,
                    );
                  },
                );
              },
            ),
          ),
          Container(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 12,
              bottom: MediaQuery.of(context).padding.bottom + 12,
            ),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(
                top: BorderSide(color: AppColors.border),
              ),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: () => _showAttachmentOptions(),
                  color: AppColors.textSecondary,
                ),
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: '메시지를 입력하세요',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: AppColors.background,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                    ),
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: _sendMessage,
                  color: AppColors.primary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showAttachmentOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.image),
              title: const Text('사진'),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.videocam),
              title: const Text('동영상'),
              onTap: () {
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Message {
  final String id;
  final String content;
  final bool isMe;
  final String timestamp;

  _Message({
    required this.id,
    required this.content,
    required this.isMe,
    required this.timestamp,
  });
}

class _MessageBubble extends StatelessWidget {
  final _Message message;
  final String trainerName;

  const _MessageBubble({required this.message, required this.trainerName});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment:
            message.isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!message.isMe) ...[
            CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.primary.withValues(alpha: 0.1),
              child: Text(
                trainerName.isNotEmpty ? trainerName[0] : '?',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
          if (message.isMe) ...[
            Text(
              message.timestamp,
              style: const TextStyle(
                fontSize: 10,
                color: AppColors.textTertiary,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: message.isMe ? AppColors.primary : AppColors.surface,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(message.isMe ? 16 : 4),
                  bottomRight: Radius.circular(message.isMe ? 4 : 16),
                ),
                border: message.isMe
                    ? null
                    : Border.all(color: AppColors.border),
              ),
              child: Text(
                message.content,
                style: TextStyle(
                  fontSize: 14,
                  color: message.isMe ? Colors.white : AppColors.textPrimary,
                ),
              ),
            ),
          ),
          if (!message.isMe) ...[
            const SizedBox(width: 8),
            Text(
              message.timestamp,
              style: const TextStyle(
                fontSize: 10,
                color: AppColors.textTertiary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
