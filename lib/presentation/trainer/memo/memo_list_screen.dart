import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';

class MemoListScreen extends ConsumerStatefulWidget {
  final String? initialMemoId;

  const MemoListScreen({super.key, this.initialMemoId});

  @override
  ConsumerState<MemoListScreen> createState() => _MemoListScreenState();
}

class _MemoListScreenState extends ConsumerState<MemoListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  // 샘플 메모 데이터 - 운동 관련 메모만
  final List<_Memo> _memos = [
    _Memo(
      id: '1',
      title: '홍길동 어깨 재활 주의사항',
      content: '우측 회전근개 약함, 오버헤드 프레스 금지\n숄더 프레스시 가벼운 무게로 시작\n스트레칭 필수',
      date: DateTime(2026, 1, 10),
      isPinned: true,
      linkedMember: '홍길동',
    ),
    _Memo(
      id: '2',
      title: '김철수 벌크업 식단 추천',
      content: '단백질 위주, 탄수화물 섭취량 증가\n하루 3000kcal 목표\n운동 후 단백질 섭취 필수',
      date: DateTime(2026, 1, 8),
      isPinned: true,
      linkedMember: '김철수',
    ),
    _Memo(
      id: '3',
      title: '이영희 다이어트 진행상황',
      content: '체중 3kg 감량 성공\n유산소 운동 주 3회 권장\n탄수화물 섭취 제한 중',
      date: DateTime(2026, 1, 5),
      isPinned: false,
      linkedMember: '이영희',
    ),
    _Memo(
      id: '4',
      title: '박민수 체형교정 프로그램',
      content: '거북목 교정 운동 필수\n코어 운동 강화\n자세 교정 스트레칭 매일 실시',
      date: DateTime(2025, 12, 20),
      isPinned: false,
      linkedMember: '박민수',
    ),
    _Memo(
      id: '5',
      title: '전체 회원 공지사항',
      content: '1월 설 연휴 휴무 안내\n1/28 ~ 1/30 휴무\n개인 운동 권장',
      date: DateTime(2025, 12, 15),
      isPinned: false,
    ),
    _Memo(
      id: '6',
      title: '신규 운동 루틴 아이디어',
      content: '초보자용 전신 운동 루틴 개발\n30분 구성\n기구 없이 가능한 홈트레이닝',
      date: DateTime(2025, 11, 28),
      isPinned: false,
    ),
  ];

  @override
  void initState() {
    super.initState();
    // 초기 메모 ID가 있으면 해당 메모를 자동으로 열기
    if (widget.initialMemoId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final memo = _memos.firstWhere(
          (m) => m.id == widget.initialMemoId,
          orElse: () => _memos.first,
        );
        _openMemoDetail(memo);
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<_Memo> get _filteredMemos {
    if (_searchQuery.isEmpty) return _memos;
    return _memos.where((memo) {
      return memo.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          memo.content.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
  }

  List<_Memo> get _pinnedMemos =>
      _filteredMemos.where((m) => m.isPinned).toList();

  // 월별로 그룹화
  Map<String, List<_Memo>> get _groupedMemos {
    final unpinned = _filteredMemos.where((m) => !m.isPinned).toList();
    final groups = <String, List<_Memo>>{};

    for (final memo in unpinned) {
      final year = memo.date.year;
      final month = memo.date.month;
      final groupKey = '$year년 $month월';

      groups.putIfAbsent(groupKey, () => []);
      groups[groupKey]!.add(memo);
    }

    // 날짜순 정렬
    for (final key in groups.keys) {
      groups[key]!.sort((a, b) => b.date.compareTo(a.date));
    }

    return groups;
  }

  void _togglePin(_Memo memo) {
    setState(() {
      final index = _memos.indexWhere((m) => m.id == memo.id);
      if (index != -1) {
        _memos[index] = _Memo(
          id: memo.id,
          title: memo.title,
          content: memo.content,
          date: memo.date,
          isPinned: !memo.isPinned,
          linkedMember: memo.linkedMember,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 헤더
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 20, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios, size: 20),
                    onPressed: () => context.pop(),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: () => _createNewMemo(),
                  ),
                ],
              ),
            ),

            // 타이틀
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                '메모장',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                '${_memos.length}개의 메모',
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 검색바
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _searchQuery = value),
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
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 메모 리스트
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  // 고정된 메모
                  if (_pinnedMemos.isNotEmpty) ...[
                    _buildSectionHeader('고정된 메모', showArrow: true),
                    ..._pinnedMemos.map((memo) => _MemoCard(
                      memo: memo,
                      onTap: () => _openMemoDetail(memo),
                      onTogglePin: () => _togglePin(memo),
                    )),
                    const SizedBox(height: 24),
                  ],

                  // 월별 메모
                  ..._groupedMemos.entries.map((entry) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionHeader(entry.key),
                      ...entry.value.map((memo) => _MemoCard(
                        memo: memo,
                        onTap: () => _openMemoDetail(memo),
                        onTogglePin: () => _togglePin(memo),
                      )),
                      const SizedBox(height: 24),
                    ],
                  )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, {bool showArrow = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (showArrow)
            const Icon(Icons.keyboard_arrow_down, color: AppColors.textSecondary),
        ],
      ),
    );
  }

  void _openMemoDetail(_Memo memo) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _MemoEditSheet(
        memo: memo,
        onSave: (updatedMemo) {
          setState(() {
            final index = _memos.indexWhere((m) => m.id == memo.id);
            if (index != -1) {
              _memos[index] = updatedMemo;
            }
          });
        },
        onTogglePin: () => _togglePin(memo),
      ),
    );
  }

  void _createNewMemo() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _MemoEditSheet(
        onSave: (newMemo) {
          setState(() {
            _memos.insert(0, newMemo);
          });
        },
      ),
    );
  }
}

