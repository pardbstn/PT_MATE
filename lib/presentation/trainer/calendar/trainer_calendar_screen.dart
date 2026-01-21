import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/extensions/date_extensions.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/schedule.dart' as schedule_model;
import '../../../data/repositories/schedule_repository.dart';
import '../../../providers/auth/auth_provider.dart';
import '../../../providers/members/members_provider.dart';

// 일정 모델
class ScheduleItem {
  final String id;
  final DateTime date;
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final String memberName;
  final String memberId;
  final MemberGoal goal;
  final String? memo;
  final bool isCompleted;
  final String? groupId; // 반복 일정 그룹 ID
  final bool isPT; // PT 일정 여부

  ScheduleItem({
    required this.id,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.memberName,
    required this.memberId,
    required this.goal,
    this.memo,
    this.isCompleted = false,
    this.groupId,
    this.isPT = true, // 기본값 PT 일정
  });

  ScheduleItem copyWith({
    String? id,
    DateTime? date,
    TimeOfDay? startTime,
    TimeOfDay? endTime,
    String? memberName,
    String? memberId,
    MemberGoal? goal,
    String? memo,
    bool? isCompleted,
    String? groupId,
    bool? isPT,
  }) {
    return ScheduleItem(
      id: id ?? this.id,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      memberName: memberName ?? this.memberName,
      memberId: memberId ?? this.memberId,
      goal: goal ?? this.goal,
      memo: memo ?? this.memo,
      isCompleted: isCompleted ?? this.isCompleted,
      groupId: groupId ?? this.groupId,
      isPT: isPT ?? this.isPT,
    );
  }

  String get timeRangeString {
    String formatTime(TimeOfDay t) =>
        '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
    return '${formatTime(startTime)} - ${formatTime(endTime)}';
  }
}

// 일정 상태 관리 (로컬 + Firebase 동기화)
class ScheduleNotifier extends StateNotifier<List<ScheduleItem>> {
  final ScheduleRepository _repository;
  final String? trainerId;

  ScheduleNotifier(this._repository, this.trainerId) : super([]) {
    if (trainerId != null) {
      _loadSchedules();
    }
  }

  // Firebase에서 일정 로드
  Future<void> _loadSchedules() async {
    if (trainerId == null) return;
    try {
      // 현재 월 기준 앞뒤 2달 일정 로드
      final now = DateTime.now();
      final startMonth = DateTime(now.year, now.month - 2, 1);

      final List<schedule_model.Schedule> allSchedules = [];
      for (int i = 0; i < 5; i++) {
        final month = DateTime(startMonth.year, startMonth.month + i, 1);
        final monthSchedules = await _repository.getSchedulesForMonth(trainerId!, month);
        allSchedules.addAll(monthSchedules);
      }

      // Schedule -> ScheduleItem 변환
      state = allSchedules.map((s) => _scheduleToItem(s)).toList();
    } catch (e) {
      // 로드 실패 시 빈 상태 유지
    }
  }

  // Schedule 모델을 ScheduleItem으로 변환
  ScheduleItem _scheduleToItem(schedule_model.Schedule schedule) {
    return ScheduleItem(
      id: schedule.id,
      date: DateTime(schedule.scheduledAt.year, schedule.scheduledAt.month, schedule.scheduledAt.day),
      startTime: TimeOfDay(hour: schedule.scheduledAt.hour, minute: schedule.scheduledAt.minute),
      endTime: TimeOfDay(
        hour: (schedule.scheduledAt.hour + (schedule.duration ~/ 60)) % 24,
        minute: (schedule.scheduledAt.minute + (schedule.duration % 60)) % 60,
      ),
      memberName: '', // Firebase에는 회원이름 없음 - 나중에 조회 필요
      memberId: schedule.memberId,
      goal: MemberGoal.diet, // 기본값
      memo: schedule.note,
      isCompleted: schedule.status == ScheduleStatus.completed,
    );
  }

  // ScheduleItem을 Schedule 모델로 변환
  schedule_model.Schedule _itemToSchedule(ScheduleItem item) {
    final scheduledAt = DateTime(
      item.date.year,
      item.date.month,
      item.date.day,
      item.startTime.hour,
      item.startTime.minute,
    );
    final endMinutes = item.endTime.hour * 60 + item.endTime.minute;
    final startMinutes = item.startTime.hour * 60 + item.startTime.minute;
    final duration = endMinutes >= startMinutes
        ? endMinutes - startMinutes
        : (24 * 60 - startMinutes) + endMinutes;

    return schedule_model.Schedule(
      id: item.id,
      trainerId: trainerId ?? '',
      memberId: item.memberId,
      scheduledAt: scheduledAt,
      duration: duration,
      status: item.isCompleted ? ScheduleStatus.completed : ScheduleStatus.scheduled,
      note: item.memo,
      createdAt: DateTime.now(),
    );
  }

  void addSchedule(ScheduleItem schedule) {
    state = [...state, schedule];
    // Firebase에도 저장
    if (trainerId != null) {
      _repository.addSchedule(_itemToSchedule(schedule));
    }
  }

