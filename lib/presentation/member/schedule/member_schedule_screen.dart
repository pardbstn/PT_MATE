import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/extensions/date_extensions.dart';

// 일정 모델
class MemberScheduleItem {
  final String id;
  final DateTime date;
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final String title;
  final String? memo;
  final bool isPT; // PT 일정 여부
  final int? sessionNumber; // PT 회차
  final String? trainerName; // 트레이너 이름
  final bool isCompleted;

  MemberScheduleItem({
    required this.id,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.title,
    this.memo,
    required this.isPT,
    this.sessionNumber,
    this.trainerName,
    this.isCompleted = false,
  });

  MemberScheduleItem copyWith({
    String? id,
    DateTime? date,
    TimeOfDay? startTime,
    TimeOfDay? endTime,
    String? title,
    String? memo,
    bool? isPT,
    int? sessionNumber,
    String? trainerName,
    bool? isCompleted,
  }) {
    return MemberScheduleItem(
      id: id ?? this.id,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      title: title ?? this.title,
      memo: memo ?? this.memo,
      isPT: isPT ?? this.isPT,
      sessionNumber: sessionNumber ?? this.sessionNumber,
      trainerName: trainerName ?? this.trainerName,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  String get timeRangeString {
    String formatTime(TimeOfDay t) =>
        '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
    return '${formatTime(startTime)} - ${formatTime(endTime)}';
  }
}

// 일정 상태 관리
class MemberScheduleNotifier extends StateNotifier<List<MemberScheduleItem>> {
  MemberScheduleNotifier() : super(_initialSchedules);

  // 신규 사용자는 일정이 없음 - 트레이너가 등록하면 표시됨
  static final _initialSchedules = <MemberScheduleItem>[];

  void addSchedule(MemberScheduleItem schedule) {
    state = [...state, schedule];
  }

  void updateSchedule(MemberScheduleItem updated) {
    state = state.map((s) => s.id == updated.id ? updated : s).toList();
  }

  void deleteSchedule(String id) {
    state = state.where((s) => s.id != id).toList();
  }

  List<MemberScheduleItem> getSchedulesForDate(DateTime date) {
    return state.where((s) => s.date.isSameDay(date)).toList()
      ..sort((a, b) {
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

  bool hasPTOnDate(DateTime date) {
    return state.any((s) => s.date.isSameDay(date) && s.isPT);
  }

  bool hasPersonalOnDate(DateTime date) {
    return state.any((s) => s.date.isSameDay(date) && !s.isPT);
  }
}

final memberScheduleProvider =
    StateNotifierProvider<MemberScheduleNotifier, List<MemberScheduleItem>>(
  (ref) => MemberScheduleNotifier(),
);

class MemberScheduleScreen extends ConsumerStatefulWidget {
  const MemberScheduleScreen({super.key});

  @override
  ConsumerState<MemberScheduleScreen> createState() =>
      _MemberScheduleScreenState();
}

class _MemberScheduleScreenState extends ConsumerState<MemberScheduleScreen> {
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
    ref.watch(memberScheduleProvider);
    final schedulesForSelectedDate = ref
        .read(memberScheduleProvider.notifier)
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
        final hasPT =
            ref.read(memberScheduleProvider.notifier).hasPTOnDate(date);
        final hasPersonal =
            ref.read(memberScheduleProvider.notifier).hasPersonalOnDate(date);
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
                if (hasPT || hasPersonal) ...[
                  const SizedBox(height: 2),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (hasPT)
                        Container(
                          width: 5,
                          height: 5,
                          margin: const EdgeInsets.symmetric(horizontal: 1),
                          decoration: BoxDecoration(
                            color:
                                isSelected ? Colors.white : AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      if (hasPersonal)
                        Container(
                          width: 5,
                          height: 5,
                          margin: const EdgeInsets.symmetric(horizontal: 1),
                          decoration: BoxDecoration(
                            color:
                                isSelected ? Colors.white70 : AppColors.warning,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildScheduleList(List<MemberScheduleItem> schedules) {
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
        // 범례
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              _buildLegendItem(AppColors.primary, 'PT 일정'),
              const SizedBox(width: 16),
              _buildLegendItem(AppColors.warning, '개인 일정'),
            ],
          ),
        ),
        const SizedBox(height: 8),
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
                        label: const Text('개인 일정 추가'),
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

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildWeeklyRepeatChip(
    String value,
    String label,
    int currentRepeatWeeks,
    void Function(void Function()) setDialogState,
    void Function(int) onWeeksChanged,
  ) {
    final weekValue = value == 'none' ? 0 : int.parse(value);
    final isSelected = currentRepeatWeeks == weekValue;

    return Expanded(
      child: GestureDetector(
        onTap: () => onWeeksChanged(weekValue),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primary.withValues(alpha: 0.1)
                : Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.border,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isSelected)
                const Icon(Icons.check, size: 16, color: AppColors.primary),
              if (isSelected)
                const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected ? AppColors.primary : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<TimeOfDay?> _showCupertinoTimePicker(
    BuildContext context,
    TimeOfDay initialTime,
  ) async {
    TimeOfDay? selectedTime = initialTime;

    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (builderContext) {
        int tempHour = initialTime.hour;
        int tempMinute = initialTime.minute;
        bool isAM = tempHour < 12;
        int displayHour = tempHour % 12;
        if (displayHour == 0) displayHour = 12;

        return StatefulBuilder(
          builder: (context, setPickerState) {
            return SafeArea(
              child: SizedBox(
                height: 320,
                child: Column(
                  children: [
                    // 헤더
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: const BoxDecoration(
                        border: Border(bottom: BorderSide(color: AppColors.border)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TextButton(
                            onPressed: () {
                              selectedTime = null;
                              Navigator.pop(builderContext);
                            },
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
                              final hour = isAM
                                  ? (displayHour == 12 ? 0 : displayHour)
                                  : (displayHour == 12 ? 12 : displayHour + 12);
                              selectedTime = TimeOfDay(hour: hour, minute: tempMinute);
                              Navigator.pop(builderContext);
                            },
                            child: const Text('확인'),
                          ),
                        ],
                      ),
                    ),
                    // 피커
                    Expanded(
                      child: Row(
                        children: [
                          // 시간 피커
                          Expanded(
                            child: CupertinoPicker(
                              scrollController: FixedExtentScrollController(
                                initialItem: displayHour - 1,
                              ),
                              itemExtent: 50,
                              onSelectedItemChanged: (index) {
                                setPickerState(() {
                                  displayHour = index + 1;
                                });
                              },
                              children: List.generate(12, (index) {
                                final hour = index + 1;
                                return Center(
                                  child: Text(
                                    hour.toString().padLeft(2, '0'),
                                    style: const TextStyle(fontSize: 24),
                                  ),
                                );
                              }),
                            ),
                          ),
                          // 구분자
                          const Text(
                            ':',
                            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                          ),
                          // 분 피커 (30분 단위)
                          Expanded(
                            child: CupertinoPicker(
                              scrollController: FixedExtentScrollController(
                                initialItem: tempMinute ~/ 30,
                              ),
                              itemExtent: 50,
                              onSelectedItemChanged: (index) {
                                setPickerState(() {
                                  tempMinute = index * 30;
                                });
                              },
                              children: const [
                                Center(child: Text('00', style: TextStyle(fontSize: 24))),
                                Center(child: Text('30', style: TextStyle(fontSize: 24))),
                              ],
                            ),
                          ),
                          // AM/PM 피커
                          Expanded(
                            child: CupertinoPicker(
                              scrollController: FixedExtentScrollController(
                                initialItem: isAM ? 0 : 1,
                              ),
                              itemExtent: 50,
                              onSelectedItemChanged: (index) {
                                setPickerState(() {
                                  isAM = index == 0;
                                });
                              },
                              children: const [
                                Center(child: Text('AM', style: TextStyle(fontSize: 24))),
                                Center(child: Text('PM', style: TextStyle(fontSize: 24))),
                              ],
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
      },
    );

    return selectedTime;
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
                final hasPT =
                    ref.read(memberScheduleProvider.notifier).hasPTOnDate(date);
                final hasPersonal = ref
                    .read(memberScheduleProvider.notifier)
                    .hasPersonalOnDate(date);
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
                        if (hasPT || hasPersonal)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (hasPT)
                                Container(
                                  margin: const EdgeInsets.only(top: 2),
                                  width: 4,
                                  height: 4,
                                  decoration: const BoxDecoration(
                                    color: AppColors.primary,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              if (hasPersonal)
                                Container(
                                  margin:
                                      const EdgeInsets.only(top: 2, left: 2),
                                  width: 4,
                                  height: 4,
                                  decoration: const BoxDecoration(
                                    color: AppColors.warning,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                            ],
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
    // 6시~다음날 5시까지 (24시간) - 트레이너 앱과 동일
    final hours = List.generate(24, (i) => (i + 6) % 24); // 6,7,...,23,0,1,2,3,4,5
    final schedules = ref.watch(memberScheduleProvider);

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
                                  color: schedulesAtTime.first.isPT
                                      ? AppColors.primary.withValues(alpha: 0.2)
                                      : AppColors.warning.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(
                                    color: schedulesAtTime.first.isPT
                                        ? AppColors.primary
                                        : AppColors.warning,
                                    width: 1,
                                  ),
                                ),
                                child: Text(
                                  schedulesAtTime.first.isPT
                                      ? (schedulesAtTime.first.sessionNumber != null
                                          ? '${schedulesAtTime.first.sessionNumber}회'
                                          : 'PT')
                                      : schedulesAtTime.first.title,
                                  style: TextStyle(
                                    fontSize: 9,
                                    color: schedulesAtTime.first.isPT
                                        ? AppColors.primary
                                        : AppColors.warning,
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
                  final isCurrentMonth = DateTime.now().month == month &&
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

  String _formatTimeOfDay(TimeOfDay time) {
    final hour = time.hour;
    final minute = time.minute;
    final period = hour < 12 ? 'AM' : 'PM';
    final displayHour = hour % 12 == 0 ? 12 : hour % 12;
    return '${displayHour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')} $period';
  }

  void _showAddScheduleDialog() {
    DateTime selectedDate = _selectedDate;
    // 현재 시간 기준으로 초기값 설정
    final now = TimeOfDay.now();
    TimeOfDay startTime = TimeOfDay(hour: now.hour, minute: (now.minute ~/ 30) * 30);
    TimeOfDay endTime = TimeOfDay(hour: startTime.hour + 1, minute: startTime.minute);
    final titleController = TextEditingController();
    final memoController = TextEditingController();
    bool isPT = false; // PT 일정 여부
    String repeatType = 'none'; // 반복 주기: none, weekly
    int repeatCount = 0; // 반복 주차 (0: 없음, 4, 8, 12주)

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

                // 일정 유형 선택 (PT/개인)
                const Text(
                  '일정 유형',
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
                        onTap: () => setDialogState(() => isPT = true),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: isPT ? AppColors.primary : AppColors.surface,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isPT ? AppColors.primary : AppColors.border,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.fitness_center,
                                size: 18,
                                color: isPT ? Colors.white : AppColors.textSecondary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'PT 일정',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: isPT ? Colors.white : AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setDialogState(() => isPT = false),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: !isPT ? AppColors.warning : AppColors.surface,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: !isPT ? AppColors.warning : AppColors.border,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.event,
                                size: 18,
                                color: !isPT ? Colors.white : AppColors.textSecondary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '개인 일정',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: !isPT ? Colors.white : AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // 일정 제목
                const Text(
                  '일정 제목',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: titleController,
                  decoration: InputDecoration(
                    hintText: '예: 개인 운동, 약속',
                    prefixIcon: const Icon(Icons.event_outlined),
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
                      firstDate:
                          DateTime.now().subtract(const Duration(days: 365)),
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
                              if (picked.hour >= endTime.hour ||
                                  (picked.hour == endTime.hour && picked.minute >= endTime.minute)) {
                                endTime = TimeOfDay(
                                  hour: (picked.hour + 1) % 24,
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
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.repeat, size: 18, color: AppColors.textSecondary),
                          const SizedBox(width: 8),
                          Text(
                            repeatCount == 0 ? '반복 없음' : '$repeatCount주 동안 반복',
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _buildWeeklyRepeatChip('none', '없음', repeatCount, setDialogState, (weeks) {
                            setDialogState(() {
                              repeatCount = weeks;
                              repeatType = weeks == 0 ? 'none' : 'weekly';
                            });
                          }),
                          const SizedBox(width: 8),
                          _buildWeeklyRepeatChip('4', '4주', repeatCount, setDialogState, (weeks) {
                            setDialogState(() {
                              repeatCount = weeks;
                              repeatType = 'weekly';
                            });
                          }),
                          const SizedBox(width: 8),
                          _buildWeeklyRepeatChip('8', '8주', repeatCount, setDialogState, (weeks) {
                            setDialogState(() {
                              repeatCount = weeks;
                              repeatType = 'weekly';
                            });
                          }),
                          const SizedBox(width: 8),
                          _buildWeeklyRepeatChip('12', '12주', repeatCount, setDialogState, (weeks) {
                            setDialogState(() {
                              repeatCount = weeks;
                              repeatType = 'weekly';
                            });
                          }),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // 저장 버튼
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: titleController.text.trim().isEmpty
                        ? null
                        : () {
                            final timestamp =
                                DateTime.now().millisecondsSinceEpoch;

                            // 반복 일정 생성
                            final scheduleCount = repeatType == 'none' ? 1 : repeatCount;
                            for (int i = 0; i < scheduleCount; i++) {
                              DateTime scheduleDate;
                              switch (repeatType) {
                                case 'daily':
                                  scheduleDate = selectedDate.add(Duration(days: i));
                                  break;
                                case 'weekly':
                                  scheduleDate = selectedDate.add(Duration(days: i * 7));
                                  break;
                                case 'biweekly':
                                  scheduleDate = selectedDate.add(Duration(days: i * 14));
                                  break;
                                case 'monthly':
                                  scheduleDate = DateTime(
                                    selectedDate.year,
                                    selectedDate.month + i,
                                    selectedDate.day,
                                  );
                                  break;
                                default:
                                  scheduleDate = selectedDate;
                              }

                              ref
                                  .read(memberScheduleProvider.notifier)
                                  .addSchedule(
                                    MemberScheduleItem(
                                      id: '${isPT ? "pt" : "personal"}_${timestamp}_$i',
                                      date: scheduleDate,
                                      startTime: startTime,
                                      endTime: endTime,
                                      title: titleController.text.trim(),
                                      memo: memoController.text.isEmpty
                                          ? null
                                          : memoController.text,
                                      isPT: isPT,
                                    ),
                                  );
                            }

                            Navigator.pop(dialogContext);
                            final message = repeatType == 'none'
                                ? '일정이 추가되었습니다'
                                : '일정 $scheduleCount개가 추가되었습니다';
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(message)),
                            );
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isPT ? AppColors.primary : AppColors.warning,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      repeatType == 'none'
                          ? '일정 추가'
                          : '일정 $repeatCount개 추가',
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

  void _showScheduleDetailDialog(MemberScheduleItem schedule) {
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
                    color: schedule.isPT
                        ? AppColors.primary.withValues(alpha: 0.2)
                        : AppColors.warning.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Icon(
                      schedule.isPT
                          ? Icons.fitness_center
                          : Icons.event_outlined,
                      color:
                          schedule.isPT ? AppColors.primary : AppColors.warning,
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
                          if (schedule.isPT && schedule.sessionNumber != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              margin: const EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                '${schedule.sessionNumber}회차',
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          Expanded(
                            child: Text(
                              schedule.title,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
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
                        schedule.isPT ? 'PT 일정' : '개인 일정',
                        style: TextStyle(
                          fontSize: 13,
                          color: schedule.isPT
                              ? AppColors.primary
                              : AppColors.warning,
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

            if (schedule.trainerName != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.person, color: AppColors.textSecondary),
                    const SizedBox(width: 12),
                    Text(
                      '담당: ${schedule.trainerName}',
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ],

            if (schedule.memo != null) ...[
              const SizedBox(height: 12),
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

            // 액션 버튼 - 모든 일정에 수정/삭제 가능
            if (!schedule.isCompleted) ...[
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
                            .read(memberScheduleProvider.notifier)
                            .deleteSchedule(schedule.id);
                        Navigator.pop(dialogContext);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('일정이 삭제되었습니다')),
                        );
                      },
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('삭제'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.error,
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
            ],
          ],
        ),
      ),
    );
  }

  void _showEditScheduleDialog(MemberScheduleItem schedule) {
    DateTime selectedDate = schedule.date;
    TimeOfDay startTime = schedule.startTime;
    TimeOfDay endTime = schedule.endTime;
    final titleController = TextEditingController(text: schedule.title);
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

                // 일정 제목
                const Text(
                  '일정 제목',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: titleController,
                  decoration: InputDecoration(
                    hintText: '일정 제목을 입력하세요',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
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
                      firstDate:
                          DateTime.now().subtract(const Duration(days: 365)),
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
                              if (picked.hour >= endTime.hour ||
                                  (picked.hour == endTime.hour && picked.minute >= endTime.minute)) {
                                endTime = TimeOfDay(
                                  hour: (picked.hour + 1) % 24,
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
                    onPressed: titleController.text.trim().isEmpty
                        ? null
                        : () {
                            final updatedSchedule = schedule.copyWith(
                              date: selectedDate,
                              startTime: startTime,
                              endTime: endTime,
                              title: titleController.text.trim(),
                              memo: memoController.text.isEmpty
                                  ? null
                                  : memoController.text,
                            );
                            ref
                                .read(memberScheduleProvider.notifier)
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
  final MemberScheduleItem schedule;
  final VoidCallback onTap;

  const _ScheduleCard({required this.schedule, required this.onTap});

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
                : schedule.isPT
                    ? AppColors.primary.withValues(alpha: 0.3)
                    : AppColors.warning.withValues(alpha: 0.3),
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
                    : schedule.isPT
                        ? AppColors.primary
                        : AppColors.warning,
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // 일정 정보
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (schedule.isPT && schedule.sessionNumber != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          margin: const EdgeInsets.only(right: 8),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            '${schedule.sessionNumber}회차',
                            style: const TextStyle(
                              fontSize: 10,
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      if (!schedule.isPT)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          margin: const EdgeInsets.only(right: 8),
                          decoration: BoxDecoration(
                            color: AppColors.warning,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            '개인',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      Expanded(
                        child: Text(
                          schedule.title,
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
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (schedule.isCompleted)
                        const Icon(Icons.check_circle,
                            size: 16, color: AppColors.success),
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
