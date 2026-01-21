# PT 통합 회원관리 앱 PRD (Product Requirements Document)

---

## 1. 제품 개요

### 1.1 제품명
**PTmate** (가칭)

### 1.2 제품 정의
PT 트레이너의 회원 관리 업무를 자동화하고, 회원에게는 "관리받고 있다"는 체감을 극대화하는 PT 전용 통합 회원관리 앱

### 1.3 핵심 가치 제안

| 대상 | 핵심 가치 |
|------|----------|
| PT쌤 | 기억 부담 감소, 관리 퀄리티 상승, 재등록률 증가 |
| 회원 | 관리받는 체감 증가, 진행 상황 명확화, 동기부여 강화 |

### 1.4 제품 비전
> "PT쌤의 관리 능력을 시스템으로 확장해주는 PT 전용 통합 회원관리 앱"

---

## 2. 기술 스택

### 2.1 프론트엔드

```
Framework: Flutter 3.x
State Management: flutter_riverpod
Navigation: go_router
Local Storage: SharedPreferences (예정: Hive)
Image: cached_network_image, image_picker
Code Generation: freezed, json_serializable
```

### 2.2 프로젝트 구조

```
lib/
├── main.dart                    # 앱 엔트리포인트
├── app.dart                     # MaterialApp 설정
├── core/
│   ├── constants/
│   │   ├── app_colors.dart      # 앱 색상 정의
│   │   ├── app_constants.dart   # 상수값 정의
│   │   ├── app_text_styles.dart # 텍스트 스타일
│   │   └── app_theme.dart       # 테마 설정
│   ├── extensions/
│   │   └── date_extensions.dart # DateTime 확장
│   └── utils/
│       └── validators.dart      # 입력값 검증
├── data/
│   ├── models/                  # 데이터 모델
│   │   ├── enums.dart           # Enum 정의
│   │   ├── user.dart
│   │   ├── schedule.dart
│   │   ├── curriculum.dart
│   │   ├── verification.dart
│   │   ├── chat.dart
│   │   ├── body_record.dart
│   │   ├── managed_member.dart
│   │   └── session_record.dart
│   ├── repositories/            # 데이터 레포지토리
│   │   ├── auth_repository.dart
│   │   ├── member_repository.dart
│   │   ├── schedule_repository.dart
│   │   ├── curriculum_repository.dart
│   │   ├── verification_repository.dart
│   │   └── chat_repository.dart
│   └── services/                # 외부 서비스
│       ├── api_service.dart
│       ├── storage_service.dart
│       └── notification_service.dart
├── providers/                   # Riverpod Providers
│   ├── auth/
│   │   └── auth_provider.dart
│   ├── members/
│   │   └── members_provider.dart
│   ├── sessions/
│   │   └── sessions_provider.dart
│   ├── schedule/
│   │   └── schedule_provider.dart
│   ├── curriculum/
│   │   └── curriculum_provider.dart
│   ├── verification/
│   │   └── verification_provider.dart
│   ├── chat/
│   │   └── chat_provider.dart
│   ├── meal/
│   │   └── meal_share_provider.dart
│   └── feedback/
│       └── feedback_request_provider.dart
└── presentation/
    ├── router/
    │   ├── app_router.dart      # GoRouter 설정
    │   └── app_routes.dart      # 라우트 상수
    ├── common/                  # 공통 컴포넌트
    │   ├── screens/
    │   │   ├── splash_screen.dart
    │   │   ├── error_screen.dart
    │   │   └── settings_screen.dart
    │   └── widgets/
    │       ├── session_card.dart
    │       └── goal_badge.dart
    ├── auth/                    # 인증 화면
    │   └── screens/
    │       ├── login_screen.dart
    │       ├── signup_screen.dart
    │       ├── role_selection_screen.dart
    │       ├── trainer_onboarding_screen.dart
    │       └── member_onboarding_screen.dart
    ├── trainer/                 # PT쌤 화면
    │   ├── trainer_shell_screen.dart
    │   ├── home/
    │   ├── calendar/
    │   ├── members/
    │   ├── curriculum/
    │   ├── verification/
    │   ├── body_records/
    │   ├── chat/
    │   ├── search/
    │   ├── memo/
    │   └── store/
    └── member/                  # 회원 화면
        ├── member_shell_screen.dart
        ├── home/
        ├── schedule/
        ├── verification/
        ├── body_records/
        ├── chat/
        ├── status/
        ├── survey/
        └── store/
```