  void updateSchedule(ScheduleItem updated) {
    state = state.map((s) => s.id == updated.id ? updated : s).toList();
    // Firebase에도 업데이트
    if (trainerId != null) {
      _repository.updateSchedule(_itemToSchedule(updated));
    }
  }

  void deleteSchedule(String id) {
    state = state.where((s) => s.id != id).toList();
    // Firebase에서도 삭제
    if (trainerId != null) {
      _repository.deleteSchedule(id);
    }
  }

  // 그룹 일정 전체 삭제
  void deleteScheduleGroup(String groupId) {
    final schedulesToDelete = state.where((s) => s.groupId == groupId).toList();
    state = state.where((s) => s.groupId != groupId).toList();
    // Firebase에서도 삭제
    if (trainerId != null) {
      for (final schedule in schedulesToDelete) {
        _repository.deleteSchedule(schedule.id);
      }
    }
  }

  // 해당 그룹의 일정 개수 반환
  int getGroupScheduleCount(String? groupId) {
    if (groupId == null) return 1;
    return state.where((s) => s.groupId == groupId).length;
  }

  void toggleComplete(String id) {
    state = state.map((s) {
      if (s.id == id) {
        return s.copyWith(isCompleted: !s.isCompleted);
      }
      return s;
    }).toList();
    // Firebase에도 업데이트
    if (trainerId != null) {
      final schedule = state.firstWhere((s) => s.id == id, orElse: () => state.first);
      if (schedule.isCompleted) {
        _repository.completeSchedule(id);
      } else {
        _repository.updateSchedule(_itemToSchedule(schedule));
      }
    }
  }

  List<ScheduleItem> getSchedulesForDate(DateTime date) {
    return state.where((s) => s.date.isSameDay(date)).toList()..sort((a, b) {
      final aMinutes = a.startTime.hour * 60 + a.startTime.minute;
      final bMinutes = b.startTime.hour * 60 + b.startTime.minute;
      return aMinutes.compareTo(bMinutes);
    });
  }

  bool hasScheduleOnDate(DateTime date) {
    return state.any((s) => s.date.isSameDay(date));
  }

  int getScheduleCountOnDate(DateTime date) {
    return state.where((s) => s.date.isSameDay(date)).length;
  }
}

final scheduleProvider =
    StateNotifierProvider<ScheduleNotifier, List<ScheduleItem>>((ref) {
      final repository = ScheduleRepositoryImpl();
      final authState = ref.watch(authProvider);
      final trainerId = authState.user?.id;
      return ScheduleNotifier(repository, trainerId);
    });

class TrainerCalendarScreen extends ConsumerStatefulWidget {
  const TrainerCalendarScreen({super.key});

  @override
  ConsumerState<TrainerCalendarScreen> createState() =>
      _TrainerCalendarScreenState();
}

class _TrainerCalendarScreenState extends ConsumerState<TrainerCalendarScreen> {
  DateTime _selectedDate = DateTime.now();
  DateTime _focusedMonth = DateTime.now();
  DateTime _focusedWeek = DateTime.now();
  bool _isWeekView = false;

  late PageController _monthPageController;
  late PageController _weekPageController;

  @override
  void initState() {
    super.initState();
    _monthPageController = PageController(initialPage: 1000);
    _weekPageController = PageController(initialPage: 1000);
  }

  @override
  void dispose() {
    _monthPageController.dispose();
    _weekPageController.dispose();
    super.dispose();
  }

  DateTime _getMonthFromPage(int page) {
    final diff = page - 1000;
    return DateTime(DateTime.now().year, DateTime.now().month + diff);
  }

  DateTime _getWeekFromPage(int page) {
    final diff = page - 1000;
    return DateTime.now().add(Duration(days: diff * 7));
  }

