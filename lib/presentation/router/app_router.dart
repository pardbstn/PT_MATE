import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_routes.dart';

// Screens
import '../common/screens/splash_screen.dart';
import '../common/screens/error_screen.dart';
import '../auth/screens/login_screen.dart';
import '../auth/screens/signup_screen.dart';
import '../auth/screens/role_selection_screen.dart';
import '../auth/screens/trainer_onboarding_screen.dart';
import '../auth/screens/member_onboarding_screen.dart';
import '../trainer/trainer_shell_screen.dart';
import '../trainer/home/trainer_home_screen.dart';
import '../trainer/calendar/trainer_calendar_screen.dart';
import '../trainer/calendar/add_schedule_screen.dart';
import '../trainer/members/add_member_screen.dart';
import '../trainer/members/member_list_screen.dart';
import '../trainer/members/member_detail_screen.dart';
import '../trainer/members/member_memo_screen.dart';
import '../trainer/members/invite_member_screen.dart';
import '../trainer/members/member_history_screen.dart';
import '../trainer/curriculum/curriculum_screen.dart';
import '../trainer/curriculum/session_plan_screen.dart';
import '../trainer/curriculum/add_exercise_screen.dart';
import '../trainer/verification/verification_feed_screen.dart';
import '../trainer/body_records/member_body_records_screen.dart';
import '../trainer/chat/chat_list_screen.dart';
import '../trainer/chat/chat_room_screen.dart';
import '../trainer/search/trainer_search_screen.dart';
import '../trainer/memo/memo_list_screen.dart';
import '../trainer/store/store_screen.dart';
import '../member/member_shell_screen.dart';
import '../member/home/member_home_screen.dart';
import '../member/home/member_today_session_screen.dart';
import '../member/schedule/member_schedule_screen.dart';
import '../member/schedule/member_session_detail_screen.dart';
import '../member/verification/member_verification_screen.dart';
import '../member/verification/meal_camera_screen.dart';
import '../member/verification/exercise_camera_screen.dart';
import '../member/verification/feedback_request_screen.dart';
import '../member/verification/verification_history_screen.dart';
import '../member/feedback/feedback_history_screen.dart';
import '../member/chat/member_chat_screen.dart';
import '../member/store/member_store_screen.dart';
import '../member/status/my_pt_status_screen.dart';
import '../member/body_records/member_body_record_screen.dart';
import '../member/body_records/add_body_record_screen.dart';
import '../member/survey/reregistration_survey_screen.dart';
import '../member/my_info/member_my_info_screen.dart';
import '../member/curriculum/member_curriculum_screen.dart';
import '../common/screens/settings_screen.dart';
import '../common/notification/notification_list_screen.dart';
import '../trainer/invite/invite_code_screen.dart';
import '../member/invite/enter_invite_code_screen.dart';
import '../trainer/statistics/trainer_statistics_screen.dart';
import '../member/statistics/member_statistics_screen.dart';

