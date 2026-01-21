# PTmate 상태관리 설계서

## 개요

- **Framework**: Flutter
- **State Management**: Riverpod 2.0 (flutter_riverpod, riverpod_annotation)
- **Code Generation**: freezed, json_serializable
- **Local Storage**: Hive (오프라인 캐싱)

---

## 1. 데이터 모델 (Entities)

### 1.1 사용자 관련

```dart
// 사용자 역할
enum UserRole { trainer, member }

// 회원 목적
enum MemberGoal { rehab, diet, bulk, posture, etc }

// 사용자 기본 정보
@freezed
class User with _$User {
  const factory User({
    required String id,
    required String email,
    required String name,
    required UserRole role,
    String? profileImageUrl,
    String? gymName,           // PT쌤: 소속 헬스장
    MemberGoal? goal,          // 회원: 목적
    String? trainerId,         // 회원: 담당 PT쌤 ID
    required DateTime createdAt,
  }) = _User;

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
}
```

### 1.2 회원 관리 (PT쌤 → 회원)

```dart
// PT쌤이 관리하는 회원 정보
@freezed
class ManagedMember with _$ManagedMember {
  const factory ManagedMember({
    required String id,
    required String oderId,
    required String oderId,
    required String oderId,
    required String userId,          // 연결된 회원 User ID (nullable: 미연결 상태)
    required String name,
    required MemberGoal goal,
    required int totalSessions,      // 총 PT 횟수
    required int currentSession,     // 현재 회차
    required DateTime startDate,
    String? gender,
    int? age,
    String? memo,                    // 관리 메모 (관절상태, 주의사항 등)
    String? inviteCode,              // 회원 초대 코드
    required DateTime createdAt,
    DateTime? lastSessionDate,       // 최근 수업일
  }) = _ManagedMember;

  factory ManagedMember.fromJson(Map<String, dynamic> json) => 
      _$ManagedMemberFromJson(json);
}
```

### 1.3 일정 관련

```dart
// 수업 일정
@freezed
class Schedule with _$Schedule {
  const factory Schedule({
    required String id visningar,
    required String oderId,         // PT쌤 ID
    required String memberId,        // ManagedMember ID
    required DateTime scheduledAt,   // 수업 예정 시간
    required int duration,           // 수업 시간 (분)
    ScheduleStatus? status,          // 예정/완료/취소/노쇼
    String? note,
    required DateTime createdAt,
  }) = _Schedule;

  factory Schedule.fromJson(Map<String, dynamic> json) => 
      _$ScheduleFromJson(json);
}

enum ScheduleStatus { scheduled, completed, cancelled, noShow }
```

### 1.4 출석 및 회차 기록

```dart
// 출석/수업 기록
@freezed
class SessionRecord with _$SessionRecord {
  const factory SessionRecord({
    required String id,
    required String oderId,
    required String memberId,
    required String scheduleId,
    required int sessionNumber,      // 회차 번호
    required DateTime sessionDate,
    required bool attended,          // 출석 여부
    String? note,
    required DateTime createdAt,
  }) = _SessionRecord;

  factory SessionRecord.fromJson(Map<String, dynamic> json) => 
      _$SessionRecordFromJson(json);
}
```

### 1.5 운동 커리큘럼