---

## 3. 데이터 모델

### 3.1 Enum 정의 (`enums.dart`)

```dart
/// 사용자 역할
enum UserRole {
  trainer('trainer', 'PT 트레이너'),
  member('member', '회원');
}

/// 회원 목적
enum MemberGoal {
  rehab('rehab', '재활'),
  diet('diet', '다이어트'),
  bulk('bulk', '벌크업'),
  posture('posture', '체형교정'),
  etc('etc', '기타');
}

/// 일정 상태
enum ScheduleStatus {
  scheduled('scheduled', '예정'),
  completed('completed', '완료'),
  cancelled('cancelled', '취소'),
  noShow('noShow', '노쇼');
}

/// 인증 유형
enum VerificationType {
  meal('meal', '식단'),
  exercise('exercise', '운동');
}

/// 식사 유형
enum MealType {
  breakfast('breakfast', '아침'),
  lunch('lunch', '점심'),
  dinner('dinner', '저녁'),
  snack('snack', '간식');
}

/// 운동 유형 (개인운동)
enum ExerciseType {
  treadmill('treadmill', '러닝머신'),
  weight('weight', '웨이트'),
  stretching('stretching', '스트레칭'),
  etc('etc', '기타');
}

/// 회원 상태 (회원권 기준)
enum MemberStatus {
  active('active', '이용중'),
  expiringSoon('expiringSoon', '만료예정'),
  expired('expired', '만료');
}
```

### 3.2 회원 모델 (`members_provider.dart`)

```dart
class Member {
  final String id;
  final String name;
  final String? phoneNumber;
  final String? membershipType;      // 예: 'PT 20회'
  final MemberGoal goal;
  final int currentSession;          // 현재 회차
  final int totalSessions;           // 총 회차
  final DateTime startDate;          // 시작일
  final DateTime? expirationDate;    // 만료일
  final String? gender;
  final int? age;
  final DateTime lastSessionDate;    // 마지막 수업일

  /// 남은 회차 (자동 계산)
  int get remainingSessions => totalSessions - currentSession;

  /// 회원 상태 자동 계산
  /// - 잔여 0회 이하 또는 만료일 지남 → expired
  /// - 잔여 5회 이하 또는 만료일 7일 이내 → expiringSoon
  /// - 그 외 → active
  MemberStatus get status { ... }
}
```

### 3.3 일정 모델 (`trainer_calendar_screen.dart`)

```dart
class ScheduleItem {
  final String id;
  final DateTime date;
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final String memberName;
  final String memberId;
  final MemberGoal goal;
  final bool isCompleted;
  final String? repeatGroupId;       // 반복 일정 그룹 ID
}
```

### 3.4 오늘 수업 모델 (`sessions_provider.dart`)

```dart
class TodaySession {
  final String id;
  final String time;                 // 'HH:mm' 형식
  final String memberName;
  final String memberId;
  final MemberGoal goal;
  final int currentSession;
  final int totalSessions;
  final bool isCompleted;
  final DateTime date;
}
```

### 3.5 인증 모델 (`sessions_provider.dart`)

```dart
class Verification {
  final String id;
  final String memberId;
  final String memberName;
  final String type;                 // '아침', '점심', '저녁', '간식', '러닝', '웨이트' 등
  final String time;                 // 'HH:mm' 형식
  final String? imageUrl;
  final String? content;             // 인증 메시지
  final DateTime date;
}
```

---

## 4. Provider 구조

### 4.1 회원 관리 Provider

```dart
// 전체 회원 목록
final membersProvider = StateNotifierProvider<MembersNotifier, List<Member>>();

// ID로 회원 조회
final memberByIdProvider = Provider.family<Member?, String>();

// 잔여 횟수 5회 이하 회원
final lowSessionMembersProvider = Provider<List<Member>>();

// 만료예정 회원 (status가 expiringSoon)
final expiringMembersProvider = Provider<List<Member>>();
```

### 4.2 일정 관리 Provider

```dart
// 전체 일정 목록
final scheduleProvider = StateNotifierProvider<ScheduleNotifier, List<ScheduleItem>>();

// 선택된 날짜
final selectedDateProvider = StateProvider<DateTime>();

// 월간/주간 뷰 모드
final calendarViewModeProvider = StateProvider<CalendarViewMode>();

// 선택된 날짜의 일정
final selectedDaySchedulesProvider = Provider<List<ScheduleItem>>();
```

### 4.3 세션 Provider (캘린더 연동)

