import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/schedule.dart';
import '../models/enums.dart';

abstract class ScheduleRepository {
  Future<List<Schedule>> getSchedules(String trainerId, DateTime date);
  Future<List<Schedule>> getSchedulesForMonth(String trainerId, DateTime month);
  Future<List<Schedule>> getMemberSchedules(String memberId);
  Stream<List<Schedule>> memberSchedulesStream(String memberId);
  Future<Schedule> addSchedule(Schedule schedule);
  Future<void> updateSchedule(Schedule schedule);
  Future<void> deleteSchedule(String scheduleId);
  Future<void> completeSchedule(String scheduleId);
}

class ScheduleRepositoryImpl implements ScheduleRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _schedulesCollection =>
      _firestore.collection('schedules');

  @override
  Future<List<Schedule>> getSchedules(String trainerId, DateTime date) async {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final snapshot = await _schedulesCollection
        .where('trainerId', isEqualTo: trainerId)
        .where('scheduledAt', isGreaterThanOrEqualTo: startOfDay.toIso8601String())
        .where('scheduledAt', isLessThan: endOfDay.toIso8601String())
        .get();

    final schedules = snapshot.docs
        .map((doc) => Schedule.fromJson(doc.data()))
        .toList()
      ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));

    return schedules;
  }

  @override
  Future<List<Schedule>> getSchedulesForMonth(String trainerId, DateTime month) async {
    final startOfMonth = DateTime(month.year, month.month, 1);
    final endOfMonth = DateTime(month.year, month.month + 1, 1);

    final snapshot = await _schedulesCollection
        .where('trainerId', isEqualTo: trainerId)
        .where('scheduledAt', isGreaterThanOrEqualTo: startOfMonth.toIso8601String())
        .where('scheduledAt', isLessThan: endOfMonth.toIso8601String())
        .get();

    final schedules = snapshot.docs
        .map((doc) => Schedule.fromJson(doc.data()))
        .toList()
      ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));

    return schedules;
  }

  @override
  Future<List<Schedule>> getMemberSchedules(String memberId) async {
    final snapshot = await _schedulesCollection
        .where('memberId', isEqualTo: memberId)
        .get();

    final schedules = snapshot.docs
        .map((doc) => Schedule.fromJson(doc.data()))
        .toList()
      ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));

    return schedules;
  }

  @override
  Stream<List<Schedule>> memberSchedulesStream(String memberId) {
    return _schedulesCollection
        .where('memberId', isEqualTo: memberId)
        .snapshots()
        .map((snapshot) {
          final schedules = snapshot.docs
              .map((doc) => Schedule.fromJson(doc.data()))
              .toList()
            ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
          return schedules;
        });
  }

  @override
  Future<Schedule> addSchedule(Schedule schedule) async {
    await _schedulesCollection.doc(schedule.id).set(schedule.toJson());
    return schedule;
  }

  @override
  Future<void> updateSchedule(Schedule schedule) async {
    await _schedulesCollection.doc(schedule.id).update(schedule.toJson());
  }

  @override
  Future<void> deleteSchedule(String scheduleId) async {
    await _schedulesCollection.doc(scheduleId).delete();
  }

  @override
  Future<void> completeSchedule(String scheduleId) async {
    await _schedulesCollection.doc(scheduleId).update({
      'status': ScheduleStatus.completed.name,
    });
  }
}
