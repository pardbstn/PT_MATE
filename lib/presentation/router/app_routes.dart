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
  static const trainerSearch = '/trainer/search';
  static const trainerCalendar = '/trainer/calendar';
  static const trainerCalendarAdd = '/trainer/calendar/add';
  static const trainerStore = '/trainer/store';
  static const trainerMemo = '/trainer/memo';
  static const trainerMemoAdd = '/trainer/memo/add';
  static const trainerMemoDetail = '/trainer/memo/:memoId';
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
  static const memberFeedbackRequest = '/member/verification/feedback-request';
  static const memberVerificationHistory = '/member/verification/history';
  static const memberFeedbackHistory = '/member/feedback-history';
  static const memberStore = '/member/store';
  static const memberChat = '/member/chat';
  static const memberStatus = '/member/status';
  static const memberBodyRecords = '/member/body-records';
  static const memberBodyRecordAdd = '/member/body-records/add';
  static const memberReregistrationSurvey = '/member/reregistration-survey';
  static const memberMyInfo = '/member/my-info';
  static const memberCurriculum = '/member/curriculum';

  // Settings (Common)
  static const settings = '/settings';
  static const settingsProfile = '/settings/profile';
  static const settingsNotifications = '/settings/notifications';

  // Notification
  static const notifications = '/notifications';

  // Statistics
  static const trainerStatistics = '/trainer/statistics';
  static const memberStatistics = '/member/statistics';

  // Invite Code
  static const trainerInviteCode = '/trainer/invite-code';
  static const memberEnterInviteCode = '/member/enter-invite-code';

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

  static String trainerMemoDetailPath(String memoId) =>
      '/trainer/memo/$memoId';
}