```dart
// 캘린더 일정 기반 오늘 수업 생성
final todaySessionsFromScheduleProvider = Provider<List<TodaySession>>((ref) {
  final schedules = ref.watch(scheduleProvider);
  final members = ref.watch(membersProvider);
  final today = DateTime.now();

  // 오늘 일정 필터링 및 회원 데이터 연동
  final todaySchedules = schedules.where((s) =>
    s.date.year == today.year &&
    s.date.month == today.month &&
    s.date.day == today.day
  ).toList();

  // 시간순 정렬 후 TodaySession으로 변환
  // 회원 이름으로 회원 정보 조회하여 currentSession, totalSessions 연동
  return todaySchedules.map((schedule) {
    final member = members.where((m) => m.name == schedule.memberName).firstOrNull;
    return TodaySession(
      ...
      currentSession: member?.currentSession ?? 0,
      totalSessions: member?.totalSessions ?? 0,
    );
  }).toList();
});

// 식단 인증만 필터링
final mealVerificationsProvider = Provider<List<Verification>>();

// 운동 인증만 필터링
final exerciseVerificationsProvider = Provider<List<Verification>>();
```

---

## 5. 화면별 기능 명세

### 5.1 인증 및 온보딩

| 화면 | 파일 | 기능 |
|------|------|------|
| 스플래시 | `splash_screen.dart` | 앱 로딩, 자동 로그인 체크 |
| 로그인 | `login_screen.dart` | 이메일/비밀번호 로그인 |
| 회원가입 | `signup_screen.dart` | 이메일/비밀번호 회원가입 |
| 역할 선택 | `role_selection_screen.dart` | PT쌤/회원 역할 선택 |
| PT쌤 온보딩 | `trainer_onboarding_screen.dart` | PT쌤 프로필 설정 |
| 회원 온보딩 | `member_onboarding_screen.dart` | 회원 프로필 설정 |

### 5.2 PT쌤 화면

#### 5.2.1 메인 탭 (ShellRoute)

| 탭 | 화면 | 라우트 | 기능 |
|----|------|--------|------|
| 홈 | `trainer_home_screen.dart` | `/trainer/home` | 오늘 수업, 인증 피드, 만료예정 회원 |
| 검색 | `trainer_search_screen.dart` | `/trainer/search` | 회원 검색 |
| 캘린더 | `trainer_calendar_screen.dart` | `/trainer/calendar` | 월간/주간 캘린더, 일정 관리 |
| 스토어 | `store_screen.dart` | `/trainer/store` | 상품 목록 |
| 채팅 | `chat_list_screen.dart` | `/trainer/chat` | 회원별 채팅 목록 |

#### 5.2.2 홈 화면 상세 (`trainer_home_screen.dart`)

**섹션 구성:**
1. **오늘의 수업** - 시간순 수업 카드 목록 (캘린더 일정 연동)
2. **최근 인증** - 식단/운동 인증 탭 (탭으로 전환)
3. **알림 섹션** - 만료예정 회원, 잔여 5회 이하 회원

**수업 카드 표시 정보:**
- 시간 (HH:mm)
- 회원명, 목적 뱃지 (색상 구분)
- 현재회차/총회차 (예: 3/20회)
- 완료 토글 버튼

**목적별 뱃지 색상:**
```dart
MemberGoal.rehab → Blue (재활)
MemberGoal.diet → Green (다이어트)
MemberGoal.bulk → Orange (벌크업)
MemberGoal.posture → Purple (체형교정)
MemberGoal.etc → Gray (기타)
```

#### 5.2.3 캘린더 화면 상세 (`trainer_calendar_screen.dart`)

**뷰 모드:**
- 월간 뷰: 달력 그리드 + 해당 날짜 일정 목록
- 주간 뷰: 7일 타임라인 + 시간별 일정 블록

**일정 추가 다이얼로그:**
- 회원 선택: 텍스트 입력 + 자동완성 (기존 회원 목록)
- 날짜/시간 선택: showDatePicker, showTimePicker
- 목적 선택: MemberGoal enum 라디오 버튼
- 반복 설정: 없음, 4주, 8주, 12주 (주간 반복 생성)

**일정 상세/수정 다이얼로그:**
- 완료 토글
- 수정 (회원명, 시간, 목적 변경)
- 삭제 (단일 삭제 / 반복 일정 전체 삭제)

