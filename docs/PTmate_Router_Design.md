# PTmate Navigator 라우팅 구조 설계서

## 개요

- **Router Package**: go_router (^14.0.0)
- **패턴**: Nested Navigation + Shell Route
- **인증 기반 리다이렉트**: 역할(PT쌤/회원)에 따른 분기

---

## 1. 라우트 구조 개요

### 1.1 전체 라우트 트리

```
/
├── /splash                          # 스플래시
├── /auth                            # 인증 플로우
│   ├── /login                       # 로그인
│   ├── /signup                      # 회원가입
│   ├── /role-selection              # 역할 선택
│   ├── /trainer-onboarding          # 트레이너 온보딩
│   └── /member-onboarding           # 회원 온보딩
│
├── /trainer                         # PT쌤 (ShellRoute)
│   ├── /home                        # 홈 (오늘 수업)
│   ├── /calendar                    # 캘린더
│   │   └── /add                     # 일정 추가
│   ├── /members                     # 회원 목록
│   │   ├── /add                     # 회원 추가
│   │   └── /:memberId               # 회원 상세
│   │       ├── /curriculum          # 커리큘럼
│   │       │   └── /:sessionNumber  # 회차별 운동
│   │       │       └── /add-exercise# 운동 추가
│   │       ├── /memo                # 관리 메모
│   │       ├── /verification        # 인증 피드
│   │       ├── /body-records        # 인바디 기록
│   │       ├── /history             # 수업 이력
│   │       └── /invite              # 회원 초대
│   └── /chat                        # 채팅 목록
│       └── /:chatRoomId             # 채팅방
│
├── /member                          # 회원 (ShellRoute)
│   ├── /home                        # 홈 (오늘 할 일)
│   │   └── /today-session           # 오늘 수업 상세
│   ├── /schedule                    # 일정
│   │   └── /:sessionNumber          # 수업 상세
│   ├── /verification                # 기록 (인증)
│   │   ├── /meal-camera             # 식단 카메라
│   │   ├── /exercise-camera         # 운동 카메라
│   │   └── /history                 # 인증 히스토리
│   ├── /chat                        # 채팅
│   ├── /status                      # PT 현황
│   └── /body-records                # 인바디 기록
│       └── /add                     # 기록 추가
│
└── /settings                        # 설정 (공통)
    ├── /profile                     # 프로필 수정
    └── /notifications               # 알림 설정
```

### 1.2 라우트 상수 정의

