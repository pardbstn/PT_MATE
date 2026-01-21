import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/verification.dart';

abstract class VerificationRepository {
  Future<List<Verification>> getVerifications(String memberId);
  Stream<List<Verification>> getVerificationsStream(String memberId);
  Future<List<Verification>> getTodayVerifications(String memberId);
  Stream<List<Verification>> getTodayVerificationsStream(String memberId);
  Future<List<Verification>> getVerificationsByDate(String memberId, DateTime date);
  Future<Verification> addVerification(Verification verification);
  Future<void> addTrainerComment(String verificationId, String comment);
  Future<List<Verification>> getVerificationsByTrainer(String trainerId);
  Future<List<Verification>> getVerificationsByMemberIds(List<String> memberIds);
  Stream<List<Verification>> getVerificationsByMemberIdsStream(List<String> memberIds);
  Future<void> markAsChecked(String verificationId);
  Future<void> deleteVerification(String verificationId);
  Future<int> deleteAllVerifications();
}

class VerificationRepositoryImpl implements VerificationRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _verificationsCollection =>
      _firestore.collection('verifications');

  @override
  Future<List<Verification>> getVerifications(String memberId) async {
    // 인덱스 없이 사용 가능하도록 클라이언트 측에서 정렬
    final snapshot = await _verificationsCollection
        .where('memberId', isEqualTo: memberId)
        .get();

    final verifications = snapshot.docs
        .map((doc) => Verification.fromJson(doc.data()))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return verifications;
  }

  @override
  Stream<List<Verification>> getVerificationsStream(String memberId) {
    return _verificationsCollection
        .where('memberId', isEqualTo: memberId)
        .snapshots()
        .map((snapshot) {
      final verifications = snapshot.docs
          .map((doc) => Verification.fromJson(doc.data()))
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return verifications;
    });
  }

  @override
  Future<List<Verification>> getTodayVerifications(String memberId) async {
    // Client-side filtering to avoid ISO8601 string comparison issues
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final snapshot = await _verificationsCollection
        .where('memberId', isEqualTo: memberId)
        .get();

    final verifications = snapshot.docs
        .map((doc) => Verification.fromJson(doc.data()))
        .where((v) => v.createdAt.isAfter(startOfDay.subtract(const Duration(seconds: 1))) &&
                      v.createdAt.isBefore(endOfDay))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return verifications;
  }

  @override
  Stream<List<Verification>> getTodayVerificationsStream(String memberId) {
    // Client-side filtering to avoid ISO8601 string comparison issues
    return _verificationsCollection
        .where('memberId', isEqualTo: memberId)
        .snapshots()
        .map((snapshot) {
      final now = DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      final verifications = snapshot.docs
          .map((doc) => Verification.fromJson(doc.data()))
          .where((v) => v.createdAt.isAfter(startOfDay.subtract(const Duration(seconds: 1))) &&
                        v.createdAt.isBefore(endOfDay))
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return verifications;
    });
  }

  @override
  Future<List<Verification>> getVerificationsByDate(String memberId, DateTime date) async {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final snapshot = await _verificationsCollection
        .where('memberId', isEqualTo: memberId)
        .where('createdAt', isGreaterThanOrEqualTo: startOfDay.toIso8601String())
        .where('createdAt', isLessThan: endOfDay.toIso8601String())
        .get();

    final verifications = snapshot.docs
        .map((doc) => Verification.fromJson(doc.data()))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return verifications;
  }

  @override
  Future<Verification> addVerification(Verification verification) async {
    await _verificationsCollection.doc(verification.id).set(verification.toJson());
    return verification;
  }

  @override
  Future<void> addTrainerComment(String verificationId, String comment) async {
    await _verificationsCollection.doc(verificationId).update({
      'trainerComment': comment,
      'isChecked': true,
    });
  }

  @override
  Future<List<Verification>> getVerificationsByTrainer(String trainerId) async {
    // 인덱스 없이 사용 가능하도록 클라이언트 측에서 정렬
    final snapshot = await _verificationsCollection
        .where('trainerId', isEqualTo: trainerId)
        .get();

    final verifications = snapshot.docs
        .map((doc) => Verification.fromJson(doc.data()))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return verifications;
  }

  @override
  /// 여러 회원 ID로 인증 조회 (트레이너의 회원 목록 기반)
  Future<List<Verification>> getVerificationsByMemberIds(List<String> memberIds) async {
    if (memberIds.isEmpty) return [];

    // Firestore는 whereIn으로 최대 10개까지만 조회 가능하므로 분할 처리
    final List<Verification> allVerifications = [];

    for (var i = 0; i < memberIds.length; i += 10) {
      final chunk = memberIds.sublist(i, i + 10 > memberIds.length ? memberIds.length : i + 10);
      final snapshot = await _verificationsCollection
          .where('memberId', whereIn: chunk)
          .get();

      allVerifications.addAll(
        snapshot.docs.map((doc) => Verification.fromJson(doc.data())),
      );
    }

    allVerifications.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return allVerifications;
  }

  @override
  /// 여러 회원 ID로 인증 실시간 스트림 (트레이너용)
  Stream<List<Verification>> getVerificationsByMemberIdsStream(List<String> memberIds) {
    if (memberIds.isEmpty) return Stream.value([]);

    // 전체 verifications 컬렉션을 구독하고 클라이언트에서 필터링
    return _verificationsCollection
        .snapshots()
        .map((snapshot) {
      final verifications = snapshot.docs
          .map((doc) => Verification.fromJson(doc.data()))
          .where((v) => memberIds.contains(v.memberId))
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return verifications;
    });
  }

  @override
  Future<void> markAsChecked(String verificationId) async {
    await _verificationsCollection.doc(verificationId).update({
      'isChecked': true,
    });
  }

  @override
  Future<void> deleteVerification(String verificationId) async {
    await _verificationsCollection.doc(verificationId).delete();
  }

  @override
  Future<int> deleteAllVerifications() async {
    final snapshot = await _verificationsCollection.get();
    int count = 0;
    for (final doc in snapshot.docs) {
      await doc.reference.delete();
      count++;
    }
    return count;
  }
}
