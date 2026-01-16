import '../models/managed_member.dart';
import '../models/enums.dart';

abstract class MemberRepository {
  Future<List<ManagedMember>> getMembers(String trainerId);
  Future<ManagedMember?> getMember(String memberId);
  Future<ManagedMember> addMember(ManagedMember member);
  Future<void> updateMember(ManagedMember member);
  Future<void> deleteMember(String memberId);
  Future<List<ManagedMember>> searchMembers(String query);
  Future<List<ManagedMember>> getMembersWithLowSessions(int threshold);
}

class MemberRepositoryImpl implements MemberRepository {
  final List<ManagedMember> _members = [
    ManagedMember(
      id: '1',
      name: '홍길동',
      trainerId: 'trainer1',
      goal: MemberGoal.diet,
      totalSessions: 30,
      currentSession: 3,
      startDate: DateTime.now().subtract(const Duration(days: 30)),
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
    ),
    ManagedMember(
      id: '2',
      name: '김철수',
      trainerId: 'trainer1',
      goal: MemberGoal.bulk,
      totalSessions: 20,
      currentSession: 17,
      startDate: DateTime.now().subtract(const Duration(days: 60)),
      createdAt: DateTime.now().subtract(const Duration(days: 60)),
    ),
    ManagedMember(
      id: '3',
      name: '이영희',
      trainerId: 'trainer1',
      goal: MemberGoal.posture,
      totalSessions: 10,
      currentSession: 8,
      startDate: DateTime.now().subtract(const Duration(days: 45)),
      createdAt: DateTime.now().subtract(const Duration(days: 45)),
    ),
  ];

  int _getRemainingSession(ManagedMember m) => m.totalSessions - m.currentSession;

  @override
  Future<List<ManagedMember>> getMembers(String trainerId) async {
    return _members.where((m) => m.trainerId == trainerId).toList();
  }

  @override
  Future<ManagedMember?> getMember(String memberId) async {
    try {
      return _members.firstWhere((m) => m.id == memberId);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<ManagedMember> addMember(ManagedMember member) async {
    _members.add(member);
    return member;
  }

  @override
  Future<void> updateMember(ManagedMember member) async {
    final index = _members.indexWhere((m) => m.id == member.id);
    if (index != -1) {
      _members[index] = member;
    }
  }

  @override
  Future<void> deleteMember(String memberId) async {
    _members.removeWhere((m) => m.id == memberId);
  }

  @override
  Future<List<ManagedMember>> searchMembers(String query) async {
    return _members
        .where((m) => m.name.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  @override
  Future<List<ManagedMember>> getMembersWithLowSessions(int threshold) async {
    return _members.where((m) => _getRemainingSession(m) <= threshold).toList();
  }
}
