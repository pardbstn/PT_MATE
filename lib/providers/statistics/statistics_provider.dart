import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/services/firestore_service.dart';
import '../member/member_pt_provider.dart';

// Body Record 데이터 모델
class BodyRecordData {
  final DateTime date;
  final double? weight;
  final double? muscleMass;
  final double? bodyFatPercentage;

  BodyRecordData({
    required this.date,
    this.weight,
    this.muscleMass,
    this.bodyFatPercentage,
  });

  factory BodyRecordData.fromJson(Map<String, dynamic> json) {
    return BodyRecordData(
      date: DateTime.parse(json['date'] as String),
      weight: (json['weight'] as num?)?.toDouble(),
      muscleMass: (json['muscleMass'] as num?)?.toDouble(),
      bodyFatPercentage: (json['bodyFatPercentage'] as num?)?.toDouble(),
    );
  }
}

// 회원 통계 데이터
class MemberStatistics {
  final List<BodyRecordData> bodyRecords;
  final int weeklyMealCount;
  final int weeklyExerciseCount;
  final int monthlyMealCount;
  final int monthlyExerciseCount;
  final int completedSessions;
  final int totalSessions;
  final bool isLoading;
  final String? error;

  const MemberStatistics({
    this.bodyRecords = const [],
    this.weeklyMealCount = 0,
    this.weeklyExerciseCount = 0,
    this.monthlyMealCount = 0,
    this.monthlyExerciseCount = 0,
    this.completedSessions = 0,
    this.totalSessions = 0,
    this.isLoading = false,
    this.error,
  });

  // 주간 인증 완료율 (식단 21끼 + 운동 7회 = 28개 기준)
  double get weeklyCompletionRate {
    const weeklyGoal = 28;
    return ((weeklyMealCount + weeklyExerciseCount) / weeklyGoal).clamp(0.0, 1.0);
  }

  // 월간 인증 완료율 (식단 90끼 + 운동 30회 = 120개 기준)
  double get monthlyCompletionRate {
    const monthlyGoal = 120;
    return ((monthlyMealCount + monthlyExerciseCount) / monthlyGoal).clamp(0.0, 1.0);
  }

  // PT 진행률
  double get ptProgress {
    if (totalSessions == 0) return 0.0;
    return (completedSessions / totalSessions).clamp(0.0, 1.0);
  }
}

// 트레이너 통계 데이터
class TrainerStatistics {
  final int totalMembers;
  final int activeMembers;
  final int expiringMembers;
  final int thisWeekSessions;
  final int thisMonthSessions;
  final int completedThisWeek;
  final int completedThisMonth;
  final Map<String, MemberAttendance> memberAttendance;
  final Map<String, int> memberVerificationCounts;
  final List<MemberGrowthPoint> memberGrowth;
  final bool isLoading;
  final String? error;

  const TrainerStatistics({
    this.totalMembers = 0,
    this.activeMembers = 0,
    this.expiringMembers = 0,
    this.thisWeekSessions = 0,
    this.thisMonthSessions = 0,
    this.completedThisWeek = 0,
    this.completedThisMonth = 0,
    this.memberAttendance = const {},
    this.memberVerificationCounts = const {},
    this.memberGrowth = const [],
    this.isLoading = false,
    this.error,
  });
}

class MemberAttendance {
  final String memberName;
  final int scheduledCount;
  final int attendedCount;

  MemberAttendance({
    required this.memberName,
    required this.scheduledCount,
    required this.attendedCount,
  });

  double get attendanceRate {
    if (scheduledCount == 0) return 0.0;
    return (attendedCount / scheduledCount).clamp(0.0, 1.0);
  }
}

class MemberGrowthPoint {
  final DateTime date;
  final int memberCount;

  MemberGrowthPoint({required this.date, required this.memberCount});
}

// 회원의 Body Records Provider
final memberBodyRecordsProvider = FutureProvider.family<List<BodyRecordData>, String>((ref, memberId) async {
  final firestoreService = ref.watch(firestoreServiceProvider);
  final records = await firestoreService.getBodyRecords(memberId);

  return records.map((r) => BodyRecordData.fromJson(r)).toList()
    ..sort((a, b) => a.date.compareTo(b.date));
});

// 회원 통계 Provider
final memberStatisticsProvider = FutureProvider.family<MemberStatistics, MemberStatisticsParams>((ref, params) async {
  final firestoreService = FirestoreService();

  try {
    // Body Records 가져오기
    final bodyRecordsRaw = await firestoreService.getBodyRecords(params.memberId);
    final bodyRecords = bodyRecordsRaw.map((r) => BodyRecordData.fromJson(r)).toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    // 인증 기록은 verification provider에서 가져옴
    // 여기서는 기본값 반환 (실제 인증 데이터는 화면에서 별도 provider로 가져옴)

    return MemberStatistics(
      bodyRecords: bodyRecords,
      completedSessions: params.currentSession,
      totalSessions: params.totalSessions,
    );
  } catch (e) {
    return MemberStatistics(error: e.toString());
  }
});

class MemberStatisticsParams {
  final String memberId;
  final int currentSession;
  final int totalSessions;

  MemberStatisticsParams({
    required this.memberId,
    required this.currentSession,
    required this.totalSessions,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MemberStatisticsParams &&
        other.memberId == memberId &&
        other.currentSession == currentSession &&
        other.totalSessions == totalSessions;
  }

  @override
  int get hashCode => memberId.hashCode ^ currentSession.hashCode ^ totalSessions.hashCode;
}
