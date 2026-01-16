import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../router/app_routes.dart';

class MemberShellScreen extends StatelessWidget {
  final Widget child;

  const MemberShellScreen({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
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
    if (location.startsWith('/member/store')) return 3;
    if (location.startsWith('/member/chat')) return 4;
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
        context.go(AppRoutes.memberStore);
        break;
      case 4:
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
      selectedItemColor: AppColors.primary,
      unselectedItemColor: AppColors.textTertiary,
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
          label: '인증',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.shopping_bag_outlined),
          activeIcon: Icon(Icons.shopping_bag),
          label: '스토어',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.chat_bubble_outline),
          activeIcon: Icon(Icons.chat_bubble),
          label: 'DM',
        ),
      ],
    );
  }
}