```dart
// 커리큘럼 구간
@freezed
class CurriculumPhase with _$CurriculumPhase {
  const factory CurriculumPhase({
    required String id,
    required String memberId,
    required String name,            // 구간명 (예: "자세 습득 단계")
    required int startSession,       // 시작 회차
    required int endSession,         // 종료 회차
    required String purpose,         // 목적
    String? focus,                   // 중점 사항
    required int orderIndex,         // 정렬 순서
  }) = _CurriculumPhase;

  factory CurriculumPhase.fromJson(Map<String, dynamic> json) => 
      _$CurriculumPhaseFromJson(json);
}

// 회차별 운동 계획
@freezed
class SessionPlan with _$SessionPlan {
  const factory SessionPlan({
    required String id,
    required String memberId,
    required int sessionNumber,      // 회차
    required String title,           // 수업 제목 (예: "등 운동")
    String? purpose,                 // 수업 목적
    required List<ExerciseItem> exercises,
    required DateTime createdAt,
    DateTime? updatedAt,
  }) = _SessionPlan;

  factory SessionPlan.fromJson(Map<String, dynamic> json) => 
      _$SessionPlanFromJson(json);
}

// 개별 운동 항목
@freezed
class ExerciseItem with _$ExerciseItem {
  const factory ExerciseItem({
    required String id,
    required String exerciseId,      // 운동 라이브러리 ID
    required String name,            // 운동명
    required double weight,          // 무게 (kg)
    required int reps,               // 반복 횟수
    required int sets,               // 세트 수
    String? memo,                    // 메모 (폼 주의사항 등)
    required int orderIndex,         // 정렬 순서
  }) = _ExerciseItem;

  factory ExerciseItem.fromJson(Map<String, dynamic> json) => 
      _$ExerciseItemFromJson(json);
}

// 운동 라이브러리 (마스터 데이터)
@freezed
class Exercise with _$Exercise {
  const factory Exercise({
    required String id,
    required String name,
    required String category,        // 등, 가슴, 하체 등
    String? description,
    String? imageUrl,
  }) = _Exercise;

  factory Exercise.fromJson(Map<String, dynamic> json) => 
      _$ExerciseFromJson(json);
}

// 실제 수행 기록
@freezed
class ExerciseLog with _$ExerciseLog {
  const factory ExerciseLog({
    required String id,
    required String sessionRecordId,
    required String exerciseItemId,
    required double actualWeight,    // 실제 수행 무게
    required int actualReps,         // 실제 반복
    required int actualSets,         // 실제 세트
    String? note,
    required DateTime loggedAt,
  }) = _ExerciseLog;

  factory ExerciseLog.fromJson(Map<String, dynamic> json) => 
      _$ExerciseLogFromJson(json);
}
```

### 1.6 식단/운동 인증

```dart
enum VerificationType { meal, exercise }
enum MealType { breakfast, lunch, dinner, snack }
enum ExerciseType { treadmill, weight, stretching, etc }

@freezed
class Verification with _$Verification {
  const factory Verification({
    required String id,
    required String oderId,        // 회원의 memberId
    required String oderId,           // PT쌤 ID
    required VerificationType type,
    required String imageUrl,
    required DateTime verifiedAt,
    MealType? mealType,              // 식단인 경우
    ExerciseType? exerciseType,      // 운동인 경우
    String? trainerComment,          // PT쌤 코멘트
    bool isChecked,                  // PT쌤 확인 여부
    required DateTime createdAt,
  }) = _Verification;

  factory Verification.fromJson(Map<String, dynamic> json) => 
      _$VerificationFromJson(json);
}
```

### 1.7 DM 메시지

```dart
@freezed
class ChatRoom with _$ChatRoom {
  const factory ChatRoom({
    required String id,
    required String oderId,
    required String oderId,
    Message? lastMessage,
    int unreadCount,
    required DateTime updatedAt,
  }) = _ChatRoom;

  factory ChatRoom.fromJson(Map<String, dynamic> json) => 
      _$ChatRoomFromJson(json);
}

@freezed
class Message with _$Message {
  const factory Message({
    required String id,
    required String chatRoomId,
    required String oderId,
    required String content,
    String? imageUrl,
    required bool isRead,
    required DateTime sentAt,
  }) = _Message;

  factory Message.fromJson(Map<String, dynamic> json) => 
      _$MessageFromJson(json);
}
```

### 1.8 인바디/신체 변화

```dart
@freezed
class BodyRecord with _$BodyRecord {
  const factory BodyRecord({
    required String id,
    required String memberId,
    required DateTime recordDate,
    String? inbodyImageUrl,          // 인바디 사진
    String? frontImageUrl,           // 정면 사진
    String? sideImageUrl,            // 측면 사진
    String? backImageUrl,            // 후면 사진
    double? weight,                  // 체중
    double? muscleMass,              // 골격근량
    double? bodyFatPercent,          // 체지방률
    String? note,
    required DateTime createdAt,
  }) = _BodyRecord;

  factory BodyRecord.fromJson(Map<String, dynamic> json) => 
      _$BodyRecordFromJson(json);
}
```

---

## 2. 상태 클래스 (States)

### 2.1 공통 AsyncState 패턴

```dart
// 비동기 상태를 위한 공통 패턴 (Riverpod AsyncValue 활용)
// AsyncValue<T> = AsyncLoading | AsyncData<T> | AsyncError
```

### 2.2 인증 상태

```dart
enum AuthStatus { initial, authenticated, unauthenticated }

@freezed
class AuthState with _$AuthState {
  const factory AuthState({
    @Default(AuthStatus.initial) AuthStatus status,
    User? user,
    String? errorMessage,
  }) = _AuthState;
}
```