**주간 반복 일정:**
```dart
// repeatWeeks = 4, 8, 12
// baseTimestamp로 repeatGroupId 생성
// 선택된 날짜 기준 매주 같은 요일에 일정 생성
for (int week = 0; week < repeatWeeks; week++) {
  final repeatDate = selectedDate.add(Duration(days: week * 7));
  // 일정 생성
}
```

**다이얼로그 설정 (네비게이션 이슈 해결):**
```dart
showModalBottomSheet(
  context: context,
  isScrollControlled: true,
  isDismissible: true,
  enableDrag: true,
  useRootNavigator: true,  // BottomNavigationBar 위에서 동작
  shape: RoundedRectangleBorder(...),
  builder: (dialogContext) => StatefulBuilder(
    builder: (builderContext, setDialogState) => ...
  ),
);
```

#### 5.2.4 회원 관리 화면

| 화면 | 라우트 | 기능 |
|------|--------|------|
| 회원 추가 | `/trainer/member/add` | 새 회원 등록 |
| 회원 상세 | `/trainer/member/:memberId` | 회원 정보, 퀵 액션 |
| 회원 메모 | `/trainer/member/:memberId/memo` | 수업 메모, 주의사항 |
| 회원 초대 | `/trainer/member/:memberId/invite` | 초대 코드/링크 |
| 수업 이력 | `/trainer/member/:memberId/history` | 수업 이력 목록 |
| 커리큘럼 | `/trainer/member/:memberId/curriculum` | 회차별 운동 계획 |
| 회차 계획 | `/trainer/member/:memberId/session/:sessionNumber` | 개별 회차 운동 |
| 운동 추가 | `/trainer/member/:memberId/session/:sessionNumber/add-exercise` | 운동 종목 추가 |
| 인증 피드 | `/trainer/member/:memberId/verification` | 식단/운동 인증 피드 |
| 신체 기록 | `/trainer/member/:memberId/body-records` | 인바디/전신 사진 |

#### 5.2.5 기타 PT쌤 화면

| 화면 | 라우트 | 기능 |
|------|--------|------|
| 채팅방 | `/trainer/chat/:chatRoomId` | 회원과 1:1 채팅 |
| 메모 목록 | `/trainer/memo` | 전체 메모 관리 |

### 5.3 회원 화면

#### 5.3.1 메인 탭 (ShellRoute)

| 탭 | 화면 | 라우트 | 기능 |
|----|------|--------|------|
| 홈 | `member_home_screen.dart` | `/member/home` | 오늘 수업, 인증 현황 |
| 일정 | `member_schedule_screen.dart` | `/member/schedule` | 수업 일정 캘린더 |
| 인증 | `member_verification_screen.dart` | `/member/verification` | 식단/운동 인증 |
| 스토어 | `member_store_screen.dart` | `/member/store` | 상품 목록 |
| 채팅 | `member_chat_screen.dart` | `/member/chat` | PT쌤과 채팅 |

#### 5.3.2 상세 화면

| 화면 | 라우트 | 기능 |
|------|--------|------|
| 오늘 수업 | `/member/today-session` | 오늘 수업 상세 |
| 회차 상세 | `/member/session/:sessionNumber` | 회차별 운동 상세 |
| 식단 인증 | `/member/meal-camera` | 식단 사진 촬영 |
| 운동 인증 | `/member/exercise-camera` | 운동 인증 촬영 |
| 피드백 요청 | `/member/feedback-request` | PT쌤에게 피드백 요청 |
| 인증 이력 | `/member/verification-history` | 인증 히스토리 |
| PT 현황 | `/member/status` | 회차 진행 현황 |
| 신체 기록 | `/member/body-records` | 내 신체 기록 |
| 신체 기록 추가 | `/member/body-record/add` | 인바디/전신 사진 추가 |
| 재등록 설문 | `/member/reregistration-survey` | 재등록 의향 설문 |

---

## 6. 인증 이미지 리소스

### 6.1 식단 이미지 (assets/images/meal/)

```
meal1.jpg ~ meal6.jpg
```

### 6.2 운동 이미지 (assets/images/exercise/)

```
exercise1.jpg ~ exercise5.jpg
```

### 6.3 랜덤 이미지 선택

```dart
const _mealImagePaths = [
  'assets/images/meal/meal1.jpg',
  'assets/images/meal/meal2.jpg',
  // ...
];

String _getRandomMealImage() {
  final random = Random();
  return _mealImagePaths[random.nextInt(_mealImagePaths.length)];
}
```

---

## 7. 라우팅 구조

