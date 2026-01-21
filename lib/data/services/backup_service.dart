import 'dart:convert';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';

/// 데이터 백업/복원 서비스
class BackupService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// 트레이너 데이터 백업 (회원 목록, 커리큘럼, 일정 등)
  Future<BackupResult> exportTrainerData(String trainerId) async {
    try {
      final backupData = <String, dynamic>{
        'exportedAt': DateTime.now().toIso8601String(),
        'trainerId': trainerId,
        'version': '1.0.0',
      };

      // 1. 회원 목록 가져오기
      final membersSnapshot = await _firestore
          .collection('members')
          .where('trainerId', isEqualTo: trainerId)
          .get();

      backupData['members'] = membersSnapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();

      // 2. 커리큘럼 단계 가져오기
      final curriculumSnapshot = await _firestore
          .collection('curriculum_phases')
          .where('trainerId', isEqualTo: trainerId)
          .get();

      backupData['curriculumPhases'] = curriculumSnapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();

      // 3. 세션 제목 가져오기
      final sessionTitlesSnapshot = await _firestore
          .collection('session_titles')
          .where('trainerId', isEqualTo: trainerId)
          .get();

      backupData['sessionTitles'] = sessionTitlesSnapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();

      // 4. PT 기록 가져오기
      final sessionRecordsSnapshot = await _firestore
          .collection('session_records')
          .where('trainerId', isEqualTo: trainerId)
          .get();

      backupData['sessionRecords'] = sessionRecordsSnapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();

      // 5. 메모 가져오기
      final memosSnapshot = await _firestore
          .collection('memos')
          .where('trainerId', isEqualTo: trainerId)
          .get();

      backupData['memos'] = memosSnapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();

      // JSON 파일로 저장
      final directory = await getApplicationDocumentsDirectory();
      final dateStr = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final filePath = '${directory.path}/ptmate_backup_$dateStr.json';
      final file = File(filePath);
      await file.writeAsString(jsonEncode(backupData));

      final memberCount = (backupData['members'] as List).length;

      return BackupResult(
        success: true,
        filePath: filePath,
        message: '백업 완료: 회원 $memberCount명 데이터',
      );
    } catch (e) {
      return BackupResult(
        success: false,
        message: '백업 실패: $e',
      );
    }
  }

  /// 회원 데이터 백업 (인증 기록, 인바디 등)
  Future<BackupResult> exportMemberData(String memberId) async {
    try {
      final backupData = <String, dynamic>{
        'exportedAt': DateTime.now().toIso8601String(),
        'memberId': memberId,
        'version': '1.0.0',
      };

      // 1. 인증 기록 가져오기
      final verificationsSnapshot = await _firestore
          .collection('verifications')
          .where('memberId', isEqualTo: memberId)
          .get();

      backupData['verifications'] = verificationsSnapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();

      // 2. 인바디 기록 가져오기
      final bodyRecordsSnapshot = await _firestore
          .collection('body_records')
          .where('memberId', isEqualTo: memberId)
          .get();

      backupData['bodyRecords'] = bodyRecordsSnapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();

      // JSON 파일로 저장
      final directory = await getApplicationDocumentsDirectory();
      final dateStr = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final filePath = '${directory.path}/ptmate_member_backup_$dateStr.json';
      final file = File(filePath);
      await file.writeAsString(jsonEncode(backupData));

      final verificationCount = (backupData['verifications'] as List).length;

      return BackupResult(
        success: true,
        filePath: filePath,
        message: '백업 완료: 인증 기록 $verificationCount건',
      );
    } catch (e) {
      return BackupResult(
        success: false,
        message: '백업 실패: $e',
      );
    }
  }

  /// 백업 파일 목록 가져오기
  Future<List<BackupFileInfo>> getBackupFiles() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final files = directory.listSync()
          .whereType<File>()
          .where((f) => f.path.contains('ptmate_backup') && f.path.endsWith('.json'))
          .map((f) {
            final stat = f.statSync();
            return BackupFileInfo(
              path: f.path,
              fileName: f.path.split('/').last,
              size: stat.size,
              createdAt: stat.modified,
            );
          })
          .toList();

      // 최신순 정렬
      files.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return files;
    } catch (e) {
      return [];
    }
  }

  /// 백업 파일 삭제
  Future<bool> deleteBackupFile(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  /// 백업 데이터 복원 (트레이너용)
  Future<BackupResult> restoreTrainerData(String filePath, String trainerId) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        return BackupResult(
          success: false,
          message: '백업 파일을 찾을 수 없습니다',
        );
      }

      final content = await file.readAsString();
      final backupData = jsonDecode(content) as Map<String, dynamic>;

      // 버전 체크
      final version = backupData['version'] as String?;
      if (version == null) {
        return BackupResult(
          success: false,
          message: '유효하지 않은 백업 파일입니다',
        );
      }

      int restoredCount = 0;

      // 회원 데이터 복원
      final members = backupData['members'] as List<dynamic>? ?? [];
      for (final member in members) {
        final memberData = Map<String, dynamic>.from(member as Map);
        final memberId = memberData.remove('id') as String?;
        memberData['trainerId'] = trainerId; // 새 트레이너 ID로 업데이트

        if (memberId != null) {
          await _firestore.collection('members').doc(memberId).set(memberData, SetOptions(merge: true));
          restoredCount++;
        }
      }

      // 커리큘럼 복원
      final curriculumPhases = backupData['curriculumPhases'] as List<dynamic>? ?? [];
      for (final phase in curriculumPhases) {
        final phaseData = Map<String, dynamic>.from(phase as Map);
        final phaseId = phaseData.remove('id') as String?;
        phaseData['trainerId'] = trainerId;

        if (phaseId != null) {
          await _firestore.collection('curriculum_phases').doc(phaseId).set(phaseData, SetOptions(merge: true));
        }
      }

      // 세션 제목 복원
      final sessionTitles = backupData['sessionTitles'] as List<dynamic>? ?? [];
      for (final title in sessionTitles) {
        final titleData = Map<String, dynamic>.from(title as Map);
        final titleId = titleData.remove('id') as String?;
        titleData['trainerId'] = trainerId;

        if (titleId != null) {
          await _firestore.collection('session_titles').doc(titleId).set(titleData, SetOptions(merge: true));
        }
      }

      return BackupResult(
        success: true,
        message: '복원 완료: 회원 $restoredCount명',
      );
    } catch (e) {
      return BackupResult(
        success: false,
        message: '복원 실패: $e',
      );
    }
  }

  /// 사용자 데이터 완전 삭제 (회원 탈퇴 시)
  Future<BackupResult> deleteAllUserData(String userId, bool isTrainer) async {
    try {
      final batch = _firestore.batch();

      if (isTrainer) {
        // 트레이너 데이터 삭제
        // 1. 회원 데이터
        final members = await _firestore
            .collection('members')
            .where('trainerId', isEqualTo: userId)
            .get();
        for (final doc in members.docs) {
          batch.delete(doc.reference);
        }

        // 2. 커리큘럼
        final curriculum = await _firestore
            .collection('curriculum_phases')
            .where('trainerId', isEqualTo: userId)
            .get();
        for (final doc in curriculum.docs) {
          batch.delete(doc.reference);
        }

        // 3. 세션 제목
        final sessionTitles = await _firestore
            .collection('session_titles')
            .where('trainerId', isEqualTo: userId)
            .get();
        for (final doc in sessionTitles.docs) {
          batch.delete(doc.reference);
        }

        // 4. PT 기록
        final sessionRecords = await _firestore
            .collection('session_records')
            .where('trainerId', isEqualTo: userId)
            .get();
        for (final doc in sessionRecords.docs) {
          batch.delete(doc.reference);
        }

        // 5. 메모
        final memos = await _firestore
            .collection('memos')
            .where('trainerId', isEqualTo: userId)
            .get();
        for (final doc in memos.docs) {
          batch.delete(doc.reference);
        }
      } else {
        // 회원 데이터 삭제
        // 1. 인증 기록
        final verifications = await _firestore
            .collection('verifications')
            .where('memberId', isEqualTo: userId)
            .get();
        for (final doc in verifications.docs) {
          batch.delete(doc.reference);
        }

        // 2. 인바디 기록
        final bodyRecords = await _firestore
            .collection('body_records')
            .where('memberId', isEqualTo: userId)
            .get();
        for (final doc in bodyRecords.docs) {
          batch.delete(doc.reference);
        }
      }

      // 6. 알림
      final notifications = await _firestore
          .collection('notifications')
          .where('targetUserId', isEqualTo: userId)
          .get();
      for (final doc in notifications.docs) {
        batch.delete(doc.reference);
      }

      // 7. 채팅
      final chats = await _firestore
          .collection('chats')
          .where('participants', arrayContains: userId)
          .get();
      for (final doc in chats.docs) {
        batch.delete(doc.reference);
      }

      // 8. 사용자 문서
      batch.delete(_firestore.collection('users').doc(userId));

      await batch.commit();

      return BackupResult(
        success: true,
        message: '모든 데이터가 삭제되었습니다',
      );
    } catch (e) {
      return BackupResult(
        success: false,
        message: '데이터 삭제 실패: $e',
      );
    }
  }
}

/// 백업 결과
class BackupResult {
  final bool success;
  final String? filePath;
  final String message;

  BackupResult({
    required this.success,
    this.filePath,
    required this.message,
  });
}

/// 백업 파일 정보
class BackupFileInfo {
  final String path;
  final String fileName;
  final int size;
  final DateTime createdAt;

  BackupFileInfo({
    required this.path,
    required this.fileName,
    required this.size,
    required this.createdAt,
  });

  String get sizeFormatted {
    if (size < 1024) return '$size B';
    if (size < 1024 * 1024) return '${(size / 1024).toStringAsFixed(1)} KB';
    return '${(size / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