### 2.3 회원 관리 상태 (PT쌤용)

```dart
@freezed
class MembersState with _$MembersState {
  const factory MembersState({
    @Default([]) List<ManagedMember> members,
    @Default(false) bool isLoading,
    String? errorMessage,
    String? selectedMemberId,
  }) = _MembersState;
}

@freezed
class MemberDetailState with _$MemberDetailState {
  const factory MemberDetailState({
    ManagedMember? member,
    @Default([]) List<SessionRecord> sessionHistory,
    @Default([]) List<CurriculumPhase> phases,
    @Default(false) bool isLoading,
    String? errorMessage,
  }) = _MemberDetailState;
}
```

### 2.4 일정 상태

```dart
@freezed
class ScheduleState with _$ScheduleState {
  const factory ScheduleState({
    @Default([]) List<Schedule> todaySchedules,
    @Default({}) Map<DateTime, List<Schedule>> monthlySchedules,
    @Default(false) bool isLoading,
    DateTime? selectedDate,
    String? errorMessage,
  }) = _ScheduleState;
}
```

### 2.5 커리큘럼 상태

```dart
@freezed
class CurriculumState with _$CurriculumState {
  const factory CurriculumState({
    @Default([]) List<CurriculumPhase> phases,
    @Default({}) Map<int, SessionPlan> sessionPlans,  // sessionNumber → plan
    SessionPlan? currentSessionPlan,
    @Default(false) bool isLoading,
    @Default(false) bool isEditing,
    String? errorMessage,
  }) = _CurriculumState;
}
```

### 2.6 인증(Verification) 상태

```dart
@freezed
class VerificationState with _$VerificationState {
  const factory VerificationState({
    @Default([]) List<Verification> todayVerifications,
    @Default({}) Map<DateTime, List<Verification>> history,
    @Default(false) bool isLoading,
    @Default(false) bool isUploading,
    String? errorMessage,
  }) = _VerificationState;
}
```

### 2.7 채팅 상태

```dart
@freezed
class ChatState with _$ChatState {
  const factory ChatState({
    @Default([]) List<ChatRoom> chatRooms,
    @Default([]) List<Message> currentMessages,
    String? currentChatRoomId,
    @Default(false) bool isLoading,
    @Default(false) bool isSending,
    String? errorMessage,
  }) = _ChatState;
}
```

---

## 3. Provider 구조

### 3.1 Provider 계층 구조

```
┌─────────────────────────────────────────────────────────────┐
│                    App Level Providers                       │
├─────────────────────────────────────────────────────────────┤
│  authProvider          │ 인증 상태 관리                      │
│  currentUserProvider   │ 현재 사용자 정보                    │
│  userRoleProvider      │ 사용자 역할 (trainer/member)        │
└─────────────────────────────────────────────────────────────┘
                              │
         ┌────────────────────┴────────────────────┐
         ▼                                         ▼
┌─────────────────────────┐          ┌─────────────────────────┐
│   Trainer Providers     │          │    Member Providers     │
├─────────────────────────┤          ├─────────────────────────┤
│ membersProvider         │          │ myTrainerProvider       │
│ memberDetailProvider    │          │ myScheduleProvider      │
│ todaySessionsProvider   │          │ myTodayTasksProvider    │
│ scheduleProvider        │          │ myCurriculumProvider    │
│ curriculumProvider      │          │ myVerificationProvider  │
│ verificationFeedProvider│          │ myBodyRecordsProvider   │
│ chatRoomsProvider       │          │ myChatProvider          │
└─────────────────────────┘          └─────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                   Shared Providers                           │
├─────────────────────────────────────────────────────────────┤
│  exerciseLibraryProvider  │ 운동 라이브러리 (마스터)         │
│  notificationProvider     │ 알림 관리                        │
│  connectivityProvider     │ 네트워크 상태                    │
└─────────────────────────────────────────────────────────────┘
```

### 3.2 인증 Provider

