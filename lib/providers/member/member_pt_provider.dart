import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/user.dart';
import '../../data/services/firestore_service.dart';
import '../../providers/members/members_provider.dart';

final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  return FirestoreService();
});

/// 회원의 PT 정보 (트레이너에게 등록된 정보)
class MemberPTInfo {
  final Member? memberData;
  final User? trainerData;
  final bool isLoading;
  final String? error;

  const MemberPTInfo({
    this.memberData,
    this.trainerData,
    this.isLoading = false,
    this.error,
  });

  // 등록된 회원인지 확인
  bool get isRegistered => memberData != null;

  // 현재 회차
  int get currentSession => memberData?.currentSession ?? 0;

  // 총 회차
  int get totalSessions => memberData?.totalSessions ?? 0;

  // 남은 회차
  int get remainingSessions => totalSessions - currentSession;

  // 트레이너 이름
  String get trainerName => trainerData?.name ?? '트레이너';

  MemberPTInfo copyWith({
    Member? memberData,
    User? trainerData,
    bool? isLoading,
    String? error,
  }) {
    return MemberPTInfo(
      memberData: memberData ?? this.memberData,
      trainerData: trainerData ?? this.trainerData,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class MemberPTParams {
  final String memberId;
  final String trainerId;

  const MemberPTParams({required this.memberId, required this.trainerId});

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MemberPTParams &&
        other.memberId == memberId &&
        other.trainerId == trainerId;
  }

  @override
  int get hashCode => memberId.hashCode ^ trainerId.hashCode;
}

/// 회원 PT 정보 실시간 스트림 Provider (트레이너가 업데이트하면 자동 반영)
final memberPTStreamProvider =
    StreamProvider.family<Member?, MemberPTParams>((ref, params) {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.myPTInfoStream(params.memberId, params.trainerId);
});

/// 트레이너 정보 Provider
final trainerInfoProvider =
    FutureProvider.family<User?, String>((ref, trainerId) {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.getTrainer(trainerId);
});

/// 회원 PT 정보 Provider (실시간 스트림 + 트레이너 정보 결합)
/// Parameters: {memberId, trainerId}
final memberPTProvider =
    Provider.family<MemberPTInfo, MemberPTParams>((ref, params) {
  final ptStreamAsync = ref.watch(memberPTStreamProvider(params));
  final trainerAsync = ref.watch(trainerInfoProvider(params.trainerId));

  return ptStreamAsync.when(
    data: (memberData) {
      final trainerData = trainerAsync.valueOrNull;
      return MemberPTInfo(
        memberData: memberData,
        trainerData: trainerData,
        isLoading: false,
      );
    },
    loading: () => const MemberPTInfo(isLoading: true),
    error: (error, stack) => MemberPTInfo(
      isLoading: false,
      error: error.toString(),
    ),
  );
});
