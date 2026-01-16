import '../models/user.dart';
import '../models/enums.dart';

abstract class AuthRepository {
  Future<User?> getCurrentUser();
  Future<User> signIn(String email, String password);
  Future<User> signUp(String email, String password, String name);
  Future<void> signOut();
  Future<void> selectRole(UserRole role);
  Future<void> updateProfile({String? name, String? profileImageUrl});
}

class AuthRepositoryImpl implements AuthRepository {
  User? _currentUser;

  @override
  Future<User?> getCurrentUser() async {
    return _currentUser;
  }

  @override
  Future<User> signIn(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _currentUser = User(
      id: '1',
      email: email,
      name: '홍길동',
      role: UserRole.member,
      createdAt: DateTime.now(),
    );
    return _currentUser!;
  }

  @override
  Future<User> signUp(String email, String password, String name) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _currentUser = User(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      email: email,
      name: name,
      role: UserRole.member,
      createdAt: DateTime.now(),
    );
    return _currentUser!;
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
  }

  @override
  Future<void> selectRole(UserRole role) async {
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(role: role);
    }
  }

  @override
  Future<void> updateProfile({String? name, String? profileImageUrl}) async {
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(
        name: name ?? _currentUser!.name,
        profileImageUrl: profileImageUrl ?? _currentUser!.profileImageUrl,
      );
    }
  }
}
