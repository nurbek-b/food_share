import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/notifications/notifications_cubit.dart';
import '../../l10n/l10n.dart';
import 'glass.dart';
import '../../shared/theme/app_colors.dart';
import '../../shared/theme/theme_context.dart';

/// Bottom-nav shell: Feed / Subscriptions / (+ for sellers) / Chats / Profile.
/// Each tab keeps its own Navigator + scroll position alive
/// (StatefulShellRoute.indexedStack). Branch order: 0 feed, 1 subscriptions,
/// 2 chats, 3 profile. The map is not a tab: it opens from the feed.
///
/// The bar is a floating liquid-glass capsule: pages scroll underneath it
/// (`extendBody`) and are blurred through it.
class MainShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const MainShell({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isSeller = context.select<AuthBloc, bool>(
      (b) => b.state.user?.isSellerMode ?? false,
    );
    final unreadChats = context.select<NotificationsCubit, int>(
      (c) => c.state.where((n) => !n.read && n.type == 'chat_message').length,
    );
    // (branch index, outline icon, filled icon, label)
    final items = [
      (0, Icons.home_outlined, Icons.home_rounded, l10n.feed),
      (1, Icons.people_outline, Icons.people_rounded, l10n.followingTitle),
      (
        2,
        Icons.chat_bubble_outline_rounded,
        Icons.chat_bubble_rounded,
        l10n.chatsTitle,
      ),
      (3, Icons.person_outline, Icons.person_rounded, l10n.profile),
    ];
    Widget tab(int k) {
      final it = items[k];
      return Expanded(
        child: _NavItem(
          icon: it.$2,
          activeIcon: it.$3,
          label: it.$4,
          selected: navigationShell.currentIndex == it.$1,
          badge: it.$1 == 2 ? unreadChats : 0,
          onTap: () => navigationShell.goBranch(
            it.$1,
            initialLocation: it.$1 == navigationShell.currentIndex,
          ),
        ),
      );
    }

    return Scaffold(
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
          child: GlassSurface(
            radius: 28,
            opacity: 0.55,
            padding: const EdgeInsets.all(5),
            child: Row(
              children: [
                tab(0),
                tab(1),
                if (isSeller)
                  _AddButton(
                    tooltip: l10n.addDish,
                    onTap: () => context.push('/create-batch'),
                  ),
                tab(2),
                tab(3),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Centre "add a dish" button, sellers only.
class _AddButton extends StatelessWidget {
  final String tooltip;
  final VoidCallback onTap;
  const _AddButton({required this.tooltip, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Tooltip(
        message: tooltip,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            width: 52,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.35),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final int badge;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badge = 0,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? context.cs.primary : context.cs.onSurfaceVariant;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        height: 50,
        decoration: BoxDecoration(
          // The "lens" under the active tab.
          color: selected
              ? context.cs.primary.withValues(alpha: 0.14)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected ? context.palette.glassEdge : Colors.transparent,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Badge(
              isLabelVisible: badge > 0,
              label: Text(badge > 99 ? '99+' : '$badge'),
              child: Icon(selected ? activeIcon : icon, color: color, size: 24),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
