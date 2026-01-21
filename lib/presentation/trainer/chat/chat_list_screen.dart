import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/services/firestore_service.dart';
import '../../../providers/auth/auth_provider.dart';
import '../../../providers/members/members_provider.dart';
import '../../router/app_routes.dart';

class ChatListScreen extends ConsumerStatefulWidget {
  const ChatListScreen({super.key});

  @override
  ConsumerState<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends ConsumerState<ChatListScreen> {
  final _firestoreService = FirestoreService();
  bool _isSearchMode = false;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  int _selectedSearchTab = 0;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<_ChatRoom> _filterChatRooms(List<_ChatRoom> chatRooms) {
    if (_searchQuery.isEmpty) return chatRooms;
    return chatRooms.where((room) {
      return room.memberName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          room.lastMessage.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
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

  List<Member> _getFilteredMembers(List<Member> members) {
    if (_searchQuery.isEmpty) return members;
    return members.where((m) {
      return m.name.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // 앱 스타일에 맞춘 헤더
          _buildHeader(),
          // 검색 모드 또는 일반 모드
          Expanded(
            child: _isSearchMode ? _buildSearchView() : _buildMainView(),
          ),
        ],
      ),
    );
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
              // 프로필 아이콘 - 클릭 시 설정 화면으로 이동
              GestureDetector(
                onTap: () => GoRouter.of(context).push(AppRoutes.settings),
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

  Widget _buildMembersList() {
    final members = ref.watch(membersProvider);

    if (members.isEmpty) {
      return const SizedBox.shrink();
    }

    // 연결된 회원을 먼저, 미연결 회원은 뒤에 정렬
    final sortedMembers = [...members]..sort((a, b) {
      if (a.isLinked && !b.isLinked) return -1;
      if (!a.isLinked && b.isLinked) return 1;
      return a.name.compareTo(b.name);
    });

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              '회원',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 90,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: sortedMembers.length,
              itemBuilder: (context, index) {
                final member = sortedMembers[index];
                return _MemberAvatarWithStatus(
                  name: member.name,
                  isLinked: member.isLinked,
                  onTap: () => _handleMemberTap(member),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _handleMemberTap(Member member) {
    if (member.isLinked) {
      // 연결된 회원: 채팅방 열기
      _openChatWithMember(member.userId!, member.name);
    } else {
      // 미연결 회원: 초대 코드 공유 다이얼로그
      _showInviteDialog(member);
    }
  }

  void _showInviteDialog(Member member) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _InviteCodeBottomSheet(
        member: member,
        onShare: () => _shareInviteCode(member),
        onCopy: () => _copyInviteCode(member),
      ),
    );
  }

  void _shareInviteCode(Member member) {
    Navigator.pop(context);
    if (member.hasInviteCode) {
      SharePlus.instance.share(
        ShareParams(
          text: 'PT MATE 앱에서 ${member.name}님을 초대합니다!\n\n초대코드: ${member.inviteCode}\n\n앱 다운로드 후 초대코드를 입력해주세요.',
          subject: 'PT MATE 초대',
        ),
      );
    }
  }

  void _copyInviteCode(Member member) {
    Navigator.pop(context);
    if (member.hasInviteCode) {
      Clipboard.setData(ClipboardData(text: member.inviteCode!));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('초대코드가 복사되었습니다'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Widget _buildMainView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 검색바 (통합)
        Padding(
          padding: const EdgeInsets.all(16),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() {
                _searchQuery = v;
                if (v.isNotEmpty) {
                  _isSearchMode = true;
                }
              }),
              onTap: () => setState(() => _isSearchMode = true),
              decoration: InputDecoration(
                hintText: '검색',
                hintStyle: const TextStyle(color: AppColors.textTertiary),
                prefixIcon: const Icon(Icons.search, color: AppColors.textTertiary),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close, color: AppColors.textTertiary),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _searchQuery = '';
                            _isSearchMode = false;
                          });
                        },
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ),
        // 회원 목록 (가로 스크롤) - 클릭 시 해당 사람의 DM방으로 이동
        _buildMembersList(),
        const Divider(height: 1),
        // 채팅 목록
        Expanded(
          child: _buildChatList(),
        ),
      ],
    );
  }

  Widget _buildSearchView() {
    final searchTabs = ['최근', 'DM'];

    return Column(
      children: [
        // 검색 헤더
        Container(
          color: AppColors.surface,
          child: SafeArea(
            top: false,
            bottom: false,
            child: Column(
              children: [
                // 검색바
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: TextField(
                            controller: _searchController,
                            autofocus: true,
                            onChanged: (v) => setState(() => _searchQuery = v),
                            decoration: InputDecoration(
                              hintText: '검색',
                              hintStyle: const TextStyle(color: AppColors.textTertiary),
                              prefixIcon: const Icon(Icons.search, color: AppColors.textTertiary),
                              suffixIcon: _searchQuery.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.close, color: AppColors.textTertiary),
                                      onPressed: () {
                                        _searchController.clear();
                                        setState(() => _searchQuery = '');
                                      },
                                    )
                                  : null,
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _isSearchMode = false;
                            _searchQuery = '';
                            _searchController.clear();
                          });
                        },
                        child: const Text(
                          '취소',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // 탭 (최근, DM만)
                Container(
                  height: 44,
                  padding: const EdgeInsets.only(bottom: 8),
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: searchTabs.length,
                    itemBuilder: (context, index) {
                      final isSelected = _selectedSearchTab == index;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedSearchTab = index),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: isSelected ? AppColors.primary : AppColors.background,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isSelected ? AppColors.primary : AppColors.border,
                              ),
                            ),
                            child: Text(
                              searchTabs[index],
                              style: TextStyle(
                                fontSize: 14,
                                color: isSelected ? Colors.white : AppColors.textSecondary,
                                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
        // 검색 결과
        Expanded(
          child: Container(
            color: AppColors.background,
            child: _buildSearchResults(),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchResults() {
    final user = ref.watch(currentUserProvider);
    if (user == null) {
      return const Center(child: Text('로그인이 필요합니다'));
    }

    if (_selectedSearchTab == 1) {
      // DM 탭 - 최근 대화
      return StreamBuilder<List<Map<String, dynamic>>>(
        stream: _firestoreService.trainerChatRoomsStream(user.id),
        builder: (context, snapshot) {
          final chatRoomsData = snapshot.data ?? [];
          final chatRooms = chatRoomsData.map((data) => _ChatRoom(
            id: data['id'] ?? '',
            memberId: data['memberId'] ?? '',
            memberName: data['memberName'] ?? '회원',
            lastMessage: data['lastMessage'] ?? '',
            lastMessageTime: _formatTime(data['lastMessageTime']),
            unreadCount: data['unreadCountTrainer'] ?? 0,
            memberImageUrl: '',
          )).toList();

          final filteredRooms = _filterChatRooms(chatRooms);

          return ListView(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Text(
                  '최근 대화',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              ...filteredRooms.map((room) => _SearchResultTile(
                icon: Icons.person,
                title: room.memberName,
                subtitle: room.lastMessage,
                onTap: () => _openChat(room.id, room.memberId, room.memberName),
              )),
            ],
          );
        },
      );
    }

    // 최근 탭 - 사람 검색 (membersProvider에서 회원 목록 가져오기)
    final members = ref.watch(membersProvider);
    final filteredMembers = _getFilteredMembers(members);

    // 연결된 회원을 먼저, 미연결 회원은 뒤에 정렬
    final sortedMembers = [...filteredMembers]..sort((a, b) {
      if (a.isLinked && !b.isLinked) return -1;
      if (!a.isLinked && b.isLinked) return 1;
      return a.name.compareTo(b.name);
    });

    return ListView(
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            '회원',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        // 회원 목록 (연결/미연결 구분)
        ...sortedMembers.map((member) => _MemberSearchTileWithStatus(
          member: member,
          onTap: () => _handleMemberTap(member),
        )),
        if (sortedMembers.isEmpty && _searchQuery.isNotEmpty)
          Padding(
            padding: const EdgeInsets.all(32),
            child: Center(
              child: Text(
                '\'$_searchQuery\'에 대한 검색 결과가 없습니다',
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildChatList() {
    final user = ref.watch(currentUserProvider);
    if (user == null) {
      return _buildEmptyState();
    }

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: _firestoreService.trainerChatRoomsStream(user.id),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final chatRoomsData = snapshot.data ?? [];

        if (chatRoomsData.isEmpty) {
          return _buildEmptyState();
        }

        final chatRooms = chatRoomsData.map((data) => _ChatRoom(
          id: data['id'] ?? '',
          memberId: data['memberId'] ?? '',
          memberName: data['memberName'] ?? '회원',
          lastMessage: data['lastMessage'] ?? '',
          lastMessageTime: _formatTime(data['lastMessageTime']),
          unreadCount: data['unreadCountTrainer'] ?? 0,
          memberImageUrl: '',
        )).toList();

        final filteredRooms = _filterChatRooms(chatRooms);

        return ListView.builder(
          itemCount: filteredRooms.length,
          itemBuilder: (context, index) {
            final room = filteredRooms[index];
            return _ChatRoomTile(
              room: room,
              onTap: () => _openChat(room.id, room.memberId, room.memberName),
            );
          },
        );
      },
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
            '회원과 대화를 시작해보세요',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }

  void _openChat(String chatRoomId, String memberId, String memberName) {
    context.push(AppRoutes.trainerChatRoomPath(chatRoomId));
  }

  // 회원 목록에서 채팅 시작 (채팅방이 없을 수 있음)
  Future<void> _openChatWithMember(String memberId, String memberName) async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    // 채팅방 가져오거나 생성
    final chatRoomId = await _firestoreService.getOrCreateChatRoom(
      trainerId: user.id,
      memberId: memberId,
      trainerName: user.name,
      memberName: memberName,
    );

    if (mounted) {
      context.push(AppRoutes.trainerChatRoomPath(chatRoomId));
    }
  }
}

class _MemberAvatarWithStatus extends StatelessWidget {
  final String name;
  final bool isLinked;
  final VoidCallback onTap;

  const _MemberAvatarWithStatus({
    required this.name,
    required this.isLinked,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: isLinked
                      ? AppColors.primary.withValues(alpha: 0.1)
                      : Colors.grey.withValues(alpha: 0.15),
                  child: Text(
                    name.isNotEmpty ? name[0] : '?',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: isLinked ? AppColors.primary : Colors.grey,
                    ),
                  ),
                ),
                if (!isLinked)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: Colors.orange,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Icon(
                        Icons.link_off,
                        size: 10,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            SizedBox(
              width: 56,
              child: Text(
                name,
                style: TextStyle(
                  fontSize: 12,
                  color: isLinked ? AppColors.textSecondary : Colors.grey,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (!isLinked)
              const Text(
                '미연결',
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.orange,
                  fontWeight: FontWeight.w500,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ChatRoomTile extends StatelessWidget {
  final _ChatRoom room;
  final VoidCallback onTap;

  const _ChatRoomTile({required this.room, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 프로필 이미지
            CircleAvatar(
              radius: 22,
              backgroundColor: AppColors.primary.withValues(alpha: 0.1),
              child: Text(
                room.memberName.isNotEmpty ? room.memberName[0] : '?',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(width: 12),
            // 내용
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          room.memberName,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: room.unreadCount > 0 ? FontWeight.w600 : FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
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

class _SearchResultTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SearchResultTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: AppColors.primary.withValues(alpha: 0.1),
        child: Icon(icon, color: AppColors.primary),
      ),
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: subtitle.isNotEmpty
          ? Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.textSecondary),
            )
          : null,
      onTap: onTap,
    );
  }
}

class _ChatRoom {
  final String id;
  final String memberId;
  final String memberName;
  final String lastMessage;
  final String lastMessageTime;
  final int unreadCount;
  final String memberImageUrl;

  _ChatRoom({
    required this.id,
    required this.memberId,
    required this.memberName,
    required this.lastMessage,
    required this.lastMessageTime,
    required this.unreadCount,
    required this.memberImageUrl,
  });
}

// 연결 상태가 표시되는 회원 검색 결과 타일
class _MemberSearchTileWithStatus extends StatelessWidget {
  final Member member;
  final VoidCallback onTap;

  const _MemberSearchTileWithStatus({required this.member, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Stack(
        children: [
          CircleAvatar(
            backgroundColor: member.isLinked
                ? AppColors.primary.withValues(alpha: 0.1)
                : Colors.grey.withValues(alpha: 0.15),
            child: Text(
              member.name.isNotEmpty ? member.name[0] : '?',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: member.isLinked ? AppColors.primary : Colors.grey,
              ),
            ),
          ),
          if (!member.isLinked)
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: Colors.orange,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
                child: const Icon(
                  Icons.link_off,
                  size: 8,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
      title: Row(
        children: [
          Text(
            member.name,
            style: TextStyle(
              color: member.isLinked ? AppColors.textPrimary : Colors.grey,
            ),
          ),
          if (!member.isLinked) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                '앱 미연결',
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.orange,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ],
      ),
      subtitle: Text(
        member.isLinked ? member.goal.label : '초대코드를 공유해주세요',
        style: TextStyle(
          fontSize: 12,
          color: member.isLinked ? AppColors.textSecondary : Colors.orange,
        ),
      ),
      trailing: member.isLinked
          ? const Icon(Icons.chat_bubble_outline, color: AppColors.primary, size: 20)
          : const Icon(Icons.share, color: Colors.orange, size: 20),
      onTap: onTap,
    );
  }
}

// 초대코드 공유 바텀시트
class _InviteCodeBottomSheet extends StatelessWidget {
  final Member member;
  final VoidCallback onShare;
  final VoidCallback onCopy;

  const _InviteCodeBottomSheet({
    required this.member,
    required this.onShare,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 핸들바
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),
          // 아이콘
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Colors.orange.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person_add_alt_1,
              size: 32,
              color: Colors.orange,
            ),
          ),
          const SizedBox(height: 16),
          // 제목
          Text(
            '${member.name}님 초대하기',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            '회원이 앱에 가입하고 초대코드를 입력하면\nDM으로 대화할 수 있습니다.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 24),
          // 초대코드 표시
          if (member.hasInviteCode) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.vpn_key, color: AppColors.primary, size: 20),
                  const SizedBox(width: 12),
                  Text(
                    member.inviteCode!,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // 버튼들
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onCopy,
                    icon: const Icon(Icons.copy),
                    label: const Text('복사'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: const BorderSide(color: AppColors.border),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onShare,
                    icon: const Icon(Icons.share),
                    label: const Text('공유하기'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
          ] else ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, color: Colors.red, size: 20),
                  SizedBox(width: 8),
                  Text(
                    '초대코드가 아직 생성되지 않았습니다',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
            ),
          ],
          SizedBox(height: MediaQuery.of(context).padding.bottom + 8),
        ],
      ),
    );
  }
}

// 이름을 전달받는 채팅방 화면
class _ChatRoomScreenWithName extends ConsumerStatefulWidget {
  final String chatRoomId;
  final String memberId;
  final String memberName;

  const _ChatRoomScreenWithName({
    required this.chatRoomId,
    required this.memberId,
    required this.memberName,
  });

  @override
  ConsumerState<_ChatRoomScreenWithName> createState() => _ChatRoomScreenWithNameState();
}

class _ChatRoomScreenWithNameState extends ConsumerState<_ChatRoomScreenWithName> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  final _firestoreService = FirestoreService();

  @override
  void initState() {
    super.initState();
    // 읽음 처리
    _firestoreService.markMessagesAsRead(widget.chatRoomId, true);
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    final user = ref.read(currentUserProvider);
    if (user == null) return;

    _messageController.clear();

    await _firestoreService.sendMessage(
      chatRoomId: widget.chatRoomId,
      senderId: user.id,
      content: text,
      isTrainer: true,
    );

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
      return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(widget.memberName),
        actions: [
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
              stream: _firestoreService.messagesStream(widget.chatRoomId),
              builder: (context, snapshot) {
                final messages = snapshot.data ?? [];

                if (messages.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.chat_bubble_outline,
                          size: 48,
                          color: Colors.grey[300],
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          '대화를 시작해보세요',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (_scrollController.hasClients) {
                    _scrollController.jumpTo(
                      _scrollController.position.maxScrollExtent,
                    );
                  }
                });

                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final msg = messages[index];
                    final isMe = msg['senderId'] == user?.id;
                    return _MessageBubble(
                      message: _Message(
                        id: msg['id'] ?? '',
                        content: msg['content'] ?? '',
                        isMe: isMe,
                        timestamp: _formatMessageTime(msg['createdAt']),
                      ),
                      memberName: widget.memberName,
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
                  onPressed: () {},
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
  final String memberName;

  const _MessageBubble({required this.message, required this.memberName});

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
                memberName.isNotEmpty ? memberName[0] : '?',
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
