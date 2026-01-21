import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/schedule.dart';
import '../../data/repositories/schedule_repository.dart';

// Repository Provider
final scheduleRepositoryProvider = Provider<ScheduleRepository>((ref) {
  return ScheduleRepositoryImpl();
});

// 오늘 일정 Provider (트레이너용)
final todaySchedulesProvider = FutureProvider.family<List<Schedule>, String>((ref, trainerId) async {
  final repository = ref.watch(scheduleRepositoryProvider);
  return repository.getSchedules(trainerId, DateTime.now());
});

// 월별 일정 Provider
final monthSchedulesProvider = FutureProvider.family<List<Schedule>, MonthScheduleParams>((ref, params) async {
  final repository = ref.watch(scheduleRepositoryProvider);
  return repository.getSchedulesForMonth(params.trainerId, params.month);
});

// 회원 일정 Provider (실시간 스트림 - 트레이너가 일정 추가하면 자동 반영)
final memberSchedulesProvider = StreamProvider.family<List<Schedule>, String>((ref, memberId) {
  final repository = ref.watch(scheduleRepositoryProvider);
  return repository.memberSchedulesStream(memberId);
});

// 일정 관리 StateNotifier
class ScheduleNotifier extends StateNotifier<AsyncValue<List<Schedule>>> {
  final ScheduleRepository _repository;
  final String trainerId;

  ScheduleNotifier(this._repository, this.trainerId) : super(const AsyncValue.loading()) {
    loadTodaySchedules();
  }

  Future<void> loadTodaySchedules() async {
    state = const AsyncValue.loading();
    try {
      final schedules = await _repository.getSchedules(trainerId, DateTime.now());
      state = AsyncValue.data(schedules);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addSchedule(Schedule schedule) async {
    try {
      await _repository.addSchedule(schedule);
      await loadTodaySchedules();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> completeSchedule(String scheduleId) async {
    try {
      await _repository.completeSchedule(scheduleId);
      await loadTodaySchedules();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteSchedule(String scheduleId) async {
    try {
      await _repository.deleteSchedule(scheduleId);
      await loadTodaySchedules();
    } catch (e) {
      rethrow;
    }
  }
}

// StateNotifier Provider
final scheduleNotifierProvider = StateNotifierProvider.family<ScheduleNotifier, AsyncValue<List<Schedule>>, String>(
  (ref, trainerId) {
    final repository = ref.watch(scheduleRepositoryProvider);
    return ScheduleNotifier(repository, trainerId);
  },
);

// Helper class for month schedule params
class MonthScheduleParams {
  final String trainerId;
  final DateTime month;

  MonthScheduleParams({required this.trainerId, required this.month});

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MonthScheduleParams &&
        other.trainerId == trainerId &&
        other.month.year == month.year &&
        other.month.month == month.month;
  }

  @override
  int get hashCode => trainerId.hashCode ^ month.year.hashCode ^ month.month.hashCode;
}