// Navigator Keys
final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _trainerShellNavigatorKey = GlobalKey<NavigatorState>();
final _memberShellNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: true,
    routes: [
      // Splash
      GoRoute(
        path: AppRoutes.splash,
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),

      // Auth Routes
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

      // Trainer Shell Route
      ShellRoute(
        navigatorKey: _trainerShellNavigatorKey,
        builder: (context, state, child) => TrainerShellScreen(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.trainerHome,
            name: 'trainer-home',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: TrainerHomeScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.trainerSearch,
            name: 'trainer-search',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: TrainerSearchScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.trainerCalendar,
            name: 'trainer-calendar',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: TrainerCalendarScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.trainerStore,
            name: 'trainer-store',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: StoreScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.trainerChat,
            name: 'trainer-chat',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ChatListScreen(),
            ),
          ),
        ],
      ),

      // Trainer Detail Routes (outside shell for full-screen navigation)
      GoRoute(
        path: AppRoutes.trainerCalendarAdd,
        name: 'trainer-calendar-add',
        builder: (context, state) => const AddScheduleScreen(),
      ),
      GoRoute(
        path: AppRoutes.trainerMembers,
        name: 'trainer-members',
        builder: (context, state) => const MemberListScreen(),
      ),
      GoRoute(
        path: AppRoutes.trainerMemberAdd,
        name: 'trainer-member-add',
        builder: (context, state) => const AddMemberScreen(),
      ),
      GoRoute(
        path: AppRoutes.trainerMemberDetail,
        name: 'trainer-member-detail',
        builder: (context, state) {
          final memberId = state.pathParameters['memberId']!;
          return MemberDetailScreen(memberId: memberId);
        },
      ),
      GoRoute(
        path: AppRoutes.trainerMemberCurriculum,
        name: 'trainer-member-curriculum',
        builder: (context, state) {
          final memberId = state.pathParameters['memberId']!;
          return CurriculumScreen(memberId: memberId);
        },
      ),
      GoRoute(
        path: AppRoutes.trainerMemberSession,
        name: 'trainer-member-session',
        builder: (context, state) {
          final memberId = state.pathParameters['memberId']!;
          final sessionNumber = int.parse(state.pathParameters['sessionNumber']!);
          return SessionPlanScreen(memberId: memberId, sessionNumber: sessionNumber);
        },
      ),
      GoRoute(
        path: AppRoutes.trainerMemberAddExercise,
        name: 'trainer-member-add-exercise',
        builder: (context, state) {
          final memberId = state.pathParameters['memberId']!;
          final sessionNumber = int.parse(state.pathParameters['sessionNumber']!);
          return AddExerciseScreen(memberId: memberId, sessionNumber: sessionNumber);
        },
      ),
      GoRoute(
        path: AppRoutes.trainerMemberMemo,
        name: 'trainer-member-memo',
        builder: (context, state) {
          final memberId = state.pathParameters['memberId']!;
          return MemberMemoScreen(memberId: memberId);
        },
      ),
      GoRoute(
        path: AppRoutes.trainerMemberVerification,
        name: 'trainer-member-verification',
        builder: (context, state) {
          final memberId = state.pathParameters['memberId']!;
          return VerificationFeedScreen(memberId: memberId);
        },
      ),
      GoRoute(
        path: AppRoutes.trainerMemberBodyRecords,
        name: 'trainer-member-body-records',
        builder: (context, state) {
          final memberId = state.pathParameters['memberId']!;
          return MemberBodyRecordsScreen(memberId: memberId);
        },
      ),
      GoRoute(
        path: AppRoutes.trainerMemberHistory,
        name: 'trainer-member-history',
        builder: (context, state) {
          final memberId = state.pathParameters['memberId']!;
          return MemberHistoryScreen(memberId: memberId);
        },
      ),
      GoRoute(
        path: AppRoutes.trainerMemberInvite,
        name: 'trainer-member-invite',
        builder: (context, state) {
          final memberId = state.pathParameters['memberId']!;
          return InviteMemberScreen(memberId: memberId);
        },
      ),
      GoRoute(
        path: AppRoutes.trainerMemo,
        name: 'trainer-memo',
        builder: (context, state) {
          final memoId = state.uri.queryParameters['memoId'];
          return MemoListScreen(initialMemoId: memoId);
        },
      ),
      GoRoute(
        path: '${AppRoutes.trainerChat}/:chatRoomId',
        name: 'trainer-chat-room',
        builder: (context, state) {
          final chatRoomId = state.pathParameters['chatRoomId']!;
          return ChatRoomScreen(chatId: chatRoomId);
        },
      ),

      // Member Shell Route
      ShellRoute(
        navigatorKey: _memberShellNavigatorKey,
        builder: (context, state, child) => MemberShellScreen(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.memberHome,
            name: 'member-home',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: MemberHomeScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.memberSchedule,
            name: 'member-schedule',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: MemberScheduleScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.memberVerification,
            name: 'member-verification',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: MemberVerificationScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.memberStore,
            name: 'member-store',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: MemberStoreScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.memberChat,
            name: 'member-chat',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: MemberChatScreen(),
            ),
          ),
        ],
      ),

      // Member Detail Routes
      GoRoute(
        path: AppRoutes.memberTodaySession,
        name: 'member-today-session',
        builder: (context, state) => const MemberTodaySessionScreen(),
      ),
      GoRoute(
        path: AppRoutes.memberSessionDetail,
        name: 'member-session-detail',
        builder: (context, state) {
          final sessionNumber = int.parse(state.pathParameters['sessionNumber']!);
          return MemberSessionDetailScreen(sessionNumber: sessionNumber);
        },
      ),
      GoRoute(
        path: AppRoutes.memberMealCamera,
        name: 'member-meal-camera',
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
        path: AppRoutes.memberExerciseCamera,
        name: 'member-exercise-camera',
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
        path: AppRoutes.memberFeedbackRequest,
        name: 'member-feedback-request',
        pageBuilder: (context, state) => CustomTransitionPage(
          fullscreenDialog: true,
          child: const FeedbackRequestScreen(),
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
        path: AppRoutes.memberVerificationHistory,
        name: 'member-verification-history',
        builder: (context, state) => const VerificationHistoryScreen(),
      ),
      GoRoute(
        path: AppRoutes.memberFeedbackHistory,
        name: 'member-feedback-history',
        builder: (context, state) => const FeedbackHistoryScreen(),
      ),
      GoRoute(
        path: AppRoutes.memberStatus,
        name: 'member-status',
        builder: (context, state) => const MyPtStatusScreen(),
      ),
      GoRoute(
        path: AppRoutes.memberBodyRecords,
        name: 'member-body-records',
        builder: (context, state) => const MemberBodyRecordScreen(),
      ),
      GoRoute(
        path: AppRoutes.memberBodyRecordAdd,
        name: 'member-body-record-add',
        builder: (context, state) => const AddBodyRecordScreen(),
      ),
      GoRoute(
        path: AppRoutes.memberReregistrationSurvey,
        name: 'member-reregistration-survey',
        pageBuilder: (context, state) => CustomTransitionPage(
          fullscreenDialog: true,
          child: const ReregistrationSurveyScreen(),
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
        path: AppRoutes.memberMyInfo,
        name: 'member-my-info',
        builder: (context, state) => const MemberMyInfoScreen(),
      ),
      GoRoute(
        path: AppRoutes.memberCurriculum,
        name: 'member-curriculum',
        builder: (context, state) => const MemberCurriculumScreen(),
      ),

      // Settings Route (Common)
      GoRoute(
        path: AppRoutes.settings,
        name: 'settings',
        builder: (context, state) => const SettingsScreen(),
      ),

      // Notifications (Common)
      GoRoute(
        path: AppRoutes.notifications,
        name: 'notifications',
        builder: (context, state) => const NotificationListScreen(),
      ),

      // Invite Code Routes
      GoRoute(
        path: AppRoutes.trainerInviteCode,
        name: 'trainer-invite-code',
        builder: (context, state) => const InviteCodeScreen(),
      ),
      GoRoute(
        path: AppRoutes.memberEnterInviteCode,
        name: 'member-enter-invite-code',
        builder: (context, state) => const EnterInviteCodeScreen(),
      ),

      // Statistics Routes
      GoRoute(
        path: AppRoutes.trainerStatistics,
        name: 'trainer-statistics',
        builder: (context, state) => const TrainerStatisticsScreen(),
      ),
      GoRoute(
        path: AppRoutes.memberStatistics,
        name: 'member-statistics',
        builder: (context, state) => const MemberStatisticsScreen(),
      ),
    ],
    errorBuilder: (context, state) => ErrorScreen(error: state.error),
  );
});