```dart
// lib/presentation/router/app_routes.dart

abstract class AppRoutes {
  // Splash & Auth
  static const splash = '/splash';
  static const login = '/auth/login';
  static const signup = '/auth/signup';
  static const roleSelection = '/auth/role-selection';
  static const trainerOnboarding = '/auth/trainer-onboarding';
  static const memberOnboarding = '/auth/member-onboarding';

  // Trainer Routes
  static const trainerHome = '/trainer/home';
  static const trainerCalendar = '/trainer/calendar';
  static const trainerCalendarAdd = '/trainer/calendar/add';
  static const trainerMembers = '/trainer/members';
  static const trainerMemberAdd = '/trainer/members/add';
  static const trainerMemberDetail = '/trainer/members/:memberId';
  static const trainerMemberCurriculum = '/trainer/members/:memberId/curriculum';
  static const trainerMemberSession = '/trainer/members/:memberId/curriculum/:sessionNumber';
  static const trainerMemberAddExercise = '/trainer/members/:memberId/curriculum/:sessionNumber/add-exercise';
  static const trainerMemberMemo = '/trainer/members/:memberId/memo';
  static const trainerMemberVerification = '/trainer/members/:memberId/verification';
  static const trainerMemberBodyRecords = '/trainer/members/:memberId/body-records';
  static const trainerMemberHistory = '/trainer/members/:memberId/history';
  static const trainerMemberInvite = '/trainer/members/:memberId/invite';
  static const trainerChat = '/trainer/chat';
  static const trainerChatRoom = '/trainer/chat/:chatRoomId';

  // Member Routes
  static const memberHome = '/member/home';
  static const memberTodaySession = '/member/home/today-session';
  static const memberSchedule = '/member/schedule';
  static const memberSessionDetail = '/member/schedule/:sessionNumber';
  static const memberVerification = '/member/verification';
  static const memberMealCamera = '/member/verification/meal-camera';
  static const memberExerciseCamera = '/member/verification/exercise-camera';
  static const memberVerificationHistory = '/member/verification/history';
  static const memberChat = '/member/chat';
  static const memberStatus = '/member/status';
  static const memberBodyRecords = '/member/body-records';
  static const memberBodyRecordAdd = '/member/body-records/add';

  // Settings (Common)
  static const settings = '/settings';
  static const settingsProfile = '/settings/profile';
  static const settingsNotifications = '/settings/notifications';

  // Helper methods for dynamic routes
  static String trainerMemberDetailPath(String memberId) => 
      '/trainer/members/$memberId';
  
  static String trainerMemberCurriculumPath(String memberId) => 
      '/trainer/members/$memberId/curriculum';
  
  static String trainerMemberSessionPath(String memberId, int sessionNumber) => 
      '/trainer/members/$memberId/curriculum/$sessionNumber';
  
  static String trainerMemberAddExercisePath(String memberId, int sessionNumber) => 
      '/trainer/members/$memberId/curriculum/$sessionNumber/add-exercise';
  
  static String trainerMemberMemoPath(String memberId) => 
      '/trainer/members/$memberId/memo';
  
  static String trainerMemberVerificationPath(String memberId) => 
      '/trainer/members/$memberId/verification';
  
  static String trainerMemberBodyRecordsPath(String memberId) => 
      '/trainer/members/$memberId/body-records';
  
  static String trainerMemberHistoryPath(String memberId) => 
      '/trainer/members/$memberId/history';
  
  static String trainerMemberInvitePath(String memberId) => 
      '/trainer/members/$memberId/invite';
  
  static String trainerChatRoomPath(String chatRoomId) => 
      '/trainer/chat/$chatRoomId';
  
  static String memberSessionDetailPath(int sessionNumber) => 
      '/member/schedule/$sessionNumber';
}
```

---

## 2. Router 구현

### 2.1 메인 라우터 설정

```dart
// lib/presentation/router/app_router.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Router Provider
final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);
  
  return GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: true,
    refreshListenable: GoRouterRefreshStream(ref.read(authProvider.notifier).stream),
    redirect: (context, state) => _handleRedirect(authState, state),
    routes: [
      // Splash
      GoRoute(
        path: AppRoutes.splash,
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      
      // Auth Routes
      ..._authRoutes,
      
      // Trainer Shell Route
      _trainerShellRoute,
      
      // Member Shell Route
      _memberShellRoute,
      
      // Settings Routes
      ..._settingsRoutes,
    ],
    errorBuilder: (context, state) => ErrorScreen(error: state.error),
  );
});

// Redirect Logic
String? _handleRedirect(AuthState authState, GoRouterState state) {
  final isLoggedIn = authState.status == AuthStatus.authenticated;
  final isAuthRoute = state.matchedLocation.startsWith('/auth');
  final isSplash = state.matchedLocation == AppRoutes.splash;
  
  // 스플래시에서 로딩 중이면 대기
  if (isSplash && authState.status == AuthStatus.initial) {
    return null;
  }
  
  // 로그인 안 됨 + 인증 페이지 아님 → 로그인으로
  if (!isLoggedIn && !isAuthRoute && !isSplash) {
    return AppRoutes.login;
  }
  
  // 로그인 됨 + 인증 페이지 → 역할에 따라 홈으로
  if (isLoggedIn && (isAuthRoute || isSplash)) {
    final user = authState.user;
    if (user?.role == UserRole.trainer) {
      return AppRoutes.trainerHome;
    } else if (user?.role == UserRole.member) {
      return AppRoutes.memberHome;
    } else {
      // 역할 미선택 → 역할 선택 화면
      return AppRoutes.roleSelection;
    }
  }
  
  // PT쌤이 회원 라우트 접근 시도 → PT쌤 홈으로
  if (isLoggedIn && 
      authState.user?.role == UserRole.trainer && 
      state.matchedLocation.startsWith('/member')) {
    return AppRoutes.trainerHome;
  }
  
  // 회원이 PT쌤 라우트 접근 시도 → 회원 홈으로
  if (isLoggedIn && 
      authState.user?.role == UserRole.member && 
      state.matchedLocation.startsWith('/trainer')) {
    return AppRoutes.memberHome;
  }
  
  return null;
}
```