class _MemoCard extends StatelessWidget {
  final _Memo memo;
  final VoidCallback onTap;
  final VoidCallback onTogglePin;

  const _MemoCard({
    required this.memo,
    required this.onTap,
    required this.onTogglePin,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 2),
      child: InkWell(
        onTap: onTap,
        onLongPress: () => _showContextMenu(context),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (memo.isPinned)
                    const Padding(
                      padding: EdgeInsets.only(right: 8),
                      child: Icon(Icons.push_pin, size: 16, color: AppColors.warning),
                    ),
                  Expanded(
                    child: Text(
                      memo.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              if (memo.content.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  memo.content,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: 4),
              Row(
                children: [
                  Text(
                    _formatDate(memo.date),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textTertiary,
                    ),
                  ),
                  if (memo.linkedMember != null) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        memo.linkedMember!,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showContextMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(
                memo.isPinned ? Icons.push_pin_outlined : Icons.push_pin,
                color: AppColors.warning,
              ),
              title: Text(memo.isPinned ? '고정 해제' : '고정'),
              onTap: () {
                Navigator.pop(context);
                onTogglePin();
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: AppColors.error),
              title: const Text('삭제'),
              onTap: () {
                Navigator.pop(context);
                // 삭제 로직
              },
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.year}. ${date.month}. ${date.day}.';
  }
}

class _MemoEditSheet extends StatefulWidget {
  final _Memo? memo;
  final Function(_Memo) onSave;
  final VoidCallback? onTogglePin;

  const _MemoEditSheet({
    this.memo,
    required this.onSave,
    this.onTogglePin,
  });

  @override
  State<_MemoEditSheet> createState() => _MemoEditSheetState();
}

class _MemoEditSheetState extends State<_MemoEditSheet> {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  String? _selectedMember;
  bool _isPinned = false;

  final List<String> _members = ['홍길동', '김철수', '이영희', '박민수'];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.memo?.title ?? '');
    _contentController = TextEditingController(text: widget.memo?.content ?? '');
    _selectedMember = widget.memo?.linkedMember;
    _isPinned = widget.memo?.isPinned ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.memo != null;

    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // 핸들
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // 헤더
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(isEditing ? '완료' : '취소'),
                  ),
                  Text(
                    isEditing ? '메모 편집' : '새로운 메모',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Row(
                    children: [
                      if (isEditing)
                        IconButton(
                          icon: Icon(
                            _isPinned ? Icons.push_pin : Icons.push_pin_outlined,
                            color: _isPinned ? AppColors.warning : AppColors.textSecondary,
                          ),
                          onPressed: () {
                            setState(() => _isPinned = !_isPinned);
                          },
                        ),
                      TextButton(
                        onPressed: () {
                          if (_titleController.text.isNotEmpty) {
                            final newMemo = _Memo(
                              id: widget.memo?.id ?? DateTime.now().toString(),
                              title: _titleController.text,
                              content: _contentController.text,
                              date: DateTime.now(),
                              isPinned: _isPinned,
                              linkedMember: _selectedMember,
                            );
                            widget.onSave(newMemo);
                            Navigator.pop(context);
                          }
                        },
                        child: const Text('저장'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // 입력 폼
            Expanded(
              child: SingleChildScrollView(
                controller: scrollController,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _titleController,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                      decoration: const InputDecoration(
                        hintText: '제목',
                        hintStyle: TextStyle(
                          color: AppColors.textTertiary,
                          fontWeight: FontWeight.bold,
                        ),
                        border: InputBorder.none,
                      ),
                    ),
                    if (isEditing)
                      Text(
                        _formatFullDate(widget.memo!.date),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textTertiary,
                        ),
                      ),
                    const Divider(),
                    TextField(
                      controller: _contentController,
                      maxLines: null,
                      minLines: 10,
                      style: const TextStyle(fontSize: 16, height: 1.6),
                      decoration: const InputDecoration(
                        hintText: '내용을 입력하세요...',
                        hintStyle: TextStyle(color: AppColors.textTertiary),
                        border: InputBorder.none,
                      ),
                    ),
                    const SizedBox(height: 32),
                    const Divider(),
                    const SizedBox(height: 16),
                    const Text(
                      '회원 태그 (선택)',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildMemberChip(null, '+ 추가'),
                        ..._members.take(3).map((m) => _buildMemberChip(m, m)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMemberChip(String? member, String label) {
    final isSelected = _selectedMember == member;
    final isAddButton = member == null;

    return InkWell(
      onTap: () {
        if (isAddButton) {
          _showMemberPicker();
        } else {
          setState(() {
            _selectedMember = isSelected ? null : member;
          });
        }
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary
              : isAddButton
                  ? AppColors.surface
                  : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: isSelected ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }

  void _showMemberPicker() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '회원 선택',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...(_members.map((member) => ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                child: const Icon(Icons.person, color: AppColors.primary),
              ),
              title: Text(member),
              onTap: () {
                setState(() => _selectedMember = member);
                Navigator.pop(context);
              },
            ))),
          ],
        ),
      ),
    );
  }

  String _formatFullDate(DateTime date) {
    return '${date.year}년 ${date.month}월 ${date.day}일 ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}

class _Memo {
  final String id;
  final String title;
  final String content;
  final DateTime date;
  final bool isPinned;
  final String? linkedMember;

  _Memo({
    required this.id,
    required this.title,
    required this.content,
    required this.date,
    required this.isPinned,
    this.linkedMember,
  });
}