  @override
  Widget build(BuildContext context) {
    // watch를 통해 상태 변경 감지
    ref.watch(scheduleProvider);
    final schedulesForSelectedDate = ref
        .read(scheduleProvider.notifier)
        .getSchedulesForDate(_selectedDate);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            if (_isWeekView)
              Expanded(child: _buildWeekViewWithSwipe())
            else ...[
              _buildMonthViewWithSwipe(),
              const Divider(height: 1),
              Expanded(child: _buildScheduleList(schedulesForSelectedDate)),
            ],
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddScheduleDialog(),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => _showMonthPicker(),
            child: Row(
              children: [
                Text(
                  _isWeekView
                      ? '${_focusedWeek.year}년 ${_focusedWeek.month}월'
                      : '${_focusedMonth.year}년 ${_focusedMonth.month}월',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.keyboard_arrow_down, size: 24),
              ],
            ),
          ),
          const Spacer(),
          // 오늘 버튼
          TextButton(
            onPressed: () {
              setState(() {
                _selectedDate = DateTime.now();
                _focusedMonth = DateTime.now();
                _focusedWeek = DateTime.now();
              });
            },
            child: const Text('오늘'),
          ),
          // 뷰 전환 버튼
          IconButton(
            icon: Icon(
              _isWeekView ? Icons.calendar_month : Icons.view_week,
              size: 24,
            ),
            onPressed: () => setState(() => _isWeekView = !_isWeekView),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthViewWithSwipe() {
    return SizedBox(
      height: 340,
      child: PageView.builder(
        controller: _monthPageController,
        onPageChanged: (page) {
          setState(() {
            _focusedMonth = _getMonthFromPage(page);
          });
        },
        itemBuilder: (context, page) {
          final month = _getMonthFromPage(page);
          return _buildMonthView(month);
        },
      ),
    );
  }

  Widget _buildMonthView(DateTime month) {
    return Column(
      children: [
        _buildWeekdayHeader(),
        Expanded(child: _buildCalendarGrid(month)),
      ],
    );
  }

  Widget _buildWeekdayHeader() {
    const weekdays = ['일', '월', '화', '수', '목', '금', '토'];
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: weekdays.asMap().entries.map((entry) {
          final index = entry.key;
          final day = entry.value;
          final isWeekend = index == 0 || index == 6;
          return Expanded(
            child: Center(
              child: Text(
                day,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: isWeekend
                      ? (index == 0 ? AppColors.error : Colors.blue)
                      : AppColors.textSecondary,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCalendarGrid(DateTime month) {
    final firstDay = DateTime(month.year, month.month, 1);
    final lastDay = DateTime(month.year, month.month + 1, 0);
    final startingWeekday = firstDay.weekday % 7;
    final daysInMonth = lastDay.day;

    final prevMonth = DateTime(month.year, month.month - 1);
    final daysInPrevMonth = DateTime(
      prevMonth.year,
      prevMonth.month + 1,
      0,
    ).day;

    final totalCells = ((startingWeekday + daysInMonth + 6) ~/ 7) * 7;

    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        childAspectRatio: 1.0,
      ),
      itemCount: totalCells,
      itemBuilder: (context, index) {
        final dayOffset = index - startingWeekday;
        int day;
        bool isCurrentMonth = true;
        DateTime date;

        if (dayOffset < 0) {
          day = daysInPrevMonth + dayOffset + 1;
          isCurrentMonth = false;
          date = DateTime(month.year, month.month - 1, day);
        } else if (dayOffset >= daysInMonth) {
          day = dayOffset - daysInMonth + 1;
          isCurrentMonth = false;
          date = DateTime(month.year, month.month + 1, day);
        } else {
          day = dayOffset + 1;
          date = DateTime(month.year, month.month, day);
        }

        final isSelected = date.isSameDay(_selectedDate);
        final isToday = date.isToday;
        final hasSchedule = ref
            .read(scheduleProvider.notifier)
            .hasScheduleOnDate(date);
        final scheduleCount = ref
            .read(scheduleProvider.notifier)
            .getScheduleCountOnDate(date);
        final isWeekend = index % 7 == 0 || index % 7 == 6;

        return GestureDetector(
          onTap: () => setState(() => _selectedDate = date),
          child: Container(
            margin: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.primary
                  : isToday
                  ? AppColors.primary.withValues(alpha: 0.1)
                  : null,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$day',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                    color: isSelected
                        ? Colors.white
                        : !isCurrentMonth
                        ? AppColors.textTertiary
                        : isWeekend && index % 7 == 0
                        ? AppColors.error
                        : isWeekend
                        ? Colors.blue
                        : AppColors.textPrimary,
                  ),
                ),
                if (hasSchedule) ...[
                  const SizedBox(height: 2),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      scheduleCount > 3 ? 3 : scheduleCount,
                      (i) => Container(
                        width: 5,
                        height: 5,
                        margin: const EdgeInsets.symmetric(horizontal: 1),
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.white : AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildScheduleList(List<ScheduleItem> schedules) {
    final dateString =
        '${_selectedDate.month}월 ${_selectedDate.day}일 (${_getWeekdayName(_selectedDate.weekday)})';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Text(
                dateString,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 8),
              if (schedules.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${schedules.length}건',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: schedules.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.event_available,
                        size: 48,
                        color: AppColors.textTertiary.withValues(alpha: 0.5),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        '등록된 일정이 없습니다',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textTertiary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextButton.icon(
                        onPressed: () => _showAddScheduleDialog(),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('일정 추가'),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: schedules.length,
                  itemBuilder: (context, index) {
                    return _ScheduleCard(
                      schedule: schedules[index],
                      onTap: () => _showScheduleDetailDialog(schedules[index]),
                    );
                  },
                ),
        ),
      ],
    );
  }

  String _getWeekdayName(int weekday) {
    const names = ['월', '화', '수', '목', '금', '토', '일'];
    return names[weekday - 1];
  }

  Widget _buildWeekViewWithSwipe() {
    return PageView.builder(
      controller: _weekPageController,
      onPageChanged: (page) {
        setState(() {
          _focusedWeek = _getWeekFromPage(page);
        });
      },
      itemBuilder: (context, page) {
        final weekStart = _getWeekFromPage(page);
        return _buildWeekView(weekStart);
      },
    );
  }

  Widget _buildWeekView(DateTime weekStart) {
    final sunday = weekStart.subtract(Duration(days: weekStart.weekday % 7));

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            children: [
              const SizedBox(width: 50),
              ...List.generate(7, (index) {
                final date = sunday.add(Duration(days: index));
                final isToday = date.isToday;
                final isSelected = date.isSameDay(_selectedDate);
                const weekdayNames = ['일', '월', '화', '수', '목', '금', '토'];
                final hasSchedule = ref
                    .read(scheduleProvider.notifier)
                    .hasScheduleOnDate(date);
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedDate = date),
                    child: Column(
                      children: [
                        Text(
                          weekdayNames[index],
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: index == 0
                                ? AppColors.error
                                : index == 6
                                ? Colors.blue
                                : AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primary
                                : isToday
                                ? AppColors.primary.withValues(alpha: 0.1)
                                : null,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '${date.day}',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: isToday
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: isSelected
                                    ? Colors.white
                                    : AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                        if (hasSchedule)
                          Container(
                            margin: const EdgeInsets.only(top: 2),
                            width: 4,
                            height: 4,
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(child: SingleChildScrollView(child: _buildTimeGrid(sunday))),
      ],
    );
  }

  Widget _buildTimeGrid(DateTime sunday) {
    // 6시~다음날 5시까지 (24시간)
    final hours = List.generate(24, (i) => (i + 6) % 24); // 6,7,...,23,0,1,2,3,4,5
    final schedules = ref.watch(scheduleProvider);

    return Container(
      margin: const EdgeInsets.all(8),
      child: Column(
        children: hours.map((hour) {
          return Container(
            height: 50,
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: AppColors.border.withValues(alpha: 0.5),
                  width: 0.5,
                ),
              ),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 50,
                  child: Center(
                    child: Text(
                      '${hour.toString().padLeft(2, '0')}:00',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ),
                ),
                ...List.generate(7, (dayIndex) {
                  final date = sunday.add(Duration(days: dayIndex));
                  final schedulesAtTime = schedules.where((s) {
                    return s.date.isSameDay(date) && s.startTime.hour == hour;
                  }).toList();

                  return Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border(
                          left: BorderSide(
                            color: AppColors.border.withValues(alpha: 0.5),
                            width: 0.5,
                          ),
                        ),
                      ),
                      child: schedulesAtTime.isNotEmpty
                          ? GestureDetector(
                              onTap: () => _showScheduleDetailDialog(
                                schedulesAtTime.first,
                              ),
                              child: Container(
                                margin: const EdgeInsets.all(1),
                                padding: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  color: schedulesAtTime.first.isCompleted
                                      ? AppColors.success.withValues(alpha: 0.2)
                                      : _getGoalColor(
                                          schedulesAtTime.first.goal,
                                        ).withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(
                                    color: schedulesAtTime.first.isCompleted
                                        ? AppColors.success
                                        : _getGoalColor(
                                            schedulesAtTime.first.goal,
                                          ),
                                    width: 1,
                                  ),
                                ),
                                child: Text(
                                  schedulesAtTime.first.memberName,
                                  style: TextStyle(
                                    fontSize: 9,
                                    color: schedulesAtTime.first.isCompleted
                                        ? AppColors.success
                                        : _getGoalColor(
                                            schedulesAtTime.first.goal,
                                          ),
                                    fontWeight: FontWeight.w500,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                          : null,
                    ),
                  );
                }),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Color _getGoalColor(MemberGoal goal) {
    switch (goal) {
      case MemberGoal.diet:
        return Colors.orange;
      case MemberGoal.bulk:
        return Colors.blue;
      case MemberGoal.rehab:
        return Colors.green;
      case MemberGoal.posture:
        return Colors.purple;
      case MemberGoal.etc:
        return Colors.teal;
    }
  }

  void _showMonthPicker() {
    showModalBottomSheet(
      context: context,
      isDismissible: true,
      enableDrag: true,
      useRootNavigator: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (dialogContext) => Container(
        height: 350,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () {
                    setState(() {
                      _focusedMonth = DateTime(
                        _focusedMonth.year - 1,
                        _focusedMonth.month,
                      );
                    });
                    Navigator.pop(dialogContext);
                    _showMonthPicker();
                  },
                ),
                Text(
                  '${_focusedMonth.year}년',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () {
                    setState(() {
                      _focusedMonth = DateTime(
                        _focusedMonth.year + 1,
                        _focusedMonth.month,
                      );
                    });
                    Navigator.pop(dialogContext);
                    _showMonthPicker();
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  childAspectRatio: 1.5,
                ),
                itemCount: 12,
                itemBuilder: (_, index) {
                  final month = index + 1;
                  final isSelected = _focusedMonth.month == month;
                  final isCurrentMonth =
                      DateTime.now().month == month &&
                      DateTime.now().year == _focusedMonth.year;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _focusedMonth = DateTime(_focusedMonth.year, month);
                        _focusedWeek = DateTime(_focusedMonth.year, month);
                      });
                      Navigator.pop(dialogContext);
                    },
                    child: Container(
                      margin: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primary
                            : isCurrentMonth
                            ? AppColors.primary.withValues(alpha: 0.1)
                            : null,
                        borderRadius: BorderRadius.circular(12),
                        border: isCurrentMonth && !isSelected
                            ? Border.all(color: AppColors.primary)
                            : null,
                      ),
                      child: Center(
                        child: Text(
                          '$month월',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.normal,
                            color: isSelected
                                ? Colors.white
                                : AppColors.textPrimary,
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
    );
  }

  void _showAddScheduleDialog() {
    DateTime selectedDate = _selectedDate;
    TimeOfDay startTime = const TimeOfDay(hour: 10, minute: 0);
    TimeOfDay endTime = const TimeOfDay(hour: 11, minute: 0);
    final memberNameController = TextEditingController();
    final memoController = TextEditingController();
    MemberGoal? selectedGoal; // null이면 기본값(etc) 사용
    int repeatWeeks = 0; // 0: 반복 없음, 1~12: 주차 반복

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      useRootNavigator: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (dialogContext) => StatefulBuilder(
        builder: (builderContext, setDialogState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(builderContext).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      '일정 추가',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(dialogContext),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // 회원 이름 입력
                const Text(
                  '회원 이름',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: memberNameController,
                  decoration: InputDecoration(
                    hintText: '회원 이름을 입력하세요',
                    prefixIcon: const Icon(Icons.person_outline),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                  ),
                  onChanged: (_) => setDialogState(() {}),
                ),
                const SizedBox(height: 16),

                // 날짜 선택
                const Text(
                  '날짜',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: builderContext,
                      initialDate: selectedDate,
                      firstDate: DateTime.now().subtract(
                        const Duration(days: 365),
                      ),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) {
                      setDialogState(() => selectedDate = picked);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.border),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today, size: 20),
                        const SizedBox(width: 12),
                        Text(
                          '${selectedDate.year}년 ${selectedDate.month}월 ${selectedDate.day}일 (${_getWeekdayName(selectedDate.weekday)})',
                          style: const TextStyle(fontSize: 15),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // 시간 선택
                const Text(
                  '시간',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () async {
                          final picked = await _showCupertinoTimePicker(
                            builderContext,
                            startTime,
                          );
                          if (picked != null) {
                            setDialogState(() {
                              startTime = picked;
                              if (picked.hour >= endTime.hour) {
                                endTime = TimeOfDay(
                                  hour: picked.hour + 1,
                                  minute: picked.minute,
                                );
                              }
                            });
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            border: Border.all(color: AppColors.border),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.access_time, size: 18),
                              const SizedBox(width: 8),
                              Text(
                                _formatTimeOfDay(startTime),
                                style: const TextStyle(fontSize: 15),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: Text('~'),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () async {
                          final picked = await _showCupertinoTimePicker(
                            builderContext,
                            endTime,
                          );
                          if (picked != null) {
                            setDialogState(() => endTime = picked);
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            border: Border.all(color: AppColors.border),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.access_time, size: 18),
                              const SizedBox(width: 8),
                              Text(
                                _formatTimeOfDay(endTime),
                                style: const TextStyle(fontSize: 15),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // 목적 선택 (선택 사항)
                const Text(
                  '목적 (선택)',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: MemberGoal.values.map((goal) {
                    final isSelected = selectedGoal == goal;
                    return ChoiceChip(
                      label: Text(goal.label),
                      selected: isSelected,
                      onSelected: (selected) {
                        setDialogState(() {
                          selectedGoal = selected ? goal : null;
                        });
                      },
                      selectedColor: _getGoalColor(goal).withValues(alpha: 0.2),
                      labelStyle: TextStyle(
                        color: isSelected
                            ? _getGoalColor(goal)
                            : AppColors.textPrimary,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.normal,
                        fontSize: 13,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                // 주차별 반복
                const Text(
                  '주차별 반복',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.repeat,
                            size: 20,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            repeatWeeks == 0
                                ? '반복 없음'
                                : '매주 ${_getWeekdayName(selectedDate.weekday)}요일, $repeatWeeks주 동안',
                            style: const TextStyle(fontSize: 14),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _buildRepeatChip(
                            '없음',
                            0,
                            repeatWeeks,
                            (val) => setDialogState(() => repeatWeeks = val),
                          ),
                          _buildRepeatChip(
                            '4주',
                            4,
                            repeatWeeks,
                            (val) => setDialogState(() => repeatWeeks = val),
                          ),
                          _buildRepeatChip(
                            '8주',
                            8,
                            repeatWeeks,
                            (val) => setDialogState(() => repeatWeeks = val),
                          ),
                          _buildRepeatChip(
                            '12주',
                            12,
                            repeatWeeks,
                            (val) => setDialogState(() => repeatWeeks = val),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (repeatWeeks > 0) ...[
                  const SizedBox(height: 8),
                  Text(
                    '총 ${repeatWeeks + 1}개의 일정이 등록됩니다',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.primary,
                    ),
                  ),
                ],
                const SizedBox(height: 16),

                // 메모
                const Text(
                  '메모 (선택)',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: memoController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    hintText: '메모를 입력하세요',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // 저장 버튼
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: memberNameController.text.trim().isEmpty
                        ? null
                        : () {
                            final memberName = memberNameController.text.trim();
                            final memo = memoController.text.isEmpty
                                ? null
                                : memoController.text;
                            final baseTimestamp =
                                DateTime.now().millisecondsSinceEpoch;
                            // 반복 일정인 경우 그룹 ID 생성
                            final groupId = repeatWeeks > 0
                                ? 'group_$baseTimestamp'
                                : null;

                            // 이름으로 회원 찾기
                            final member = ref
                                .read(membersProvider.notifier)
                                .getMemberByName(memberName);

                            // 회원이 존재하면 회원의 ID와 goal 사용, 아니면 기본값 사용
                            final memberId =
                                member?.id ?? 'custom_$baseTimestamp';
                            final goal =
                                selectedGoal ?? member?.goal ?? MemberGoal.etc;

                            // 첫 번째 일정 추가
                            ref
                                .read(scheduleProvider.notifier)
                                .addSchedule(
                                  ScheduleItem(
                                    id: baseTimestamp.toString(),
                                    date: selectedDate,
                                    startTime: startTime,
                                    endTime: endTime,
                                    memberName: memberName,
                                    memberId: memberId,
                                    goal: goal,
                                    memo: memo,
                                    groupId: groupId,
                                  ),
                                );

                            // 반복 일정 추가
                            for (int i = 1; i <= repeatWeeks; i++) {
                              final repeatDate = selectedDate.add(
                                Duration(days: 7 * i),
                              );
                              ref
                                  .read(scheduleProvider.notifier)
                                  .addSchedule(
                                    ScheduleItem(
                                      id: '${baseTimestamp}_$i',
                                      date: repeatDate,
                                      startTime: startTime,
                                      endTime: endTime,
                                      memberName: memberName,
                                      memberId: memberId,
                                      goal: goal,
                                      memo: memo,
                                      groupId: groupId,
                                    ),
                                  );
                            }

                            Navigator.pop(dialogContext);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  repeatWeeks > 0
                                      ? '${repeatWeeks + 1}개의 일정이 추가되었습니다'
                                      : '일정이 추가되었습니다',
                                ),
                              ),
                            );
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      repeatWeeks > 0 ? '${repeatWeeks + 1}개 일정 추가' : '일정 추가',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRepeatChip(
    String label,
    int value,
    int selected,
    Function(int) onSelected,
  ) {
    final isSelected = selected == value;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onSelected(value),
      selectedColor: AppColors.primary.withValues(alpha: 0.2),
      labelStyle: TextStyle(
        color: isSelected ? AppColors.primary : AppColors.textPrimary,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        fontSize: 13,
      ),
    );
  }

  String _formatTimeOfDay(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? '오전' : '오후';
    return '$period $hour:$minute';
  }

  Future<TimeOfDay?> _showCupertinoTimePicker(
    BuildContext context,
    TimeOfDay initialTime,
  ) async {
    TimeOfDay? selectedTime;

    // 현재 시간 기준으로 초기 인덱스 설정
    int selectedHour = initialTime.hourOfPeriod == 0 ? 11 : initialTime.hourOfPeriod - 1;
    int selectedMinute = initialTime.minute;
    int selectedPeriod = initialTime.period == DayPeriod.am ? 0 : 1;

    await showModalBottomSheet(
      context: context,
      isDismissible: true,
      enableDrag: true,
      useRootNavigator: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (builderContext, setDialogState) => Container(
            height: 320,
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      child: const Text('취소'),
                    ),
                    const Text(
                      '시간 선택',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        final hour = selectedPeriod == 0
                            ? (selectedHour + 1) % 12
                            : ((selectedHour + 1) % 12) + 12;
                        selectedTime = TimeOfDay(
                          hour: hour == 0 ? 0 : (hour == 12 && selectedPeriod == 0 ? 0 : hour),
                          minute: selectedMinute,
                        );
                        // 오전 12시 = 0시, 오후 12시 = 12시 처리
                        if (selectedHour == 11) {
                          if (selectedPeriod == 0) {
                            selectedTime = TimeOfDay(hour: 0, minute: selectedMinute);
                          } else {
                            selectedTime = TimeOfDay(hour: 12, minute: selectedMinute);
                          }
                        } else {
                          selectedTime = TimeOfDay(
                            hour: selectedPeriod == 0 ? selectedHour + 1 : selectedHour + 13,
                            minute: selectedMinute,
                          );
                        }
                        Navigator.pop(dialogContext);
                      },
                      child: const Text('확인'),
                    ),
                  ],
                ),
                const Divider(),
                Expanded(
                  child: Row(
                    children: [
                      // 오전/오후
                      Expanded(
                        flex: 2,
                        child: CupertinoPicker(
                          scrollController: FixedExtentScrollController(
                            initialItem: selectedPeriod,
                          ),
                          itemExtent: 40,
                          onSelectedItemChanged: (index) {
                            setDialogState(() => selectedPeriod = index);
                          },
                          children: const [
                            Center(child: Text('오전', style: TextStyle(fontSize: 18))),
                            Center(child: Text('오후', style: TextStyle(fontSize: 18))),
                          ],
                        ),
                      ),
                      // 시
                      Expanded(
                        flex: 2,
                        child: CupertinoPicker(
                          scrollController: FixedExtentScrollController(
                            initialItem: selectedHour,
                          ),
                          itemExtent: 40,
                          onSelectedItemChanged: (index) {
                            setDialogState(() => selectedHour = index);
                          },
                          children: List.generate(
                            12,
                            (index) => Center(
                              child: Text(
                                '${index + 1}',
                                style: const TextStyle(fontSize: 18),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const Text(':', style: TextStyle(fontSize: 20)),
                      // 분
                      Expanded(
                        flex: 2,
                        child: CupertinoPicker(
                          scrollController: FixedExtentScrollController(
                            initialItem: selectedMinute,
                          ),
                          itemExtent: 40,
                          onSelectedItemChanged: (index) {
                            setDialogState(() => selectedMinute = index);
                          },
                          children: List.generate(
                            60,
                            (index) => Center(
                              child: Text(
                                index.toString().padLeft(2, '0'),
                                style: const TextStyle(fontSize: 18),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    return selectedTime;
  }

  void _showScheduleDetailDialog(ScheduleItem schedule) {
    showModalBottomSheet(
      context: context,
      isDismissible: true,
      enableDrag: true,
      useRootNavigator: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (dialogContext) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: _getGoalColor(schedule.goal).withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      schedule.memberName[0],
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: _getGoalColor(schedule.goal),
                      ),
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
                          Text(
                            schedule.memberName,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (schedule.isCompleted) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.success,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                '완료',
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
                      const SizedBox(height: 4),
                      Text(
                        schedule.goal.label,
                        style: TextStyle(
                          fontSize: 13,
                          color: _getGoalColor(schedule.goal),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(dialogContext),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // 시간 정보
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.access_time, color: AppColors.textSecondary),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${schedule.date.month}월 ${schedule.date.day}일 (${_getWeekdayName(schedule.date.weekday)})',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        schedule.timeRangeString,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            if (schedule.memo != null) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '메모',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(schedule.memo!, style: const TextStyle(fontSize: 14)),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 24),

            // 액션 버튼들
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                      _showEditScheduleDialog(schedule);
                    },
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('수정'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      ref
                          .read(scheduleProvider.notifier)
                          .toggleComplete(schedule.id);
                      Navigator.pop(dialogContext);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            schedule.isCompleted ? '완료 취소되었습니다' : '세션이 완료되었습니다',
                          ),
                        ),
                      );
                    },
                    icon: Icon(
                      schedule.isCompleted
                          ? Icons.undo
                          : Icons.check_circle_outline,
                    ),
                    label: Text(schedule.isCompleted ? '완료 취소' : '완료'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: schedule.isCompleted
                          ? Colors.grey
                          : AppColors.success,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                onPressed: () =>
                    _showDeleteScheduleDialog(dialogContext, schedule),
                icon: const Icon(Icons.delete_outline, color: AppColors.error),
                label: const Text(
                  '일정 삭제',
                  style: TextStyle(color: AppColors.error),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteScheduleDialog(
    BuildContext parentContext,
    ScheduleItem schedule,
  ) {
    final groupCount = ref
        .read(scheduleProvider.notifier)
        .getGroupScheduleCount(schedule.groupId);
    final isGroupSchedule = schedule.groupId != null && groupCount > 1;

    showDialog(
      context: parentContext,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('일정 삭제'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isGroupSchedule) ...[
              Text(
                '이 일정은 $groupCount개의 반복 일정 중 하나입니다.',
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 16),
              const Text(
                '삭제 옵션을 선택하세요:',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
            ] else
              const Text('이 일정을 삭제하시겠습니까?'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('취소'),
          ),
          if (isGroupSchedule) ...[
            TextButton(
              onPressed: () {
                ref.read(scheduleProvider.notifier).deleteSchedule(schedule.id);
                Navigator.pop(dialogContext);
                Navigator.pop(parentContext);
                ScaffoldMessenger.of(
                  parentContext,
                ).showSnackBar(const SnackBar(content: Text('일정이 삭제되었습니다')));
              },
              style: TextButton.styleFrom(foregroundColor: AppColors.error),
              child: const Text('이 일정만'),
            ),
            ElevatedButton(
              onPressed: () {
                ref
                    .read(scheduleProvider.notifier)
                    .deleteScheduleGroup(schedule.groupId!);
                Navigator.pop(dialogContext);
                Navigator.pop(parentContext);
                ScaffoldMessenger.of(parentContext).showSnackBar(
                  SnackBar(content: Text('$groupCount개의 반복 일정이 삭제되었습니다')),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
              ),
              child: Text('전체 삭제 ($groupCount개)'),
            ),
          ] else
            TextButton(
              onPressed: () {
                ref.read(scheduleProvider.notifier).deleteSchedule(schedule.id);
                Navigator.pop(dialogContext);
                Navigator.pop(parentContext);
                ScaffoldMessenger.of(
                  parentContext,
                ).showSnackBar(const SnackBar(content: Text('일정이 삭제되었습니다')));
              },
              style: TextButton.styleFrom(foregroundColor: AppColors.error),
              child: const Text('삭제'),
            ),
        ],
      ),
    );
  }

  void _showEditScheduleDialog(ScheduleItem schedule) {
    DateTime selectedDate = schedule.date;
    TimeOfDay startTime = schedule.startTime;
    TimeOfDay endTime = schedule.endTime;
    MemberGoal selectedGoal = schedule.goal;
    final memoController = TextEditingController(text: schedule.memo ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      useRootNavigator: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (dialogContext) => StatefulBuilder(
        builder: (builderContext, setDialogState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(builderContext).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      '일정 수정',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(dialogContext),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // 회원 정보 (읽기 전용)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: _getGoalColor(
                            schedule.goal,
                          ).withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            schedule.memberName[0],
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: _getGoalColor(schedule.goal),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        schedule.memberName,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 날짜 선택
                const Text(
                  '날짜',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: builderContext,
                      initialDate: selectedDate,
                      firstDate: DateTime.now().subtract(
                        const Duration(days: 365),
                      ),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) {
                      setDialogState(() => selectedDate = picked);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.border),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today, size: 20),
                        const SizedBox(width: 12),
                        Text(
                          '${selectedDate.year}년 ${selectedDate.month}월 ${selectedDate.day}일',
                          style: const TextStyle(fontSize: 15),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // 시간 선택
                const Text(
                  '시간',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () async {
                          final picked = await _showCupertinoTimePicker(
                            builderContext,
                            startTime,
                          );
                          if (picked != null) {
                            setDialogState(() {
                              startTime = picked;
                              if (picked.hour >= endTime.hour) {
                                endTime = TimeOfDay(
                                  hour: picked.hour + 1,
                                  minute: picked.minute,
                                );
                              }
                            });
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            border: Border.all(color: AppColors.border),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.access_time, size: 18),
                              const SizedBox(width: 8),
                              Text(
                                _formatTimeOfDay(startTime),
                                style: const TextStyle(fontSize: 15),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: Text('~'),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () async {
                          final picked = await _showCupertinoTimePicker(
                            builderContext,
                            endTime,
                          );
                          if (picked != null) {
                            setDialogState(() => endTime = picked);
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            border: Border.all(color: AppColors.border),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.access_time, size: 18),
                              const SizedBox(width: 8),
                              Text(
                                _formatTimeOfDay(endTime),
                                style: const TextStyle(fontSize: 15),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // 목적 선택
                const Text(
                  '목적',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: MemberGoal.values.map((goal) {
                    final isSelected = selectedGoal == goal;
                    return ChoiceChip(
                      label: Text(goal.label),
                      selected: isSelected,
                      onSelected: (selected) {
                        if (selected) {
                          setDialogState(() {
                            selectedGoal = goal;
                          });
                        }
                      },
                      selectedColor: _getGoalColor(goal).withValues(alpha: 0.2),
                      labelStyle: TextStyle(
                        color: isSelected
                            ? _getGoalColor(goal)
                            : AppColors.textPrimary,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.normal,
                        fontSize: 13,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                // 메모
                const Text(
                  '메모 (선택)',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: memoController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    hintText: '메모를 입력하세요',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // 저장 버튼
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      final updatedSchedule = schedule.copyWith(
                        date: selectedDate,
                        startTime: startTime,
                        endTime: endTime,
                        goal: selectedGoal,
                        memo: memoController.text.isEmpty
                            ? null
                            : memoController.text,
                      );
                      ref
                          .read(scheduleProvider.notifier)
                          .updateSchedule(updatedSchedule);
                      Navigator.pop(dialogContext);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('일정이 수정되었습니다')),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      '저장',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// 일정 카드 위젯
class _ScheduleCard extends StatelessWidget {
  final ScheduleItem schedule;
  final VoidCallback onTap;

  const _ScheduleCard({required this.schedule, required this.onTap});

  Color _getGoalColor(MemberGoal goal) {
    switch (goal) {
      case MemberGoal.diet:
        return Colors.orange;
      case MemberGoal.bulk:
        return Colors.blue;
      case MemberGoal.rehab:
        return Colors.green;
      case MemberGoal.posture:
        return Colors.purple;
      case MemberGoal.etc:
        return Colors.teal;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: schedule.isCompleted
                ? AppColors.success.withValues(alpha: 0.5)
                : AppColors.border,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // 시간 컬럼
            SizedBox(
              width: 50,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${schedule.startTime.hour.toString().padLeft(2, '0')}:${schedule.startTime.minute.toString().padLeft(2, '0')}',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${schedule.endTime.hour.toString().padLeft(2, '0')}:${schedule.endTime.minute.toString().padLeft(2, '0')}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textTertiary,
                    ),
                  ),
                ],
              ),
            ),

            // 구분선
            Container(
              width: 3,
              height: 40,
              margin: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: schedule.isCompleted
                    ? AppColors.success
                    : _getGoalColor(schedule.goal),
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // 회원 정보
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        schedule.memberName,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          decoration: schedule.isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                          color: schedule.isCompleted
                              ? AppColors.textTertiary
                              : AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: schedule.isCompleted
                              ? AppColors.success.withValues(alpha: 0.1)
                              : _getGoalColor(
                                  schedule.goal,
                                ).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          schedule.isCompleted ? '완료' : schedule.goal.label,
                          style: TextStyle(
                            fontSize: 11,
                            color: schedule.isCompleted
                                ? AppColors.success
                                : _getGoalColor(schedule.goal),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (schedule.memo != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      schedule.memo!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),

            const Icon(Icons.chevron_right, color: AppColors.textTertiary),
          ],
        ),
      ),
    );
  }
}