### 2.2 인증 라우트

```dart
// Auth Routes
final _authRoutes = [
  GoRoute(
    path: AppRoutes.login,
    name: 'login',
    builder: (context, state) => const LoginScreen(),
  ),
  GoRoute(
    path: AppRoutes.signup,
    name: 'signup',
    builder: (context, state) => const SignUpScreen(),
  ),
  GoRoute(
    path: AppRoutes.roleSelection,
    name: 'role-selection',
    builder: (context, state) => const RoleSelectionScreen(),
  ),
  GoRoute(
    path: AppRoutes.trainerOnboarding,
    name: 'trainer-onboarding',
    builder: (context, state) => const TrainerOnboardingScreen(),
  ),
  GoRoute(
    path: AppRoutes.memberOnboarding,
    name: 'member-onboarding',
    builder: (context, state) => const MemberOnboardingScreen(),
  ),
];
```

### 2.3 PT쌤 Shell Route

```dart
// Trainer Shell Route (Bottom Navigation 포함)
final _trainerShellRoute = ShellRoute(
  navigatorKey: _trainerShellNavigatorKey,
  builder: (context, state, child) => TrainerShellScreen(child: child),
  routes: [
    // Home Tab
    GoRoute(
      path: AppRoutes.trainerHome,
      name: 'trainer-home',
      pageBuilder: (context, state) => const NoTransitionPage(
        child: TrainerHomeScreen(),
      ),
    ),
    
    // Calendar Tab
    GoRoute(
      path: AppRoutes.trainerCalendar,
      name: 'trainer-calendar',
      pageBuilder: (context, state) => const NoTransitionPage(
        child: TrainerCalendarScreen(),
      ),
      routes: [
        GoRoute(
          path: 'add',
          name: 'trainer-calendar-add',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (context, state) => const AddScheduleScreen(),
        ),
      ],
    ),
    
    // Members Tab
    GoRoute(
      path: AppRoutes.trainerMembers,
      name: 'trainer-members',
      pageBuilder: (context, state) => const NoTransitionPage(
        child: MemberListScreen(),
      ),
      routes: [
        // 회원 추가
        GoRoute(
          path: 'add',
          name: 'trainer-member-add',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (context, state) => const AddMemberScreen(),
        ),
        // 회원 상세
        GoRoute(
          path: ':memberId',
          name: 'trainer-member-detail',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (context, state) {
            final memberId = state.pathParameters['memberId']!;
            return MemberDetailScreen(memberId: memberId);
          },
          routes: [
            // 커리큘럼
            GoRoute(
              path: 'curriculum',
              name: 'trainer-member-curriculum',
              builder: (context, state) {
                final memberId = state.pathParameters['memberId']!;
                return CurriculumScreen(memberId: memberId);
              },
              routes: [
                // 회차별 운동
                GoRoute(
                  path: ':sessionNumber',
                  name: 'trainer-member-session',
                  builder: (context, state) {
                    final memberId = state.pathParameters['memberId']!;
                    final sessionNumber = int.parse(state.pathParameters['sessionNumber']!);
                    return SessionPlanScreen(
                      memberId: memberId,
                      sessionNumber: sessionNumber,
                    );
                  },
                  routes: [
                    // 운동 추가
                    GoRoute(
                      path: 'add-exercise',
                      name: 'trainer-member-add-exercise',
                      builder: (context, state) {
                        final memberId = state.pathParameters['memberId']!;
                        final sessionNumber = int.parse(state.pathParameters['sessionNumber']!);
                        return AddExerciseScreen(
                          memberId: memberId,
                          sessionNumber: sessionNumber,
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
            // 관리 메모
            GoRoute(
              path: 'memo',
              name: 'trainer-member-memo',
              builder: (context, state) {
                final memberId = state.pathParameters['memberId']!;
                return MemberMemoScreen(memberId: memberId);
              },
            ),
            // 인증 피드
            GoRoute(
              path: 'verification',
              name: 'trainer-member-verification',
              builder: (context, state) {
                final memberId = state.pathParameters['memberId']!;
                return MemberVerificationFeedScreen(memberId: memberId);
              },
            ),
            // 인바디 기록
            GoRoute(
              path: 'body-records',
              name: 'trainer-member-body-records',
              builder: (context, state) {
                final memberId = state.pathParameters['memberId']!;
                return MemberBodyRecordsScreen(memberId: memberId);
              },
            ),
            // 수업 이력
            GoRoute(
              path: 'history',
              name: 'trainer-member-history',
              builder: (context, state) {
                final memberId = state.pathParameters['memberId']!;
                return MemberHistoryScreen(memberId: memberId);
              },
            ),
            // 회원 초대
            GoRoute(
              path: 'invite',
              name: 'trainer-member-invite',
              builder: (context, state) {
                final memberId = state.pathParameters['memberId']!;
                return InviteMemberScreen(memberId: memberId);
              },
            ),
          ],
        ),
      ],
    ),
    
    // Chat Tab
    GoRoute(
      path: AppRoutes.trainerChat,
      name: 'trainer-chat',
      pageBuilder: (context, state) => const NoTransitionPage(
        child: ChatListScreen(),
      ),
      routes: [
        GoRoute(
          path: ':chatRoomId',
          name: 'trainer-chat-room',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (context, state) {
            final chatRoomId = state.pathParameters['chatRoomId']!;
            return ChatRoomScreen(chatRoomId: chatRoomId);
          },
        ),
      ],
    ),
  ],
);
```

