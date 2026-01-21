import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/config/supabase_config.dart';

class LocalStorageService {
  static LocalStorageService? _instance;
  static LocalStorageService get instance => _instance ??= LocalStorageService._();

  LocalStorageService._();

  SupabaseStorageClient get _storage => Supabase.instance.client.storage;

  /// 앱 내부 저장소 경로 가져오기
  Future<Directory> get _appDir async {
    final dir = await getApplicationDocumentsDirectory();
    return dir;
  }

  /// 인증 이미지/영상을 Supabase Storage에 업로드하고 URL 반환
  Future<String> saveVerificationImage({
    required String memberId,
    required String type,
    required File imageFile,
  }) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;

    // 파일 확장자 확인
    final filePath = imageFile.path.toLowerCase();
    String extension = 'jpg';

    if (filePath.endsWith('.mp4')) {
      extension = 'mp4';
    } else if (filePath.endsWith('.mov')) {
      extension = 'mov';
    } else if (filePath.endsWith('.png')) {
      extension = 'png';
    } else if (filePath.endsWith('.heic')) {
      extension = 'heic';
    } else if (filePath.endsWith('.jpeg')) {
      extension = 'jpeg';
    }

    try {
      final safeType = _sanitizeKey(type);
      final fileName = '${safeType}_$timestamp.$extension';
      final storagePath = '$memberId/$fileName';

      // Supabase Storage에 업로드
      await _storage.from(SupabaseConfig.verificationsBucket).upload(
            storagePath,
            imageFile,
            fileOptions: const FileOptions(upsert: true),
          );

      // Public URL 반환
      final downloadUrl = _storage
          .from(SupabaseConfig.verificationsBucket)
          .getPublicUrl(storagePath);

      return downloadUrl;
    } catch (e) {
      throw Exception('파일 업로드 실패: $e');
    }
  }

  /// 인증 이미지를 Supabase Storage에 업로드하고 URL 반환 (웹용 - Uint8List 기반)
  Future<String> saveVerificationImageBytes({
    required String memberId,
    required String type,
    required Uint8List imageBytes,
    required String fileName,
  }) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;

    // 파일 확장자 확인
    String extension = _getFileExtension(fileName);

    try {
      final safeType = _sanitizeKey(type);
      final uploadFileName = '${safeType}_$timestamp.$extension';
      final storagePath = '$memberId/$uploadFileName';

      // Supabase Storage에 바이트 데이터로 업로드
      await _storage.from(SupabaseConfig.verificationsBucket).uploadBinary(
            storagePath,
            imageBytes,
            fileOptions: FileOptions(
              upsert: true,
              contentType: _getContentType(extension),
            ),
          );

      // Public URL 반환
      final downloadUrl = _storage
          .from(SupabaseConfig.verificationsBucket)
          .getPublicUrl(storagePath);

      return downloadUrl;
    } catch (e) {
      throw Exception('파일 업로드 실패: $e');
    }
  }

  /// MIME 타입 반환
  String _getContentType(String extension) {
    switch (extension) {
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      case 'mp4':
        return 'video/mp4';
      case 'mov':
        return 'video/quicktime';
      case 'heic':
        return 'image/heic';
      default:
        return 'image/jpeg';
    }
  }

  /// 프로필 이미지를 Supabase Storage에 업로드하고 URL 반환
  Future<String> saveProfileImage({
    required String userId,
    required File imageFile,
  }) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final extension = _getFileExtension(imageFile.path);

    try {
      final fileName = 'profile_$timestamp.$extension';
      final storagePath = '$userId/$fileName';

      // Supabase Storage에 업로드
      await _storage.from(SupabaseConfig.profilesBucket).upload(
            storagePath,
            imageFile,
            fileOptions: const FileOptions(upsert: true),
          );

      // Public URL 반환
      final downloadUrl = _storage
          .from(SupabaseConfig.profilesBucket)
          .getPublicUrl(storagePath);

      return downloadUrl;
    } catch (e) {
      throw Exception('프로필 이미지 업로드 실패: $e');
    }
  }

  /// 신체기록 사진을 Supabase Storage에 업로드하고 URL 반환
  Future<String> saveBodyRecordImage({
    required String memberId,
    required String type, // 'inbody', 'front', 'side', 'back'
    required File imageFile,
  }) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final extension = _getFileExtension(imageFile.path);

    try {
      final safeType = _sanitizeKey(type);
      final fileName = '${safeType}_$timestamp.$extension';
      final storagePath = '$memberId/$fileName';

      // Supabase Storage에 업로드
      await _storage.from(SupabaseConfig.bodyRecordsBucket).upload(
            storagePath,
            imageFile,
            fileOptions: const FileOptions(upsert: true),
          );

      // Public URL 반환
      final downloadUrl = _storage
          .from(SupabaseConfig.bodyRecordsBucket)
          .getPublicUrl(storagePath);

      return downloadUrl;
    } catch (e) {
      throw Exception('신체기록 사진 업로드 실패: $e');
    }
  }

  /// 채팅 이미지를 Supabase Storage에 업로드하고 URL 반환
  Future<String> saveChatImage({
    required String chatRoomId,
    required String senderId,
    required File imageFile,
  }) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final extension = _getFileExtension(imageFile.path);

    try {
      final fileName = '${senderId}_$timestamp.$extension';
      final storagePath = '$chatRoomId/$fileName';

      // Supabase Storage에 업로드
      await _storage.from(SupabaseConfig.chatImagesBucket).upload(
            storagePath,
            imageFile,
            fileOptions: const FileOptions(upsert: true),
          );

      // Public URL 반환
      final downloadUrl = _storage
          .from(SupabaseConfig.chatImagesBucket)
          .getPublicUrl(storagePath);

      return downloadUrl;
    } catch (e) {
      throw Exception('채팅 이미지 업로드 실패: $e');
    }
  }

  /// 파일 확장자 추출
  String _getFileExtension(String filePath) {
    final path = filePath.toLowerCase();
    if (path.endsWith('.mp4')) return 'mp4';
    if (path.endsWith('.mov')) return 'mov';
    if (path.endsWith('.png')) return 'png';
    if (path.endsWith('.heic')) return 'heic';
    if (path.endsWith('.jpeg')) return 'jpeg';
    if (path.endsWith('.gif')) return 'gif';
    return 'jpg';
  }

  /// Storage 경로에서 한글/특수문자 제거 (Supabase는 ASCII만 지원)
  String _sanitizeKey(String key) {
    // 한글을 영어로 변환
    final koreanToEnglish = {
      '아침': 'breakfast',
      '점심': 'lunch',
      '저녁': 'dinner',
      '간식': 'snack',
      '운동': 'exercise',
      '식단': 'meal',
    };

    String sanitized = key;
    koreanToEnglish.forEach((korean, english) {
      sanitized = sanitized.replaceAll(korean, english);
    });

    // 남은 비ASCII 문자 제거
    sanitized = sanitized.replaceAll(RegExp(r'[^\x00-\x7F]'), '');

    return sanitized;
  }

  /// 로컬 파일 삭제
  Future<void> deleteFile(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      // 삭제 실패해도 무시
    }
  }

  /// 회원의 모든 인증 파일 삭제
  Future<void> deleteAllVerifications(String memberId) async {
    try {
      final appDir = await _appDir;
      final verificationDir = Directory('${appDir.path}/verifications/$memberId');

      if (await verificationDir.exists()) {
        await verificationDir.delete(recursive: true);
      }
    } catch (e) {
      // 삭제 실패해도 무시
    }
  }
}
