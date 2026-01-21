import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/enums.dart';
import '../../data/services/firestore_service.dart';
import '../auth/auth_provider.dart';

class Member {
  final String id;
  final String name;
  final String? phoneNumber;
  final String? membershipType;
  final MemberGoal goal;
  final int currentSession;
  final int totalSessions;
  final DateTime startDate;
  final DateTime? expirationDate;
  final String? gender;
  final int? age;
  final DateTime lastSessionDate;
  final String? inviteCode;
  final String? userId; // 앱 연결된 회원의 userId

  Member({
    required this.id,
    required this.name,
    this.phoneNumber,
    this.membershipType,
    required this.goal,
    required this.currentSession,
    required this.totalSessions,
    required this.startDate,
    this.expirationDate,
    this.gender,
    this.age,
    DateTime? lastSessionDate,
    this.inviteCode,
    this.userId,
  }) : lastSessionDate = lastSessionDate ?? DateTime.now();

  /// 남은 회차
  int get remainingSessions => totalSessions - currentSession;

  /// 앱 연결 여부 (회원이 앱에 가입하고 초대코드로 연결됨)
  bool get isLinked => userId != null && userId!.isNotEmpty;

  /// 초대코드 발급 여부
  bool get hasInviteCode => inviteCode != null && inviteCode!.isNotEmpty;

  /// 회원 상태 자동 계산
  MemberStatus get status {
    final now = DateTime.now();

    // 만료 체크
    if (remainingSessions <= 0) {
      return MemberStatus.expired;
    }
    if (expirationDate != null && expirationDate!.isBefore(now)) {
      return MemberStatus.expired;
    }

    // 만료예정 체크 (잔여 5회 이하 OR 만료일 7일 이내)
    if (remainingSessions <= 5) {
      return MemberStatus.expiringSoon;
    }
    if (expirationDate != null) {
      final daysUntilExpiration = expirationDate!.difference(now).inDays;
      if (daysUntilExpiration <= 7) {
        return MemberStatus.expiringSoon;
      }
    }

    return MemberStatus.active;
  }

  Member copyWith({
    String? id,
    String? name,
    String? phoneNumber,
    String? membershipType,
    MemberGoal? goal,
    int? currentSession,
    int? totalSessions,
    DateTime? startDate,
    DateTime? expirationDate,
    String? gender,
    int? age,
    DateTime? lastSessionDate,
    String? inviteCode,
    String? userId,
  }) {
    return Member(
      id: id ?? this.id,
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      membershipType: membershipType ?? this.membershipType,
      goal: goal ?? this.goal,
      currentSession: currentSession ?? this.currentSession,
      totalSessions: totalSessions ?? this.totalSessions,
      startDate: startDate ?? this.startDate,
      expirationDate: expirationDate ?? this.expirationDate,
      gender: gender ?? this.gender,
      age: age ?? this.age,
      lastSessionDate: lastSessionDate ?? this.lastSessionDate,
      inviteCode: inviteCode ?? this.inviteCode,
      userId: userId ?? this.userId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phoneNumber': phoneNumber,
      'membershipType': membershipType,
      'goal': goal.value,
      'currentSession': currentSession,
      'totalSessions': totalSessions,
      'startDate': startDate.toIso8601String(),
      'expirationDate': expirationDate?.toIso8601String(),
      'gender': gender,
      'age': age,
      'lastSessionDate': lastSessionDate.toIso8601String(),
      'inviteCode': inviteCode,
      'userId': userId,
    };
  }

  factory Member.fromJson(Map<String, dynamic> json) {
    return Member(
      id: json['id'] as String,
      name: json['name'] as String,
      phoneNumber: json['phoneNumber'] as String?,
      membershipType: json['membershipType'] as String?,
      goal: MemberGoal.values.firstWhere((e) => e.value == json['goal']),
      currentSession: json['currentSession'] as int,
      totalSessions: json['totalSessions'] as int,
      startDate: DateTime.parse(json['startDate'] as String),
      expirationDate: json['expirationDate'] != null
          ? DateTime.parse(json['expirationDate'] as String)
          : null,
      gender: json['gender'] as String?,
      age: json['age'] as int?,
      lastSessionDate: json['lastSessionDate'] != null
          ? DateTime.parse(json['lastSessionDate'] as String)
          : null,
      inviteCode: json['inviteCode'] as String?,
      userId: json['userId'] as String?,
    );
  }
}