### 2.4 회원 Shell Route

```dart
// Member Shell Route (Bottom Navigation 포함)
final _memberShellRoute = ShellRoute(
  navigatorKey: _memberShellNavigatorKey,
  builder: (context, state, child) => MemberShellScreen(child: child),
  routes: [
    // Home Tab
    GoRoute(
      path: AppRoutes.memberHome,
      name: 'member-home',
      pageBuilder: (context, state) => const NoTransitionPage(
        child: MemberHomeScreen(),
      ),
      routes: [
        GoRoute(
          path: 'today-session',
          name: 'member-today-session',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (context, state) => const MemberTodaySessionScreen(),
        ),
      ],
    ),
    
    // Schedule Tab
    GoRoute(
      path: AppRoutes.memberSchedule,
      name: 'member-schedule',
      pageBuilder: (context, state) => const NoTransitionPage(
        child: MemberScheduleScreen(),
      ),
      routes: [
        GoRoute(
          path: ':sessionNumber',
          name: 'member-session-detail',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (context, state) {
            final sessionNumber = int.parse(state.pathParameters['sessionNumber']!);
            return MemberSessionDetailScreen(sessionNumber: sessionNumber);
          },
        ),
      ],
    ),
    
    // Verification Tab (기록)
    GoRoute(
      path: AppRoutes.memberVerification,
      name: 'member-verification',
      pageBuilder: (context, state) => const NoTransitionPage(
        child: MemberVerificationScreen(),
      ),
      routes: [
        GoRoute(
          path: 'meal-camera',
          name: 'member-meal-camera',
          parentNavigatorKey: _rootNavigatorKey,
          pageBuilder: (context, state) => CustomTransitionPage(
            fullscreenDialog: true,
            child: const MealCameraScreen(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 1),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              );
            },
          ),
        ),
        GoRoute(
          path: 'exercise-camera',
          name: 'member-exercise-camera',
          parentNavigatorKey: _rootNavigatorKey,
          pageBuilder: (context, state) => CustomTransitionPage(
            fullscreenDialog: true,
            child: const ExerciseCameraScreen(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 1),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              );
            },
          ),
        ),
        GoRoute(
          path: 'history',
          name: 'member-verification-history',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (context, state) => const VerificationHistoryScreen(),
        ),
      ],
    ),
    
    // Chat Tab
    GoRoute(
      path: AppRoutes.memberChat,
      name: 'member-chat',
      pageBuilder: (context, state) => const NoTransitionPage(
        child: MemberChatScreen(),
      ),
    ),
  ],
);

// 추가 회원 라우트 (Shell 외부)
final _memberExtraRoutes = [
  GoRoute(
    path: AppRoutes.memberStatus,
    name: 'member-status',
    builder: (context, state) => const MyPTStatusScreen(),
  ),
  GoRoute(
    path: AppRoutes.memberBodyRecords,
    name: 'member-body-records',
    builder: (context, state) => const MemberBodyRecordScreen(),
    routes: [
      GoRoute(
        path: 'add',
        name: 'member-body-record-add',
        builder: (context, state) => const AddBodyRecordScreen(),
      ),
    ],
  ),
];
```