```dart
// 인증 상태 Notifier
@riverpod
class Auth extends _$Auth {
  @override
  AuthState build() => const AuthState();

  Future<void> signInWithEmail(String email, String password) async {
    state = state.copyWith(status: AuthStatus.initial);
    try {
      final user = await ref.read(authRepositoryProvider).signIn(email, password);
      state = AuthState(status: AuthStatus.authenticated, user: user);
    } catch (e) {
      state = AuthState(status: AuthStatus.unauthenticated, errorMessage: e.toString());
    }
  }

  Future<void> signOut() async {
    await ref.read(authRepositoryProvider).signOut();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  Future<void> selectRole(UserRole role) async {
    // 역할 선택 및 저장
  }
}

// 현재 사용자 (derived provider)
@riverpod
User? currentUser(CurrentUserRef ref) {
  return ref.watch(authProvider).user;
}

// 사용자 역할 (derived provider)
@riverpod
UserRole? userRole(UserRoleRef ref) {
  return ref.watch(currentUserProvider)?.role;
}

// 트레이너 여부
@riverpod
bool isTrainer(IsTrainerRef ref) {
  return ref.watch(userRoleProvider) == UserRole.trainer;
}
```

### 3.3 회원 관리 Provider (PT쌤용)

```dart
// 회원 목록
@riverpod
class Members extends _$Members {
  @override
  Future<List<ManagedMember>> build() async {
    final trainerId = ref.watch(currentUserProvider)?.id;
    if (trainerId == null) return [];
    return ref.read(memberRepositoryProvider).getMembers(trainerId);
  }

  Future<void> addMember(ManagedMember member) async {
    await ref.read(memberRepositoryProvider).addMember(member);
    ref.invalidateSelf();
  }

  Future<void> updateMember(ManagedMember member) async {
    await ref.read(memberRepositoryProvider).updateMember(member);
    ref.invalidateSelf();
  }

  Future<String> generateInviteCode(String memberId) async {
    return ref.read(memberRepositoryProvider).generateInviteCode(memberId);
  }
}

// 선택된 회원 ID
@riverpod
class SelectedMemberId extends _$SelectedMemberId {
  @override
  String? build() => null;

  void select(String? id) => state = id;
}

// 선택된 회원 상세 (derived)
@riverpod
Future<ManagedMember?> selectedMember(SelectedMemberRef ref) async {
  final memberId = ref.watch(selectedMemberIdProvider);
  if (memberId == null) return null;
  
  final members = await ref.watch(membersProvider.future);
  return members.firstWhereOrNull((m) => m.id == memberId);
}

// 회원 상세 정보 (세션 기록 포함)
@riverpod
Future<MemberDetailState> memberDetail(MemberDetailRef ref, String memberId) async {
  final member = await ref.read(memberRepositoryProvider).getMember(memberId);
  final sessions = await ref.read(sessionRepositoryProvider).getSessionHistory(memberId);
  final phases = await ref.read(curriculumRepositoryProvider).getPhases(memberId);
  
  return MemberDetailState(
    member: member,
    sessionHistory: sessions,
    phases: phases,
  );
}
```

### 3.4 일정 Provider

```dart
// 오늘 수업 (PT쌤용)
@riverpod
Future<List<Schedule>> todaySessions(TodaySessionsRef ref) async {
  final trainerId = ref.watch(currentUserProvider)?.id;
  if (trainerId == null) return [];
  
  final today = DateTime.now();
  return ref.read(scheduleRepositoryProvider).getSchedulesByDate(trainerId, today);
}

// 월별 일정
@riverpod
class MonthlySchedule extends _$MonthlySchedule {
  @override
  Future<Map<DateTime, List<Schedule>>> build(DateTime month) async {
    final trainerId = ref.watch(currentUserProvider)?.id;
    if (trainerId == null) return {};
    return ref.read(scheduleRepositoryProvider).getMonthlySchedules(trainerId, month);
  }
}

// 일정 관리
@riverpod
class ScheduleManager extends _$ScheduleManager {
  @override
  FutureOr<void> build() {}

  Future<void> createSchedule(Schedule schedule) async {
    await ref.read(scheduleRepositoryProvider).createSchedule(schedule);
    ref.invalidate(todaySessionsProvider);
    ref.invalidate(monthlyScheduleProvider);
  }

  Future<void> completeSession(String scheduleId) async {
    // 출석 체크 + 회차 증가
    await ref.read(scheduleRepositoryProvider).completeSession(scheduleId);
    ref.invalidate(todaySessionsProvider);
    ref.invalidate(membersProvider);
  }
}
```

### 3.5 커리큘럼 Provider

