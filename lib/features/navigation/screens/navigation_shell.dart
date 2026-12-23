import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../components/brutal_widgets.dart';
import '../../../core/theme/app_theme.dart';

class NavigationShell extends StatelessWidget {
  final Widget child;

  const NavigationShell({super.key, required this.child});

  int _currentIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    if (location.startsWith('/projects')) return 1;
    if (location.startsWith('/search')) return 2;
    if (location.startsWith('/bot')) return 3;
    if (location.startsWith('/contests')) return 4;
    if (location.startsWith('/home')) return 0;
    return -1; // Profile screen opened via top-right icon
  }

  void _onTap(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go('/home');
        break;
      case 1:
        context.go('/projects');
        break;
      case 2:
        context.go('/search');
        break;
      case 3:
        context.go('/bot');
        break;
      case 4:
        context.go('/contests');
        break;
    }
  }

  void _showNotificationsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: AppTheme.foregroundColor,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Activity & Alerts',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            const _AlertTile(
              icon: Icons.rocket_launch_rounded,
              bgColor: AppTheme.successSoft,
              iconColor: AppTheme.successColor,
              title: 'algo-visualizer is live',
              subtitle: 'Next.js static export deployed in 34s',
            ),
            const SizedBox(height: 8),
            const _AlertTile(
              icon: Icons.notifications_active_rounded,
              bgColor: AppTheme.secondarySoft,
              iconColor: AppTheme.primaryColor,
              title: 'Codeforces Round 998 in 2h 18m',
              subtitle: 'Reminder synced with your schedule',
            ),
            const SizedBox(height: 8),
            const _AlertTile(
              icon: Icons.auto_awesome_rounded,
              bgColor: AppTheme.softColor,
              iconColor: AppTheme.foregroundColor,
              title: 'Resume ATS Score ready',
              subtitle: '86/100 match • 2 bullet improvements available',
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final index = _currentIndex(context);
    final isProfileActive = location.startsWith('/profile');

    const navItems = [
      (label: 'Home', icon: Icons.home_outlined, activeIcon: Icons.home_rounded),
      (
        label: 'Projects',
        icon: Icons.rocket_launch_outlined,
        activeIcon: Icons.rocket_launch_rounded
      ),
      (label: 'Search', icon: Icons.search_rounded, activeIcon: Icons.search_rounded),
      (
        label: 'AI-Bot',
        icon: Icons.auto_awesome_outlined,
        activeIcon: Icons.auto_awesome_rounded
      ),
      (
        label: 'Contests',
        icon: Icons.emoji_events_outlined,
        activeIcon: Icons.emoji_events_rounded
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.surfaceColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleSpacing: 16,
        // Sora name on top left with company logo right next to it
        title: GestureDetector(
          onTap: () => context.go('/home'),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Text(
                'Sora',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.6,
                  color: AppTheme.foregroundColor,
                ),
              ),
              SizedBox(width: 8),
              SoraLogoMark(size: 32, bordered: true),
            ],
          ),
        ),
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                tooltip: 'Notifications',
                icon: const Icon(
                  Icons.notifications_none_rounded,
                  color: AppTheme.foregroundColor,
                ),
                onPressed: () => _showNotificationsSheet(context),
              ),
              Positioned(
                top: 11,
                right: 11,
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppTheme.foregroundColor,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 14, left: 2),
            child: InkWell(
              onTap: () => context.go('/profile'),
              borderRadius: BorderRadius.circular(AppTheme.radiusButton),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: isProfileActive
                      ? AppTheme.primaryColor
                      : AppTheme.secondaryColor,
                  borderRadius: BorderRadius.circular(AppTheme.radiusButton),
                  border: Border.all(
                    color: AppTheme.borderColor,
                    width: AppTheme.borderWidth,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: AppTheme.foregroundColor,
                      offset: Offset(2, 2),
                      blurRadius: 0,
                    ),
                  ],
                ),
                child: Icon(
                  Icons.person_rounded,
                  size: 20,
                  color: isProfileActive
                      ? AppTheme.whiteColor
                      : AppTheme.foregroundColor,
                ),
              ),
            ),
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(2),
          child: ColoredBox(
            color: AppTheme.borderColor,
            child: SizedBox(width: double.infinity, height: 2),
          ),
        ),
      ),
      body: child,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppTheme.surfaceColor,
          border: Border(
            top: BorderSide(
              color: AppTheme.borderColor,
              width: AppTheme.borderWidth,
            ),
          ),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 66,
            child: Row(
              children: List.generate(navItems.length, (i) {
                final item = navItems[i];
                final selected = index == i;

                return Expanded(
                  child: InkWell(
                    onTap: () => _onTap(context, i),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 140),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: selected
                              ? BoxDecoration(
                                  color: AppTheme.primaryColor,
                                  borderRadius:
                                      BorderRadius.circular(AppTheme.radiusBadge),
                                  border: Border.all(
                                    color: AppTheme.borderColor,
                                    width: 1.5,
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: AppTheme.foregroundColor,
                                      offset: Offset(2, 2),
                                      blurRadius: 0,
                                    ),
                                  ],
                                )
                              : const BoxDecoration(),
                          child: Icon(
                            selected ? item.activeIcon : item.icon,
                            size: 20,
                            color: selected
                                ? AppTheme.whiteColor
                                : AppTheme.foregroundColor,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight:
                                selected ? FontWeight.w800 : FontWeight.w600,
                            color: selected
                                ? AppTheme.primaryColor
                                : AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _AlertTile extends StatelessWidget {
  final IconData icon;
  final Color bgColor;
  final Color iconColor;
  final String title;
  final String subtitle;

  const _AlertTile({
    required this.icon,
    required this.bgColor,
    required this.iconColor,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: AppTheme.brutalBox(
        color: AppTheme.whiteColor,
        radius: AppTheme.radiusButton,
        borderWidth: 1.5,
        boxShadow: const [
          BoxShadow(
            color: AppTheme.foregroundColor,
            offset: Offset(2, 2),
            blurRadius: 0,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(AppTheme.radiusBadge),
              border: Border.all(color: AppTheme.borderColor, width: 1.5),
            ),
            child: Icon(icon, size: 18, color: iconColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