### 2.5 설정 라우트

```dart
// Settings Routes
final _settingsRoutes = [
  GoRoute(
    path: AppRoutes.settings,
    name: 'settings',
    builder: (context, state) => const SettingsScreen(),
    routes: [
      GoRoute(
        path: 'profile',
        name: 'settings-profile',
        builder: (context, state) => const ProfileEditScreen(),
      ),
      GoRoute(
        path: 'notifications',
        name: 'settings-notifications',
        builder: (context, state) => const NotificationSettingsScreen(),
      ),
    ],
  ),
];
```

### 2.6 Navigator Keys

```dart
// Navigator Keys
final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _trainerShellNavigatorKey = GlobalKey<NavigatorState>();
final _memberShellNavigatorKey = GlobalKey<NavigatorState>();
```

---

## 3. Shell Screens (Bottom Navigation)

### 3.1 PT쌤 Shell Screen

```dart
// lib/presentation/trainer/trainer_shell_screen.dart

class TrainerShellScreen extends ConsumerWidget {
  final Widget child;
  
  const TrainerShellScreen({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: child,
      bottomNavigationBar: TrainerBottomNavBar(
        currentIndex: _calculateSelectedIndex(context),
        onTap: (index) => _onItemTapped(index, context),
      ),
    );
  }

  int _calculateSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    if (location.startsWith('/trainer/home')) return 0;
    if (location.startsWith('/trainer/calendar')) return 1;
    if (location.startsWith('/trainer/members')) return 2;
    if (location.startsWith('/trainer/chat')) return 3;
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go(AppRoutes.trainerHome);
        break;
      case 1:
        context.go(AppRoutes.trainerCalendar);
        break;
      case 2:
        context.go(AppRoutes.trainerMembers);
        break;
      case 3:
        context.go(AppRoutes.trainerChat);
        break;
    }
  }
}

class TrainerBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const TrainerBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: Theme.of(context).primaryColor,
      unselectedItemColor: Colors.grey,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined),
          activeIcon: Icon(Icons.home),
          label: '홈',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.calendar_today_outlined),
          activeIcon: Icon(Icons.calendar_today),
          label: '캘린더',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.people_outline),
          activeIcon: Icon(Icons.people),
          label: '회원',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.chat_bubble_outline),
          activeIcon: Icon(Icons.chat_bubble),
          label: '채팅',
        ),
      ],
    );
  }
}
```