```dart
// 회원별 커리큘럼 구간
@riverpod
Future<List<CurriculumPhase>> curriculumPhases(
  CurriculumPhasesRef ref, 
  String memberId,
) async {
  return ref.read(curriculumRepositoryProvider).getPhases(memberId);
}

// 회차별 운동 계획
@riverpod
Future<SessionPlan?> sessionPlan(
  SessionPlanRef ref, 
  String memberId, 
  int sessionNumber,
) async {
  return ref.read(curriculumRepositoryProvider).getSessionPlan(memberId, sessionNumber);
}

// 커리큘럼 편집
@riverpod
class CurriculumEditor extends _$CurriculumEditor {
  @override
  CurriculumState build(String memberId) => const CurriculumState();

  Future<void> loadCurriculum() async {
    state = state.copyWith(isLoading: true);
    try {
      final phases = await ref.read(curriculumRepositoryProvider).getPhases(memberId);
      state = state.copyWith(phases: phases, isLoading: false);
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString(), isLoading: false);
    }
  }

  Future<void> updateExerciseItem(ExerciseItem item, {bool applyToFuture = true}) async {
    // 운동 항목 수정 (이후 회차 자동 반영 옵션)
    await ref.read(curriculumRepositoryProvider).updateExerciseItem(
      memberId, 
      item,
      applyToFuture: applyToFuture,
    );
    ref.invalidate(sessionPlanProvider);
  }

  Future<void> addPhase(CurriculumPhase phase) async {
    await ref.read(curriculumRepositoryProvider).addPhase(phase);
    await loadCurriculum();
  }
}
```

### 3.6 인증(Verification) Provider

```dart
// 회원의 오늘 인증 현황 (PT쌤용)
@riverpod
Future<List<Verification>> memberTodayVerifications(
  MemberTodayVerificationsRef ref,
  String memberId,
) async {
  final today = DateTime.now();
  return ref.read(verificationRepositoryProvider).getVerifications(memberId, today);
}

// 전체 회원 오늘 인증 피드 (PT쌤용)
@riverpod
Future<List<Verification>> todayVerificationFeed(TodayVerificationFeedRef ref) async {
  final trainerId = ref.watch(currentUserProvider)?.id;
  if (trainerId == null) return [];
  return ref.read(verificationRepositoryProvider).getTodayFeed(trainerId);
}

// 인증 업로드 (회원용)
@riverpod
class VerificationUploader extends _$VerificationUploader {
  @override
  FutureOr<void> build() {}

  Future<void> uploadMealPhoto(File image, MealType mealType) async {
    final memberId = ref.watch(currentUserProvider)?.id;
    if (memberId == null) return;
    
    await ref.read(verificationRepositoryProvider).uploadVerification(
      memberId: memberId,
      type: VerificationType.meal,
      image: image,
      mealType: mealType,
    );
    ref.invalidate(myTodayVerificationsProvider);
  }

  Future<void> uploadExercisePhoto(File image, ExerciseType exerciseType) async {
    // 운동 인증 업로드
  }
}

// 내 오늘 인증 (회원용)
@riverpod
Future<List<Verification>> myTodayVerifications(MyTodayVerificationsRef ref) async {
  final memberId = ref.watch(currentUserProvider)?.id;
  if (memberId == null) return [];
  final today = DateTime.now();
  return ref.read(verificationRepositoryProvider).getVerifications(memberId, today);
}
```

### 3.7 채팅 Provider

```dart
// 채팅방 목록
@riverpod
Stream<List<ChatRoom>> chatRooms(ChatRoomsRef ref) {
  final userId = ref.watch(currentUserProvider)?.id;
  if (userId == null) return Stream.value([]);
  return ref.read(chatRepositoryProvider).watchChatRooms(userId);
}

// 메시지 목록 (실시간)
@riverpod
Stream<List<Message>> messages(MessagesRef ref, String chatRoomId) {
  return ref.read(chatRepositoryProvider).watchMessages(chatRoomId);
}

// 메시지 전송
@riverpod
class MessageSender extends _$MessageSender {
  @override
  FutureOr<void> build() {}

  Future<void> sendMessage(String chatRoomId, String content, {File? image}) async {
    final senderId = ref.watch(currentUserProvider)?.id;
    if (senderId == null) return;
    
    await ref.read(chatRepositoryProvider).sendMessage(
      chatRoomId: chatRoomId,
      senderId: senderId,
      content: content,
      image: image,
    );
  }
}

// 읽지 않은 메시지 수
@riverpod
int unreadMessageCount(UnreadMessageCountRef ref) {
  final chatRooms = ref.watch(chatRoomsProvider).valueOrNull ?? [];
  return chatRooms.fold(0, (sum, room) => sum + room.unreadCount);
}
```

