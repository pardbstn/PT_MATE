import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../providers/auth/auth_provider.dart';
import '../../providers/chat/chat_provider.dart';
import '../router/app_routes.dart';

class TrainerShellScreen extends ConsumerWidget {
  final Widget child;

  const TrainerShellScreen({super.key, required this.child});

  // Tab routes in order: Home -> Search -> Calendar -> Store -> DM
  static const List<String> _tabRoutes = [
    AppRoutes.trainerHome,
    AppRoutes.trainerSearch,
    AppRoutes.trainerCalendar,
    AppRoutes.trainerStore,
    AppRoutes.trainerChat,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final unreadCountAsync = user != null
        ? ref.watch(trainerUnreadCountProvider(user.id))
        : const AsyncValue<int>.data(0);

    final currentIndex = _calculateSelectedIndex(context);

    return Scaffold(
      body: GestureDetector(
        onHorizontalDragEnd: (details) {
          if (details.primaryVelocity == null) return;

          // Swipe left (next tab)
          if (details.primaryVelocity! < -300) {
            _goToNextTab(currentIndex, context);
          }
          // Swipe right (previous tab)
          else if (details.primaryVelocity! > 300) {
            _goToPreviousTab(currentIndex, context);
          }
        },
        child: child,
      ),
      bottomNavigationBar: TrainerBottomNavBar(
        currentIndex: currentIndex,
        onTap: (index) => _onItemTapped(index, context),
        unreadCount: unreadCountAsync.valueOrNull ?? 0,
      ),
    );
  }

  void _goToNextTab(int currentIndex, BuildContext context) {
    if (currentIndex < _tabRoutes.length - 1) {
      context.go(_tabRoutes[currentIndex + 1]);
    }
  }

  void _goToPreviousTab(int currentIndex, BuildContext context) {
    if (currentIndex > 0) {
      context.go(_tabRoutes[currentIndex - 1]);
    }
  }

  int _calculateSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    if (location.startsWith('/trainer/home')) return 0;
    if (location.startsWith('/trainer/search')) return 1;
    if (location.startsWith('/trainer/calendar')) return 2;
    if (location.startsWith('/trainer/store')) return 3;
    if (location.startsWith('/trainer/chat')) return 4;
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    // ShellRoute 외부 화면(예: 채팅방)에서 탭 클릭 시 스택 문제 해결
    final router = GoRouter.of(context);

    String targetRoute;
    switch (index) {
      case 0:
        targetRoute = AppRoutes.trainerHome;
        break;
      case 1:
        targetRoute = AppRoutes.trainerSearch;
        break;
      case 2:
        targetRoute = AppRoutes.trainerCalendar;
        break;
      case 3:
        targetRoute = AppRoutes.trainerStore;
        break;
      case 4:
        targetRoute = AppRoutes.trainerChat;
        break;
      default:
        targetRoute = AppRoutes.trainerHome;
    }

    // 현재 위치가 이미 타겟과 같으면 아무것도 하지 않음
    final currentLocation = GoRouterState.of(context).matchedLocation;
    if (currentLocation == targetRoute) return;

    // ShellRoute 외부 화면인지 확인 (예: /trainer/chat/:id 는 외부)
    // ShellRoute 내부 경로: /trainer/home, /trainer/search, /trainer/calendar, /trainer/store, /trainer/chat
    final isInsideShell = currentLocation == AppRoutes.trainerHome ||
        currentLocation == AppRoutes.trainerSearch ||
        currentLocation == AppRoutes.trainerCalendar ||
        currentLocation == AppRoutes.trainerStore ||
        currentLocation == AppRoutes.trainerChat;

    if (!isInsideShell) {
      // ShellRoute 외부 화면이면 스택을 모두 정리하고 새 위치로 이동
      while (router.canPop()) {
        router.pop();
      }
    }

    router.go(targetRoute);
  }
}

class TrainerBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;
  final int unreadCount;

  const TrainerBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.unreadCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: AppColors.textTertiary,
      selectedFontSize: 11,
      unselectedFontSize: 11,
      items: [
        const BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined),
          activeIcon: Icon(Icons.home),
          label: '홈',
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.search),
          activeIcon: Icon(Icons.search),
          label: '검색',
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.calendar_today_outlined),
          activeIcon: Icon(Icons.calendar_today),
          label: '캘린더',
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.shopping_bag_outlined),
          activeIcon: Icon(Icons.shopping_bag),
          label: '스토어',
        ),
        BottomNavigationBarItem(
          icon: _buildDMIcon(Icons.chat_bubble_outline),
          activeIcon: _buildDMIcon(Icons.chat_bubble),
          label: 'DM',
        ),
      ],
    );
  }

  Widget _buildDMIcon(IconData iconData) {
    if (unreadCount == 0) {
      return Icon(iconData);
    }

    final displayCount = unreadCount > 99 ? '99+' : unreadCount.toString();

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(iconData),
        Positioned(
          right: -8,
          top: -4,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
            constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
            decoration: BoxDecoration(
              color: Colors.red,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                displayCount,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
