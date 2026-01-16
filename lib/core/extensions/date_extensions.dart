import 'package:intl/intl.dart';

extension DateTimeExtension on DateTime {
  /// 오늘인지 확인
  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  /// 어제인지 확인
  bool get isYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return year == yesterday.year && month == yesterday.month && day == yesterday.day;
  }

  /// 같은 날인지 확인
  bool isSameDay(DateTime other) {
    return year == other.year && month == other.month && day == other.day;
  }

  /// 시간만 제거한 날짜
  DateTime get dateOnly => DateTime(year, month, day);

  /// "오전 10:00" 형식
  String get timeString {
    final hour = this.hour;
    final period = hour < 12 ? '오전' : '오후';
    final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    return '$period ${displayHour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
  }

  /// "1월 8일" 형식
  String get monthDayString => DateFormat('M월 d일').format(this);

  /// "1월 8일 (수)" 형식
  String get monthDayWeekdayString {
    final weekdays = ['일', '월', '화', '수', '목', '금', '토'];
    return '${DateFormat('M월 d일').format(this)} (${weekdays[weekday % 7]})';
  }

  /// "2025.01.08" 형식
  String get dateString => DateFormat('yyyy.MM.dd').format(this);

  /// "2025년 1월" 형식
  String get yearMonthString => DateFormat('yyyy년 M월').format(this);

  /// 최근 표시 (오늘/어제/날짜)
  String get recentString {
    if (isToday) return '오늘';
    if (isYesterday) return '어제';
    return monthDayString;
  }

  /// 해당 월의 첫 번째 날
  DateTime get firstDayOfMonth => DateTime(year, month, 1);

  /// 해당 월의 마지막 날
  DateTime get lastDayOfMonth => DateTime(year, month + 1, 0);

  /// 해당 주의 첫 번째 날 (일요일 기준)
  DateTime get firstDayOfWeek => subtract(Duration(days: weekday % 7));
}