### 3.8 회원용 Provider

```dart
// 내 담당 PT쌤 정보
@riverpod
Future<User?> myTrainer(MyTrainerRef ref) async {
  final user = ref.watch(currentUserProvider);
  if (user?.trainerId == null) return null;
  return ref.read(userRepositoryProvider).getUser(user!.trainerId!);
}

// 내 PT 정보 (회원 입장)
@riverpod
Future<ManagedMember?> myPTInfo(MyPTInfoRef ref) async {
  final userId = ref.watch(currentUserProvider)?.id;
  if (userId == null) return null;
  return ref.read(memberRepositoryProvider).getMemberByUserId(userId);
}

// 오늘 할 일 (회원용)
@riverpod
Future<MemberTodayTasks> myTodayTasks(MyTodayTasksRef ref) async {
  final userId = ref.watch(currentUserProvider)?.id;
  if (userId == null) {
    return const MemberTodayTasks(hasSession: false, hasMealCheck: false, hasExercise: false);
  }
  
  final today = DateTime.now();
  final schedule = await ref.read(scheduleRepositoryProvider).getMemberSchedule(userId, today);
  final verifications = await ref.watch(myTodayVerificationsProvider.future);
  
  return MemberTodayTasks(
    hasSession: schedule != null,
    sessionTime: schedule?.scheduledAt,
    hasMealCheck: verifications.any((v) => v.type == VerificationType.meal),
    hasExercise: verifications.any((v) => v.type == VerificationType.exercise),
  );
}

@freezed
class MemberTodayTasks with _$MemberTodayTasks {
  const factory MemberTodayTasks({
    required bool hasSession,
    DateTime? sessionTime,
    required bool hasMealCheck,
    required bool hasExercise,
  }) = _MemberTodayTasks;
}
```

### 3.9 운동 라이브러리 Provider

```dart
// 운동 라이브러리 (캐싱)
@riverpod
Future<List<Exercise>> exerciseLibrary(ExerciseLibraryRef ref) async {
  return ref.read(exerciseRepositoryProvider).getAllExercises();
}

// 카테고리별 운동
@riverpod
Future<List<Exercise>> exercisesByCategory(
  ExercisesByCategoryRef ref,
  String category,
) async {
  final all = await ref.watch(exerciseLibraryProvider.future);
  return all.where((e) => e.category == category).toList();
}

// 운동 검색
@riverpod
List<Exercise> searchExercises(SearchExercisesRef ref, String query) {
  final all = ref.watch(exerciseLibraryProvider).valueOrNull ?? [];
  if (query.isEmpty) return all;
  return all.where((e) => e.name.contains(query)).toList();
}

// 최근 사용한 운동
@riverpod
Future<List<Exercise>> recentExercises(RecentExercisesRef ref) async {
  final trainerId = ref.watch(currentUserProvider)?.id;
  if (trainerId == null) return [];
  return ref.read(exerciseRepositoryProvider).getRecentlyUsed(trainerId);
}
```

---

## 4. Repository 계층

```dart
// Repository Provider 정의
@riverpod
AuthRepository authRepository(AuthRepositoryRef ref) {
  return AuthRepository(ref.read(firebaseAuthProvider));
}

@riverpod
MemberRepository memberRepository(MemberRepositoryRef ref) {
  return MemberRepository(
    firestore: ref.read(firestoreProvider),
    localStorage: ref.read(hiveBoxProvider),
  );
}

@riverpod
ScheduleRepository scheduleRepository(ScheduleRepositoryRef ref) {
  return ScheduleRepository(ref.read(firestoreProvider));
}

@riverpod
CurriculumRepository curriculumRepository(CurriculumRepositoryRef ref) {
  return CurriculumRepository(ref.read(firestoreProvider));
}

@riverpod
VerificationRepository verificationRepository(VerificationRepositoryRef ref) {
  return VerificationRepository(
    firestore: ref.read(firestoreProvider),
    storage: ref.read(firebaseStorageProvider),
  );
}

@riverpod
ChatRepository chatRepository(ChatRepositoryRef ref) {
  return ChatRepository(ref.read(firestoreProvider));
}

@riverpod
ExerciseRepository exerciseRepository(ExerciseRepositoryRef ref) {
  return ExerciseRepository(
    firestore: ref.read(firestoreProvider),
    localStorage: ref.read(hiveBoxProvider),
  );
}
```

---

## 5. 상태 흐름도