class MembersNotifier extends StateNotifier<List<Member>> {
  final String? trainerId;
  final FirestoreService _firestoreService = FirestoreService();
  dynamic _subscription;

  MembersNotifier(this.trainerId) : super([]) {
    if (trainerId != null) {
      _subscribeToMembers();
    }
  }

  void _subscribeToMembers() {
    if (trainerId == null) return;
    // 실시간 스트림 구독으로 변경된 데이터 자동 반영
    _subscription = _firestoreService.membersStream(trainerId!).listen(
      (members) {
        state = members;
      },
      onError: (e) {
        // 에러 발생 시 기존 상태 유지
      },
    );
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  Future<void> refresh() async {
    // 실시간 스트림 사용 시에도 수동 새로고침 지원
    if (trainerId == null) return;
    try {
      final members = await _firestoreService.getMembers(trainerId!);
      state = members;
    } catch (e) {
      // 에러 시 기존 상태 유지
    }
  }

  Future<String> addMember({
    required String name,
    required MemberGoal goal,
    required int totalSessions,
    required DateTime startDate,
    String? phoneNumber,
    String? membershipType,
    DateTime? expirationDate,
    String? gender,
    int? age,
  }) async {
    final id = DateTime.now().millisecondsSinceEpoch.toString();

    // 회원별 고유 초대코드 생성
    String? inviteCode;
    if (trainerId != null) {
      inviteCode = await _firestoreService.generateMemberInviteCode(trainerId!, id);
    }

    final newMember = Member(
      id: id,
      name: name,
      phoneNumber: phoneNumber,
      membershipType: membershipType,
      goal: goal,
      currentSession: 0,
      totalSessions: totalSessions,
      startDate: startDate,
      expirationDate: expirationDate,
      gender: gender,
      age: age,
      lastSessionDate: startDate,
      inviteCode: inviteCode,
    );

    // Firestore에 저장
    if (trainerId != null) {
      await _firestoreService.saveMember(trainerId!, newMember);
    }

    state = [...state, newMember];
    return id;
  }

  Future<void> updateMember(String id, Member updatedMember) async {
    if (trainerId != null) {
      await _firestoreService.updateMember(trainerId!, updatedMember);
    }
    state = state.map((m) => m.id == id ? updatedMember : m).toList();
  }

  Future<void> deleteMember(String id) async {
    if (trainerId != null) {
      await _firestoreService.deleteMember(trainerId!, id);
    }
    state = state.where((m) => m.id != id).toList();
  }

  Member? getMemberById(String id) {
    try {
      return state.firstWhere((m) => m.id == id);
    } catch (e) {
      return null;
    }
  }

  /// 이름으로 회원 찾기 (일정 등록 시 사용)
  Member? getMemberByName(String name) {
    try {
      return state.firstWhere((m) => m.name == name);
    } catch (e) {
      return null;
    }
  }
}

final membersProvider = StateNotifierProvider<MembersNotifier, List<Member>>((ref) {
  final authState = ref.watch(authProvider);
  final trainerId = authState.user?.id;
  return MembersNotifier(trainerId);
});

final memberByIdProvider = Provider.family<Member?, String>((ref, id) {
  final members = ref.watch(membersProvider);
  try {
    return members.firstWhere((m) => m.id == id);
  } catch (e) {
    return null;
  }
});

// 잔여 횟수 5회 이하 회원 Provider
final lowSessionMembersProvider = Provider<List<Member>>((ref) {
  final members = ref.watch(membersProvider);
  return members.where((m) {
    return m.remainingSessions <= 5 && m.remainingSessions > 0;
  }).toList();
});

// 만료예정 회원 Provider (status가 expiringSoon인 회원)
final expiringMembersProvider = Provider<List<Member>>((ref) {
  final members = ref.watch(membersProvider);
  return members.where((m) => m.status == MemberStatus.expiringSoon).toList();
});
