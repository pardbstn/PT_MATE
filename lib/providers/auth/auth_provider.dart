import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../../data/models/enums.dart';
import '../../data/models/user.dart';
import '../../data/services/firestore_service.dart';
import '../../data/services/fcm_service.dart';

class AuthState {
  final AuthStatus status;
  final User? user;
  final String? errorMessage;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.errorMessage,
  });

  AuthState copyWith({
    AuthStatus? status,
    User? user,
    String? errorMessage,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState());

  final firebase_auth.FirebaseAuth _firebaseAuth = firebase_auth.FirebaseAuth.instance;
  final FirestoreService _firestoreService = FirestoreService();
  final FCMService _fcmService = FCMService();

  Future<void> checkAuthStatus() async {
    final firebaseUser = _firebaseAuth.currentUser;
    if (firebaseUser != null) {
      // Firestore에서 사용자 정보 가져오기
      final firestoreUser = await _firestoreService.getUser(firebaseUser.uid);
      if (firestoreUser != null) {
        state = AuthState(status: AuthStatus.authenticated, user: firestoreUser);
        // FCM 토큰 저장 및 갱신 리스너 등록
        await _fcmService.saveUserToken(firestoreUser.id);
        _fcmService.onTokenRefresh(firestoreUser.id);
      } else {
        // Firestore에 사용자 정보가 없으면 생성하고 저장
        final user = User(
          id: firebaseUser.uid,
          email: firebaseUser.email ?? '',
          name: firebaseUser.displayName ?? '사용자',
          role: UserRole.trainer,
          createdAt: DateTime.now(),
        );
        // Firestore에 저장
        await _firestoreService.saveUser(user);
        // FCM 토큰 저장
        await _fcmService.saveUserToken(user.id);
        _fcmService.onTokenRefresh(user.id);
        state = AuthState(status: AuthStatus.authenticated, user: user);
      }
    } else {
      state = const AuthState(status: AuthStatus.unauthenticated);
    }
  }

  Future<void> signInWithEmail(String email, String password) async {
    state = state.copyWith(status: AuthStatus.initial);
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final firebaseUser = credential.user;
      if (firebaseUser != null) {
        // Firestore에서 사용자 정보 가져오기
        final firestoreUser = await _firestoreService.getUser(firebaseUser.uid);
        if (firestoreUser != null) {
          state = AuthState(status: AuthStatus.authenticated, user: firestoreUser);
          // FCM 토큰 저장
          await _fcmService.saveUserToken(firestoreUser.id);
          _fcmService.onTokenRefresh(firestoreUser.id);
        } else {
          // Firestore에 정보가 없으면 생성하고 저장
          final user = User(
            id: firebaseUser.uid,
            email: firebaseUser.email ?? '',
            name: firebaseUser.displayName ?? '사용자',
            role: UserRole.trainer,
            createdAt: DateTime.now(),
          );
          // Firestore에 저장
          await _firestoreService.saveUser(user);
          // FCM 토큰 저장
          await _fcmService.saveUserToken(user.id);
          _fcmService.onTokenRefresh(user.id);
          state = AuthState(status: AuthStatus.authenticated, user: user);
        }
      }
    } on firebase_auth.FirebaseAuthException catch (e) {
      String message = '로그인에 실패했습니다';
      if (e.code == 'user-not-found') {
        message = '등록되지 않은 이메일입니다';
      } else if (e.code == 'wrong-password') {
        message = '비밀번호가 틀렸습니다';
      } else if (e.code == 'invalid-email') {
        message = '이메일 형식이 올바르지 않습니다';
      } else if (e.code == 'invalid-credential') {
        message = '이메일 또는 비밀번호가 올바르지 않습니다';
      }
      state = AuthState(
        status: AuthStatus.unauthenticated,
        errorMessage: message,
      );
    } catch (e) {
      state = AuthState(
        status: AuthStatus.unauthenticated,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> signUp(String email, String password, String name) async {
    // 에러 메시지 초기화
    state = const AuthState(status: AuthStatus.initial, errorMessage: null);

    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final firebaseUser = credential.user;
      if (firebaseUser != null) {
        await firebaseUser.updateDisplayName(name);
        final user = User(
          id: firebaseUser.uid,
          email: firebaseUser.email ?? '',
          name: name,
          role: UserRole.trainer,
          createdAt: DateTime.now(),
        );
        // Firestore에 사용자 정보 저장
        await _firestoreService.saveUser(user);
        // FCM 토큰 저장 (시뮬레이터에서는 스킵됨)
        try {
          await _fcmService.saveUserToken(user.id);
          _fcmService.onTokenRefresh(user.id);
        } catch (fcmError) {
          // FCM 오류는 무시 (시뮬레이터 등)
          debugPrint('FCM 토큰 저장 실패 (무시됨): $fcmError');
        }
        state = AuthState(status: AuthStatus.authenticated, user: user);
      } else {
        state = const AuthState(
          status: AuthStatus.unauthenticated,
          errorMessage: '회원가입에 실패했습니다',
        );
      }
    } on firebase_auth.FirebaseAuthException catch (e) {
      String message = '회원가입에 실패했습니다';
      if (e.code == 'email-already-in-use') {
        message = '이미 사용 중인 이메일입니다';
      } else if (e.code == 'weak-password') {
        message = '비밀번호가 너무 약합니다 (6자 이상)';
      } else if (e.code == 'invalid-email') {
        message = '이메일 형식이 올바르지 않습니다';
      } else if (e.code == 'operation-not-allowed') {
        message = '이메일/비밀번호 로그인이 비활성화되어 있습니다';
      } else {
        message = '회원가입 실패: ${e.message ?? e.code}';
      }
      state = AuthState(
        status: AuthStatus.unauthenticated,
        errorMessage: message,
      );
    } catch (e) {
      state = AuthState(
        status: AuthStatus.unauthenticated,
        errorMessage: '오류가 발생했습니다: $e',
      );
    }
  }

  Future<void> selectRole(UserRole role) async {
    if (state.user != null) {
      final updatedUser = User(
        id: state.user!.id,
        email: state.user!.email,
        name: state.user!.name,
        role: role,
        createdAt: state.user!.createdAt,
      );
      // Firestore에 역할 업데이트
      await _firestoreService.updateUserRole(state.user!.id, role.value);
      state = state.copyWith(user: updatedUser);
    }
  }

  Future<void> signOut() async {
    await _firebaseAuth.signOut();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  Future<void> updateUserName(String newName) async {
    if (state.user != null) {
      final updatedUser = User(
        id: state.user!.id,
        email: state.user!.email,
        name: newName,
        role: state.user!.role,
        createdAt: state.user!.createdAt,
      );
      // Firestore에 이름 업데이트
      await _firestoreService.updateUserName(state.user!.id, newName);
      // Firebase Auth 프로필도 업데이트
      await _firebaseAuth.currentUser?.updateDisplayName(newName);
      state = state.copyWith(user: updatedUser);
    }
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});

final currentUserProvider = Provider<User?>((ref) {
  return ref.watch(authProvider).user;
});

final userRoleProvider = Provider<UserRole?>((ref) {
  return ref.watch(currentUserProvider)?.role;
});

final isTrainerProvider = Provider<bool>((ref) {
  return ref.watch(userRoleProvider) == UserRole.trainer;
});