### 5.1 인증 플로우

```
┌─────────────┐     ┌──────────────┐     ┌─────────────────┐
│   초기 상태  │ ──▶ │  로그인 시도  │ ──▶ │  역할 선택      │
│  (initial)  │     │              │     │ (최초 가입시만)  │
└─────────────┘     └──────────────┘     └─────────────────┘
                            │                     │
                            ▼                     ▼
                    ┌──────────────┐     ┌─────────────────┐
                    │   인증 실패   │     │   인증 완료      │
                    │(unauthenticated)   │ (authenticated) │
                    └──────────────┘     └─────────────────┘
                                                  │
                         ┌────────────────────────┴────────────────────────┐
                         ▼                                                 ▼
                ┌─────────────────┐                              ┌─────────────────┐
                │  PT쌤 홈 화면    │                              │  회원 홈 화면    │
                │ (TrainerHome)   │                              │ (MemberHome)    │
                └─────────────────┘                              └─────────────────┘
```

### 5.2 출석 체크 플로우

```
┌─────────────────┐     ┌──────────────────┐     ┌─────────────────┐
│  오늘 수업 목록  │ ──▶ │  수업 카드 탭     │ ──▶ │  출석 체크 버튼  │
│                 │     │  (회원 상세 이동) │     │                 │
└─────────────────┘     └──────────────────┘     └─────────────────┘
                                                         │
                                                         ▼
┌─────────────────────────────────────────────────────────────────────┐
│                        출석 체크 처리                                │
├─────────────────────────────────────────────────────────────────────┤
│  1. scheduleRepository.completeSession(scheduleId)                  │
│  2. SessionRecord 생성 (회차 기록)                                   │
│  3. ManagedMember.currentSession +1                                 │
│  4. Provider invalidate (todaySessions, members, memberDetail)      │
└─────────────────────────────────────────────────────────────────────┘
                                                         │
                                                         ▼
                                              ┌─────────────────┐
                                              │  UI 자동 갱신    │
                                              │  (회차 표시 변경) │
                                              └─────────────────┘
```

### 5.3 커리큘럼 수정 플로우

```
┌─────────────────┐     ┌──────────────────┐     ┌─────────────────┐
│  회차별 운동     │ ──▶ │  운동 항목       │ ──▶ │  수정 팝업      │
│  계획 화면      │     │  롱프레스        │     │  (무게/반복/세트) │
└─────────────────┘     └──────────────────┘     └─────────────────┘
                                                         │
                                                         ▼
                                              ┌─────────────────────┐
                                              │  "다음 회차부터      │
                                              │   적용" 체크박스    │
                                              └─────────────────────┘
                                                         │
                              ┌───────────────────────────┴───────────────────────────┐
                              ▼                                                       ▼
                    ┌─────────────────┐                                    ┌─────────────────┐
                    │  현재 회차만     │                                    │  이후 회차 모두  │
                    │  수정           │                                    │  자동 반영       │
                    └─────────────────┘                                    └─────────────────┘
```

---

## 6. 로컬 캐싱 전략

### 6.1 Hive 박스 구조

```dart
// Hive 박스 정의
@riverpod
Box<dynamic> hiveBox(HiveBoxRef ref, String boxName) {
  return Hive.box(boxName);
}

// 박스 이름 상수
class HiveBoxes {
  static const String user = 'user_box';
  static const String members = 'members_box';
  static const String exercises = 'exercises_box';
  static const String schedules = 'schedules_cache';
  static const String settings = 'settings_box';
}
```

### 6.2 캐싱 정책

| 데이터 | 캐싱 전략 | TTL |
|--------|----------|-----|
| 사용자 정보 | 로그인 시 저장, 로그아웃 시 삭제 | - |
| 회원 목록 | Write-through | 1일 |
| 운동 라이브러리 | Cache-first | 7일 |
| 일정 (오늘) | 앱 시작 시 fetch | - |
| 인증 사진 | 로컬 저장 안함 (URL만) | - |

### 6.3 오프라인 지원

