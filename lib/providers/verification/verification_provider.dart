import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/verification.dart';
import '../../data/models/enums.dart';
import '../../data/repositories/verification_repository.dart';

// Repository Provider
final verificationRepositoryProvider = Provider<VerificationRepository>((ref) {
  return VerificationRepositoryImpl();
});

// 회원별 인증 기록 Provider (일회성 조회 - 레거시용)
final memberVerificationsFutureProvider = FutureProvider.family<List<Verification>, String>((ref, memberId) async {
  final repository = ref.watch(verificationRepositoryProvider);
  return repository.getVerifications(memberId);
});

// 회원별 인증 기록 Provider (실시간 스트림)
final memberVerificationsProvider = StreamProvider.family<List<Verification>, String>((ref, memberId) {
  final repository = ref.watch(verificationRepositoryProvider);
  return repository.getVerificationsStream(memberId);
});

// 오늘 인증 기록 Provider (실시간 스트림)
final todayVerificationsProvider = StreamProvider.family<List<Verification>, String>((ref, memberId) {
  final repository = ref.watch(verificationRepositoryProvider);
  return repository.getTodayVerificationsStream(memberId);
});

// 트레이너별 인증 기록 Provider (트레이너가 받은 모든 인증)
final trainerVerificationsProvider = FutureProvider.family<List<Verification>, String>((ref, trainerId) async {
  final repository = ref.watch(verificationRepositoryProvider);
  return repository.getVerificationsByTrainer(trainerId);
});

// 트레이너용 인증 실시간 스트림 Provider (회원 ID 목록 기반)
final trainerVerificationsStreamProvider = StreamProvider.family<List<Verification>, List<String>>((ref, memberIds) {
  final repository = ref.watch(verificationRepositoryProvider);
  return repository.getVerificationsByMemberIdsStream(memberIds);
});

// 인증 관리 StateNotifier
class VerificationNotifier extends StateNotifier<AsyncValue<List<Verification>>> {
  final VerificationRepository _repository;
  final String memberId;

  VerificationNotifier(this._repository, this.memberId) : super(const AsyncValue.loading()) {
    loadVerifications();
  }

  Future<void> loadVerifications() async {
    state = const AsyncValue.loading();
    try {
      final verifications = await _repository.getVerifications(memberId);
      state = AsyncValue.data(verifications);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addVerification(Verification verification) async {
    try {
      await _repository.addVerification(verification);
      await loadVerifications();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> addMealVerification({
    required String trainerId,
    required MealType mealType,
    required String imageUrl,
  }) async {
    final verification = Verification(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      memberId: memberId,
      trainerId: trainerId,
      type: VerificationType.meal,
      imageUrl: imageUrl,
      mealType: mealType,
      verifiedAt: DateTime.now(),
      createdAt: DateTime.now(),
    );
    await addVerification(verification);
  }

  Future<void> addExerciseVerification({
    required String trainerId,
    required String imageUrl,
    ExerciseType? exerciseType,
  }) async {
    final verification = Verification(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      memberId: memberId,
      trainerId: trainerId,
      type: VerificationType.exercise,
      imageUrl: imageUrl,
      exerciseType: exerciseType,
      verifiedAt: DateTime.now(),
      createdAt: DateTime.now(),
    );
    await addVerification(verification);
  }

  Future<void> addTrainerComment(String verificationId, String comment) async {
    try {
      await _repository.addTrainerComment(verificationId, comment);
      await loadVerifications();
    } catch (e) {
      rethrow;
    }
  }
}

// StateNotifier Provider
final verificationNotifierProvider = StateNotifierProvider.family<VerificationNotifier, AsyncValue<List<Verification>>, String>(
  (ref, memberId) {
    final repository = ref.watch(verificationRepositoryProvider);
    return VerificationNotifier(repository, memberId);
  },
);

// 트레이너용 인증 관리 StateNotifier
class TrainerVerificationNotifier extends StateNotifier<AsyncValue<List<Verification>>> {
  final VerificationRepository _repository;
  final String trainerId;
  List<String> _memberUserIds = [];

  TrainerVerificationNotifier(this._repository, this.trainerId) : super(const AsyncValue.loading()) {
    loadVerifications();
  }

  /// 회원 userId 목록 설정 (트레이너의 연결된 회원들)
  void setMemberUserIds(List<String> userIds) {
    // 목록이 같으면 리로드하지 않음 (무한 루프 방지)
    if (_listEquals(_memberUserIds, userIds)) return;
    _memberUserIds = userIds;
    loadVerifications();
  }

  bool _listEquals(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  Future<void> loadVerifications() async {
    state = const AsyncValue.loading();
    try {
      // 1. trainerId로 직접 조회
      final trainerVerifications = await _repository.getVerificationsByTrainer(trainerId);

      // 2. 연결된 회원들의 userId로도 조회 (trainerId가 빈 경우 대비)
      List<Verification> memberVerifications = [];
      if (_memberUserIds.isNotEmpty) {
        memberVerifications = await _repository.getVerificationsByMemberIds(_memberUserIds);
      }

      // 중복 제거하여 합치기
      final allVerifications = <String, Verification>{};
      for (final v in trainerVerifications) {
        allVerifications[v.id] = v;
      }
      for (final v in memberVerifications) {
        allVerifications[v.id] = v;
      }

      final verifications = allVerifications.values.toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

      state = AsyncValue.data(verifications);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addComment(String verificationId, String comment) async {
    try {
      await _repository.addTrainerComment(verificationId, comment);
      await loadVerifications();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> markAsChecked(String verificationId) async {
    try {
      await _repository.markAsChecked(verificationId);
      await loadVerifications();
    } catch (e) {
      rethrow;
    }
  }

  List<Verification> get mealVerifications {
    return state.value?.where((v) => v.type == VerificationType.meal).toList() ?? [];
  }

  List<Verification> get exerciseVerifications {
    return state.value?.where((v) => v.type == VerificationType.exercise).toList() ?? [];
  }

  List<Verification> get uncheckedVerifications {
    return state.value?.where((v) => !v.isChecked).toList() ?? [];
  }
}

// 트레이너용 StateNotifier Provider
final trainerVerificationNotifierProvider = StateNotifierProvider.family<TrainerVerificationNotifier, AsyncValue<List<Verification>>, String>(
  (ref, trainerId) {
    final repository = ref.watch(verificationRepositoryProvider);
    return TrainerVerificationNotifier(repository, trainerId);
  },
);