### 3.2 회원 Shell Screen

```dart
// lib/presentation/member/member_shell_screen.dart

class MemberShellScreen extends ConsumerWidget {
  final Widget child;
  
  const MemberShellScreen({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: child,
      bottomNavigationBar: MemberBottomNavBar(
        currentIndex: _calculateSelectedIndex(context),
        onTap: (index) => _onItemTapped(index, context),
      ),
    );
  }

  int _calculateSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    if (location.startsWith('/member/home')) return 0;
    if (location.startsWith('/member/schedule')) return 1;
    if (location.startsWith('/member/verification')) return 2;
    if (location.startsWith('/member/chat')) return 3;
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go(AppRoutes.memberHome);
        break;
      case 1:
        context.go(AppRoutes.memberSchedule);
        break;
      case 2:
        context.go(AppRoutes.memberVerification);
        break;
      case 3:
        context.go(AppRoutes.memberChat);
        break;
    }
  }
}

class MemberBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const MemberBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: Theme.of(context).primaryColor,
      unselectedItemColor: Colors.grey,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined),
          activeIcon: Icon(Icons.home),
          label: '홈',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.calendar_today_outlined),
          activeIcon: Icon(Icons.calendar_today),
          label: '일정',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.camera_alt_outlined),
          activeIcon: Icon(Icons.camera_alt),
          label: '기록',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.chat_bubble_outline),
          activeIcon: Icon(Icons.chat_bubble),
          label: '채팅',
        ),
      ],
    );
  }
}
```

---

## 4. 네비게이션 사용 예시

### 4.1 기본 네비게이션

```dart
// go: 새 위치로 이동 (스택 교체)
context.go(AppRoutes.trainerHome);

// push: 스택에 추가
context.push(AppRoutes.trainerMemberAdd);

// pop: 뒤로 가기
context.pop();

// goNamed: 이름으로 이동
context.goNamed('trainer-home');

// pushNamed: 이름으로 push
context.pushNamed('trainer-member-add');
```

### 4.2 파라미터 전달

```dart
// Path Parameters
context.go(AppRoutes.trainerMemberDetailPath('member123'));
// 결과: /trainer/members/member123

context.go(AppRoutes.trainerMemberSessionPath('member123', 3));
// 결과: /trainer/members/member123/curriculum/3

// Named with Parameters
context.goNamed(
  'trainer-member-detail',
  pathParameters: {'memberId': 'member123'},
);

// Query Parameters
context.go(
  Uri(
    path: AppRoutes.trainerCalendar,
    queryParameters: {'date': '2025-01-08'},
  ).toString(),
);
```

### 4.3 결과 반환받기

```dart
// 결과를 반환받는 push
final result = await context.push<Exercise?>(
  AppRoutes.trainerMemberAddExercisePath('member123', 3),
);

if (result != null) {
  // 선택된 운동 처리
}

// 결과 반환하며 pop
context.pop(selectedExercise);
```

### 4.4 화면별 네비게이션 예시

```dart
// PT쌤 홈 → 회원 상세
onTap: () => context.push(
  AppRoutes.trainerMemberDetailPath(member.id),
),

// 회원 상세 → 커리큘럼
onTap: () => context.push(
  AppRoutes.trainerMemberCurriculumPath(memberId),
),

// 커리큘럼 → 회차별 운동
onTap: () => context.push(
  AppRoutes.trainerMemberSessionPath(memberId, sessionNumber),
),

// 회원 홈 → 오늘 수업 상세
onTap: () => context.push(AppRoutes.memberTodaySession),

// 기록 탭 → 카메라 (모달 스타일)
onTap: () => context.push(AppRoutes.memberMealCamera),
```