### 7.1 라우트 상수 (`app_routes.dart`)

```dart
class AppRoutes {
  // Auth
  static const splash = '/';
  static const login = '/login';
  static const signup = '/signup';
  static const roleSelection = '/role-selection';
  static const trainerOnboarding = '/trainer-onboarding';
  static const memberOnboarding = '/member-onboarding';

  // Trainer Shell
  static const trainerHome = '/trainer/home';
  static const trainerSearch = '/trainer/search';
  static const trainerCalendar = '/trainer/calendar';
  static const trainerStore = '/trainer/store';
  static const trainerChat = '/trainer/chat';

  // Trainer Detail
  static const trainerCalendarAdd = '/trainer/calendar/add';
  static const trainerMemberAdd = '/trainer/member/add';
  static const trainerMemberDetail = '/trainer/member/:memberId';
  static const trainerMemberCurriculum = '/trainer/member/:memberId/curriculum';
  static const trainerMemberSession = '/trainer/member/:memberId/session/:sessionNumber';
  static const trainerMemberAddExercise = '/trainer/member/:memberId/session/:sessionNumber/add-exercise';
  static const trainerMemberMemo = '/trainer/member/:memberId/memo';
  static const trainerMemberVerification = '/trainer/member/:memberId/verification';
  static const trainerMemberBodyRecords = '/trainer/member/:memberId/body-records';
  static const trainerMemberHistory = '/trainer/member/:memberId/history';
  static const trainerMemberInvite = '/trainer/member/:memberId/invite';
  static const trainerChatRoom = '/trainer/chat/:chatRoomId';
  static const trainerMemo = '/trainer/memo';

  // Member Shell
  static const memberHome = '/member/home';
  static const memberSchedule = '/member/schedule';
  static const memberVerification = '/member/verification';
  static const memberStore = '/member/store';
  static const memberChat = '/member/chat';

  // Member Detail
  static const memberTodaySession = '/member/today-session';
  static const memberSessionDetail = '/member/session/:sessionNumber';
  static const memberMealCamera = '/member/meal-camera';
  static const memberExerciseCamera = '/member/exercise-camera';
  static const memberFeedbackRequest = '/member/feedback-request';
  static const memberVerificationHistory = '/member/verification-history';
  static const memberStatus = '/member/status';
  static const memberBodyRecords = '/member/body-records';
  static const memberBodyRecordAdd = '/member/body-record/add';
  static const memberReregistrationSurvey = '/member/reregistration-survey';

  // Common
  static const settings = '/settings';
}
```

### 7.2 네비게이션 구조

```
GoRouter
├── Splash (/)
├── Auth Routes
│   ├── Login (/login)
│   ├── Signup (/signup)
│   ├── Role Selection (/role-selection)
│   ├── Trainer Onboarding (/trainer-onboarding)
│   └── Member Onboarding (/member-onboarding)
│
├── ShellRoute (Trainer)
│   ├── Home (/trainer/home)
│   ├── Search (/trainer/search)
│   ├── Calendar (/trainer/calendar)
│   ├── Store (/trainer/store)
│   └── Chat (/trainer/chat)
│
├── Trainer Detail Routes (outside shell)
│   ├── Calendar Add (/trainer/calendar/add)
│   ├── Member Add (/trainer/member/add)
│   ├── Member Detail (/trainer/member/:memberId)
│   └── ...
│
├── ShellRoute (Member)
│   ├── Home (/member/home)
│   ├── Schedule (/member/schedule)
│   ├── Verification (/member/verification)
│   ├── Store (/member/store)
│   └── Chat (/member/chat)
│
├── Member Detail Routes (outside shell)
│   ├── Today Session (/member/today-session)
│   ├── Meal Camera (/member/meal-camera)
│   └── ...
│
└── Common Routes
    └── Settings (/settings)
```

---

## 8. UI 컴포넌트

### 8.1 공통 위젯

| 위젯 | 파일 | 용도 |
|------|------|------|
| SessionCard | `session_card.dart` | 수업 카드 표시 |
| GoalBadge | `goal_badge.dart` | 목적 뱃지 (색상 구분) |

### 8.2 색상 테마 (`app_colors.dart`)

```dart
class AppColors {
  static const primary = Color(...);
  static const background = Color(...);
  static const surface = Color(...);
  static const border = Color(...);
  static const textPrimary = Color(...);
  static const textSecondary = Color(...);
  static const textTertiary = Color(...);

  // Goal Colors
  static const rehab = Colors.blue;
  static const diet = Colors.green;
  static const bulk = Colors.orange;
  static const posture = Colors.purple;
}
```

