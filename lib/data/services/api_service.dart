/// API 통신 서비스
/// 실제 백엔드 연동 시 구현
abstract class ApiService {
  Future<Map<String, dynamic>> get(String endpoint);
  Future<Map<String, dynamic>> post(String endpoint, Map<String, dynamic> data);
  Future<Map<String, dynamic>> put(String endpoint, Map<String, dynamic> data);
  Future<void> delete(String endpoint);
}

class ApiServiceImpl implements ApiService {
  // 기본 URL (실제 서버 주소로 변경)
  final String baseUrl = 'https://api.ptmate.com';

  @override
  Future<Map<String, dynamic>> get(String endpoint) async {
    // TODO: 실제 HTTP GET 요청 구현
    await Future.delayed(const Duration(milliseconds: 300));
    return {};
  }

  @override
  Future<Map<String, dynamic>> post(String endpoint, Map<String, dynamic> data) async {
    // TODO: 실제 HTTP POST 요청 구현
    await Future.delayed(const Duration(milliseconds: 300));
    return {};
  }

  @override
  Future<Map<String, dynamic>> put(String endpoint, Map<String, dynamic> data) async {
    // TODO: 실제 HTTP PUT 요청 구현
    await Future.delayed(const Duration(milliseconds: 300));
    return {};
  }

  @override
  Future<void> delete(String endpoint) async {
    // TODO: 실제 HTTP DELETE 요청 구현
    await Future.delayed(const Duration(milliseconds: 300));
  }
}