---

## 5. Deep Link 설정

### 5.1 Android 설정

```xml
<!-- android/app/src/main/AndroidManifest.xml -->
<activity ...>
    <intent-filter android:autoVerify="true">
        <action android:name="android.intent.action.VIEW" />
        <category android:name="android.intent.category.DEFAULT" />
        <category android:name="android.intent.category.BROWSABLE" />
        <data android:scheme="https" android:host="ptmate.app" />
    </intent-filter>
    <intent-filter>
        <action android:name="android.intent.action.VIEW" />
        <category android:name="android.intent.category.DEFAULT" />
        <category android:name="android.intent.category.BROWSABLE" />
        <data android:scheme="ptmate" />
    </intent-filter>
</activity>
```

### 5.2 iOS 설정

```xml
<!-- ios/Runner/Info.plist -->
<key>CFBundleURLTypes</key>
<array>
    <dict>
        <key>CFBundleURLSchemes</key>
        <array>
            <string>ptmate</string>
        </array>
    </dict>
</array>
<key>FlutterDeepLinkingEnabled</key>
<true/>
```

### 5.3 Deep Link 예시

```
// 회원 초대 링크
https://ptmate.app/invite?code=A3B7K9
ptmate://invite?code=A3B7K9

// 특정 회원 상세 (PT쌤)
https://ptmate.app/trainer/members/member123
ptmate://trainer/members/member123

// 오늘 수업 (회원)
https://ptmate.app/member/home/today-session
ptmate://member/home/today-session
```

---

## 6. 네비게이션 흐름도

### 6.1 인증 플로우

```
┌──────────┐     ┌─────────┐     ┌──────────────┐
│  Splash  │────▶│  Login  │────▶│  Role Select │
└──────────┘     └─────────┘     └──────────────┘
                      │                  │
                      │           ┌──────┴──────┐
                      │           ▼             ▼
                      │    ┌──────────┐  ┌──────────┐
                      │    │ Trainer  │  │ Member   │
                      │    │Onboarding│  │Onboarding│
                      │    └────┬─────┘  └────┬─────┘
                      │         │             │
                      ▼         ▼             ▼
               ┌──────────┐  ┌───────────┐  ┌─────────────┐
               │  SignUp  │  │ Trainer   │  │   Member    │
               └──────────┘  │   Home    │  │    Home     │
                             └───────────┘  └─────────────┘
```

### 6.2 PT쌤 네비게이션 맵

```
                            ┌─────────────────┐
                            │   Trainer Home  │
                            │  (오늘 수업)     │
                            └────────┬────────┘
                                     │
         ┌───────────────────────────┼───────────────────────────┐
         │                           │                           │
         ▼                           ▼                           ▼
┌─────────────────┐       ┌─────────────────┐       ┌─────────────────┐
│    Calendar     │       │    Members      │       │      Chat       │
│   (캘린더)       │       │   (회원 목록)    │       │   (채팅 목록)    │
└────────┬────────┘       └────────┬────────┘       └────────┬────────┘
         │                         │                         │
         ▼                         ▼                         ▼
┌─────────────────┐       ┌─────────────────┐       ┌─────────────────┐
│   Add Schedule  │       │  Member Detail  │       │   Chat Room     │
│   (일정 추가)    │       │   (회원 상세)    │       │   (채팅방)       │
└─────────────────┘       └────────┬────────┘       └─────────────────┘
                                   │
                    ┌──────────────┼──────────────┐
                    │              │              │
                    ▼              ▼              ▼
           ┌──────────────┐ ┌────────────┐ ┌────────────┐
           │  Curriculum  │ │    Memo    │ │Verification│
           │ (커리큘럼)    │ │  (메모)     │ │  (인증)     │
           └──────┬───────┘ └────────────┘ └────────────┘
                  │
                  ▼
           ┌──────────────┐
           │ Session Plan │
           │ (회차 운동)   │
           └──────┬───────┘
                  │
                  ▼
           ┌──────────────┐
           │ Add Exercise │
           │ (운동 추가)   │
           └──────────────┘
```

