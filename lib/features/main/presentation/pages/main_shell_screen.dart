import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';

class MainShellScreen extends StatelessWidget {
  final Widget child;

  const MainShellScreen({super.key, required this.child});

  int _calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.path;
    if (location.startsWith('/home')) return 0;
    if (location.startsWith('/date-now')) return 1;
    if (location.startsWith('/admirers')) return 2;
    if (location.startsWith('/messages')) return 3;
    if (location.startsWith('/events')) return 4;
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go('/home');
        break;
      case 1:
        context.go('/date-now');
        break;
      case 2:
        context.go('/admirers');
        break;
      case 3:
        context.go('/messages');
        break;
      case 4:
        context.go('/events');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedIndex = _calculateSelectedIndex(context);

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(
              color: Colors.grey.withValues(alpha: 0.15),
              width: 0.8,
            ),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(context, 0, Icons.home_outlined, Icons.home_rounded, selectedIndex),
                _buildNavItem(context, 1, Icons.play_circle_outline_rounded, Icons.play_circle_filled_rounded, selectedIndex),
                _buildNavItem(context, 2, Icons.favorite_border_rounded, Icons.favorite_rounded, selectedIndex),
                _buildNavItem(context, 3, Icons.chat_bubble_outline_rounded, Icons.chat_bubble_rounded, selectedIndex),
                _buildNavItem(context, 4, Icons.calendar_today_outlined, Icons.calendar_today_rounded, selectedIndex),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context,
    int index,
    IconData unselectedIcon,
    IconData selectedIcon,
    int selectedIndex,
  ) {
    final isSelected = index == selectedIndex;
    final color = isSelected ? AppColors.primary : const Color(0xFF8E8E93);

    String getLabel(int idx) {
      switch (idx) {
        case 0: return 'Home';
        case 1: return 'Date Now';
        case 2: return 'Admirers';
        case 3: return 'Chat';
        case 4: return 'Events';
        default: return '';
      }
    }

    return GestureDetector(
      onTap: () => _onItemTapped(index, context),
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isSelected ? selectedIcon : unselectedIcon,
            color: isSelected ? AppColors.primary : const Color(0xFF1C1C1E),
            size: 24,
          ),
          const SizedBox(height: 4),
          Text(
            getLabel(index),
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