### 8.3 텍스트 스타일 (`app_text_styles.dart`)

```dart
class AppTextStyles {
  static const heading1 = TextStyle(...);
  static const heading2 = TextStyle(...);
  static const body1 = TextStyle(...);
  static const body2 = TextStyle(...);
  static const caption = TextStyle(...);
}
```

---

## 9. 핵심 기능 구현 상세

### 9.1 캘린더-회원 데이터 연동

**목적:** 캘린더에 등록된 일정이 회원 데이터와 연동되어 오늘 수업에 정확한 회차 정보 표시

**구현:**
1. 일정 등록 시 회원 이름으로 회원 데이터 조회
2. 회원이 존재하면 실제 회원 ID와 목적 사용
3. 오늘 수업 목록은 `todaySessionsFromScheduleProvider`에서 캘린더 일정 기반 생성
4. 수업 완료 시 `scheduleProvider.toggleComplete()`로 일정 상태 변경

```dart
// 회원 이름으로 회원 찾기
Member? getMemberByName(String name) {
  try {
    return state.firstWhere((m) => m.name == name);
  } catch (e) {
    return null;
  }
}

// 일정 등록 시
final member = ref.read(membersProvider.notifier).getMemberByName(memberName);
final memberId = member?.id ?? 'custom_$timestamp';
final goal = selectedGoal ?? member?.goal ?? MemberGoal.etc;
```

### 9.2 주간 반복 일정

**목적:** 동일한 시간대에 4주/8주/12주 반복 일정 일괄 생성

**구현:**
```dart
final repeatWeeks = [0, 4, 8, 12]; // 없음, 4주, 8주, 12주

if (selectedRepeatWeeks > 0) {
  final baseTimestamp = DateTime.now().millisecondsSinceEpoch.toString();
  final repeatGroupId = 'repeat_$baseTimestamp';

  for (int week = 0; week < selectedRepeatWeeks; week++) {
    final repeatDate = selectedDate.add(Duration(days: week * 7));
    ref.read(scheduleProvider.notifier).addSchedule(
      date: repeatDate,
      startTime: startTime,
      endTime: endTime,
      memberName: memberName,
      memberId: memberId,
      goal: goal,
      repeatGroupId: repeatGroupId,
    );
  }
}
```

### 9.3 인증 피드 시스템

**목적:** 회원의 식단/운동 인증을 PT쌤이 확인하고 피드백 제공

**구현:**
- `VerificationFeedScreen`: 식단/운동 탭으로 구분
- `_MealCard`, `_ExerciseCard`: 인증 카드 UI
- 피드백 작성 다이얼로그 제공

```dart
// 인증 타입 구분
final mealTypes = ['아침', '점심', '저녁', '간식'];
final isMeal = mealTypes.contains(verification.type);
```

---

## 10. 비기능 요구사항

### 10.1 성능

| 항목 | 요구사항 |
|------|----------|
| 앱 실행 시간 | Cold Start 3초 이내 |
| 화면 전환 | 300ms 이내 |
| 이미지 업로드 | 5초 이내 (5MB 기준) |
| 오프라인 지원 | 기본 조회 기능 오프라인 가능 |

### 10.2 보안

| 항목 | 요구사항 |
|------|----------|
| 인증 | JWT 기반 토큰 인증 |
| 데이터 전송 | HTTPS 필수 |
| 개인정보 | 암호화 저장 (AES-256) |
| 접근 권한 | 역할 기반 접근 제어 (RBAC) |

---

## 11. 부록

### 11.1 용어 정의

| 용어 | 정의 |
|------|------|
| PT쌤 | Personal Trainer, 서비스의 주 사용자 |
| 회원 | PT쌤에게 관리받는 고객 |
| 회차 | PT 수업 진행 횟수 (예: 3/20회차) |
| 구간 | 커리큘럼 내 목적별 회차 그룹 |
| 인증 | 식단/운동 사진을 통한 확인 |

### 11.2 변경 이력

| 버전 | 날짜 | 변경 내용 | 작성자 |
|------|------|----------|--------|
| 1.0 | 2025-01-09 | 최초 작성 | - |
| 2.0 | 2025-01-13 | 구현 내용 반영 (캘린더-회원 연동, 주간 반복 일정, 다이얼로그 수정, 전체 화면 목록) | - |