### 6.3 회원 네비게이션 맵

```
                            ┌─────────────────┐
                            │   Member Home   │
                            │  (오늘 할 일)    │
                            └────────┬────────┘
                                     │
         ┌───────────────────────────┼───────────────────────────┐
         │                           │                           │
         ▼                           ▼                           ▼
┌─────────────────┐       ┌─────────────────┐       ┌─────────────────┐
│    Schedule     │       │  Verification   │       │      Chat       │
│     (일정)       │       │    (기록)       │       │     (채팅)       │
└────────┬────────┘       └────────┬────────┘       └─────────────────┘
         │                         │
         ▼                         ├─────────────────┐
┌─────────────────┐                │                 │
│ Session Detail  │                ▼                 ▼
│  (수업 상세)     │       ┌──────────────┐  ┌──────────────┐
└─────────────────┘       │ Meal Camera  │  │Exercise Cam  │
                          │ (식단 촬영)   │  │(운동 촬영)    │
                          └──────────────┘  └──────────────┘
```

---

## 7. 폴더 구조

```
lib/presentation/
├── router/
│   ├── app_router.dart           # 메인 라우터 설정
│   ├── app_routes.dart           # 라우트 상수
│   └── router_refresh_stream.dart # 인증 상태 감시
│
├── common/
│   ├── screens/
│   │   ├── splash_screen.dart
│   │   ├── error_screen.dart
│   │   └── settings_screen.dart
│   └── widgets/
│       └── ...
│
├── auth/
│   └── screens/
│       ├── login_screen.dart
│       ├── signup_screen.dart
│       ├── role_selection_screen.dart
│       ├── trainer_onboarding_screen.dart
│       └── member_onboarding_screen.dart
│
├── trainer/
│   ├── trainer_shell_screen.dart
│   ├── home/
│   │   └── trainer_home_screen.dart
│   ├── calendar/
│   │   ├── trainer_calendar_screen.dart
│   │   └── add_schedule_screen.dart
│   ├── members/
│   │   ├── member_list_screen.dart
│   │   ├── add_member_screen.dart
│   │   ├── member_detail_screen.dart
│   │   ├── member_memo_screen.dart
│   │   ├── invite_member_screen.dart
│   │   └── member_history_screen.dart
│   ├── curriculum/
│   │   ├── curriculum_screen.dart
│   │   ├── session_plan_screen.dart
│   │   └── add_exercise_screen.dart
│   ├── verification/
│   │   └── verification_feed_screen.dart
│   ├── body_records/
│   │   └── member_body_records_screen.dart
│   └── chat/
│       ├── chat_list_screen.dart
│       └── chat_room_screen.dart
│
└── member/
    ├── member_shell_screen.dart
    ├── home/
    │   ├── member_home_screen.dart
    │   └── member_today_session_screen.dart
    ├── schedule/
    │   ├── member_schedule_screen.dart
    │   └── member_session_detail_screen.dart
    ├── verification/
    │   ├── member_verification_screen.dart
    │   ├── meal_camera_screen.dart
    │   ├── exercise_camera_screen.dart
    │   └── verification_history_screen.dart
    ├── chat/
    │   └── member_chat_screen.dart
    ├── status/
    │   └── my_pt_status_screen.dart
    └── body_records/
        ├── member_body_record_screen.dart
        └── add_body_record_screen.dart
```

---

## 8. 의존성

```yaml
# pubspec.yaml
dependencies:
  go_router: ^14.0.0
```

---

## 변경 이력

| 버전 | 날짜 | 변경 내용 |
|------|------|----------|
| 1.0 | 2025-01-09 | 최초 작성 |
