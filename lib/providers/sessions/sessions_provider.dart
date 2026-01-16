import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/enums.dart';
import '../../presentation/trainer/calendar/trainer_calendar_screen.dart';
import '../members/members_provider.dart';

class TodaySession {
  final String id;
  final String time;
  final String memberName;
  final String memberId;
  final MemberGoal goal;
  final int currentSession;
  final int totalSessions;
  final bool isCompleted;
  final DateTime date;

  TodaySession({
    required this.id,
    required this.time,
    required this.memberName,
    required this.memberId,
    required this.goal,
    required this.currentSession,
    required this.totalSessions,
    required this.isCompleted,
    required this.date,
  });

  TodaySession copyWith({
    String? id,
    String? time,
    String? memberName,
    String? memberId,
    MemberGoal? goal,
    int? currentSession,
    int? totalSessions,
    bool? isCompleted,
    DateTime? date,
  }) {
    return TodaySession(
      id: id ?? this.id,
      time: time ?? this.time,
      memberName: memberName ?? this.memberName,
      memberId: memberId ?? this.memberId,
      goal: goal ?? this.goal,
      currentSession: currentSession ?? this.currentSession,
      totalSessions: totalSessions ?? this.totalSessions,
      isCompleted: isCompleted ?? this.isCompleted,
      date: date ?? this.date,
    );
  }
}

class Verification {
  final String id;
  final String memberId;
  final String memberName;
  final String type;
  final String time;
  final String? imageUrl;
  final String? content;
  final DateTime date;

  Verification({
    required this.id,
    required this.memberId,
    required this.memberName,
    required this.type,
    required this.time,
    this.imageUrl,
    this.content,
    required this.date,
  });
}

class SessionsNotifier extends StateNotifier<List<TodaySession>> {
  SessionsNotifier() : super(_getInitialSessions());

  static List<TodaySession> _getInitialSessions() {
    final today = DateTime.now();
    return [
      TodaySession(
        id: '1',
        time: '10:00',
        memberName: '홍길동',
        memberId: '1',
        goal: MemberGoal.rehab,
        currentSession: 3,
        totalSessions: 20,
        isCompleted: false,
        date: today,
      ),
      TodaySession(
        id: '2',
        time: '11:00',
        memberName: '김철수',
        memberId: '2',
        goal: MemberGoal.bulk,
        currentSession: 12,
        totalSessions: 30,
        isCompleted: false,
        date: today,
      ),
      TodaySession(
        id: '3',
        time: '14:00',
        memberName: '이영희',
        memberId: '3',
        goal: MemberGoal.diet,
        currentSession: 5,
        totalSessions: 24,
        isCompleted: false,
        date: today,
      ),
    ];
  }

  void completeSession(String sessionId) {
    state = state.map((session) {
      if (session.id == sessionId) {
        return session.copyWith(isCompleted: true);
      }
      return session;
    }).toList();
  }

  // memberId로 세션 완료 처리 (수업 완료 + 서명 시 호출)
  void completeSessionByMemberId(String memberId) {
    state = state.map((session) {
      if (session.memberId == memberId) {
        return session.copyWith(isCompleted: true);
      }
      return session;
    }).toList();
  }

  // 다음 날이 되면 세션 초기화 (실제로는 서버에서 가져옴)
  void refreshForNewDay() {
    // 날짜가 바뀌면 새로운 세션 데이터로 교체
    state = _getInitialSessions();
  }
}

class VerificationsNotifier extends StateNotifier<List<Verification>> {
  VerificationsNotifier() : super([]);  // 빈 목록으로 시작 (Firebase 데이터 사용)
}

final sessionsProvider = StateNotifierProvider<SessionsNotifier, List<TodaySession>>((ref) {
  return SessionsNotifier();
});

final verificationsProvider = StateNotifierProvider<VerificationsNotifier, List<Verification>>((ref) {
  return VerificationsNotifier();
});

// 오늘 세션만 필터링
final todaySessionsProvider = Provider<List<TodaySession>>((ref) {
  final sessions = ref.watch(sessionsProvider);
  final today = DateTime.now();
  return sessions.where((s) =>
    s.date.year == today.year &&
    s.date.month == today.month &&
    s.date.day == today.day
  ).toList();
});

// 식단 인증만 필터링
final mealVerificationsProvider = Provider<List<Verification>>((ref) {
  final verifications = ref.watch(verificationsProvider);
  return verifications.where((v) =>
    v.type == '아침' || v.type == '점심' || v.type == '저녁' || v.type == '간식'
  ).toList();
});

// 운동 인증만 필터링
final exerciseVerificationsProvider = Provider<List<Verification>>((ref) {
  final verifications = ref.watch(verificationsProvider);
  return verifications.where((v) =>
    v.type != '아침' && v.type != '점심' && v.type != '저녁' && v.type != '간식'
  ).toList();
});

// 캘린더 일정에서 오늘 수업 생성 (회원 데이터와 연동)
final todaySessionsFromScheduleProvider = Provider<List<TodaySession>>((ref) {
  final schedules = ref.watch(scheduleProvider);
  final members = ref.watch(membersProvider);
  final today = DateTime.now();

  // 오늘 일정만 필터링
  final todaySchedules = schedules.where((s) =>
    s.date.year == today.year &&
    s.date.month == today.month &&
    s.date.day == today.day
  ).toList();

  // 시간순 정렬
  todaySchedules.sort((a, b) {
    final aMinutes = a.startTime.hour * 60 + a.startTime.minute;
    final bMinutes = b.startTime.hour * 60 + b.startTime.minute;
    return aMinutes.compareTo(bMinutes);
  });

  // 일정을 TodaySession으로 변환 (회원 데이터 연동)
  return todaySchedules.map((schedule) {
    // 이름으로 회원 찾기
    final member = members.where((m) => m.name == schedule.memberName).firstOrNull;

    // 시간 포맷
    String formatTime(TimeOfDay t) =>
        '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

    return TodaySession(
      id: schedule.id,
      time: formatTime(schedule.startTime),
      memberName: schedule.memberName,
      // 회원이 존재하면 실제 memberId 사용, 아니면 schedule의 memberId 사용
      memberId: member?.id ?? schedule.memberId,
      // 회원이 존재하면 회원의 goal 사용, 아니면 schedule의 goal 사용
      goal: member?.goal ?? schedule.goal,
      // 회원이 존재하면 실제 회차 정보 사용
      currentSession: member?.currentSession ?? 0,
      totalSessions: member?.totalSessions ?? 0,
      isCompleted: schedule.isCompleted,
      date: schedule.date,
    );
  }).toList();
});