```dart
// 네트워크 상태 Provider
@riverpod
Stream<ConnectivityResult> connectivity(ConnectivityRef ref) {
  return Connectivity().onConnectivityChanged;
}

@riverpod
bool isOffline(IsOfflineRef ref) {
  final result = ref.watch(connectivityProvider).valueOrNull;
  return result == ConnectivityResult.none;
}

// 오프라인 시 캐시 데이터 사용
@riverpod
Future<List<ManagedMember>> membersWithCache(MembersWithCacheRef ref) async {
  final isOffline = ref.watch(isOfflineProvider);
  
  if (isOffline) {
    // 캐시에서 로드
    final box = ref.read(hiveBoxProvider(HiveBoxes.members));
    return box.values.map((e) => ManagedMember.fromJson(e)).toList();
  }
  
  // 온라인: 서버에서 fetch 후 캐시 업데이트
  final members = await ref.watch(membersProvider.future);
  final box = ref.read(hiveBoxProvider(HiveBoxes.members));
  await box.clear();
  for (final member in members) {
    await box.put(member.id, member.toJson());
  }
  return members;
}
```

---

## 7. 폴더 구조

```
lib/
├── main.dart
├── app.dart
│
├── core/
│   ├── constants/
│   │   ├── app_constants.dart
│   │   └── hive_boxes.dart
│   ├── exceptions/
│   │   └── app_exception.dart
│   ├── extensions/
│   │   └── date_extensions.dart
│   └── utils/
│       └── validators.dart
│
├── data/
│   ├── models/                    # Freezed 모델
│   │   ├── user.dart
│   │   ├── managed_member.dart
│   │   ├── schedule.dart
│   │   ├── session_record.dart
│   │   ├── curriculum_phase.dart
│   │   ├── session_plan.dart
│   │   ├── exercise.dart
│   │   ├── verification.dart
│   │   ├── chat_room.dart
│   │   ├── message.dart
│   │   └── body_record.dart
│   │
│   ├── repositories/              # Repository 구현
│   │   ├── auth_repository.dart
│   │   ├── member_repository.dart
│   │   ├── schedule_repository.dart
│   │   ├── curriculum_repository.dart
│   │   ├── verification_repository.dart
│   │   ├── chat_repository.dart
│   │   └── exercise_repository.dart
│   │
│   └── datasources/
│       ├── remote/
│       │   └── firebase_datasource.dart
│       └── local/
│           └── hive_datasource.dart
│
├── providers/                     # Riverpod Providers
│   ├── auth/
│   │   └── auth_provider.dart
│   ├── member/
│   │   └── member_provider.dart
│   ├── schedule/
│   │   └── schedule_provider.dart
│   ├── curriculum/
│   │   └── curriculum_provider.dart
│   ├── verification/
│   │   └── verification_provider.dart
│   ├── chat/
│   │   └── chat_provider.dart
│   └── common/
│       ├── connectivity_provider.dart
│       └── exercise_library_provider.dart
│
├── presentation/
│   ├── router/
│   │   └── app_router.dart
│   │
│   ├── common/
│   │   └── widgets/
│   │
│   ├── trainer/                   # PT쌤 화면
│   │   ├── home/
│   │   ├── members/
│   │   ├── schedule/
│   │   ├── curriculum/
│   │   ├── verification/
│   │   └── chat/
│   │
│   └── member/                    # 회원 화면
│       ├── home/
│       ├── schedule/
│       ├── curriculum/
│       ├── verification/
│       └── chat/
│
└── generated/                     # 코드 생성 파일
    └── ...
```

---

## 8. 의존성 패키지

```yaml
# pubspec.yaml
dependencies:
  flutter:
    sdk: flutter
  
  # State Management
  flutter_riverpod: ^2.4.9
  riverpod_annotation: ^2.3.3
  
  # Code Generation
  freezed_annotation: ^2.4.1
  json_annotation: ^4.8.1
  
  # Firebase
  firebase_core: ^2.24.2
  firebase_auth: ^4.16.0
  cloud_firestore: ^4.14.0
  firebase_storage: ^11.6.0
  firebase_messaging: ^14.7.10
  
  # Local Storage
  hive_flutter: ^1.1.0
  
  # Networking
  connectivity_plus: ^5.0.2
  
  # Utils
  intl: ^0.18.1
  uuid: ^4.3.3
  image_picker: ^1.0.7
  cached_network_image: ^3.3.1

dev_dependencies:
  flutter_test:
    sdk: flutter
  
  # Code Generation
  build_runner: ^2.4.8
  riverpod_generator: ^2.3.9
  freezed: ^2.4.6
  json_serializable: ^6.7.1
  
  # Linting
  flutter_lints: ^3.0.1
```

---

## 변경 이력

| 버전 | 날짜 | 변경 내용 |
|------|------|----------|
| 1.0 | 2025-01-09 | 최초 작성 |
