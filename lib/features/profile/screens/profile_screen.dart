import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/providers/auth_provider.dart';
import '../../home/providers/home_provider.dart';
import '../../home/widgets/post_card.dart';
import '../../projects/providers/projects_provider.dart';
import '../models/profile_model.dart';
import '../models/social_link_model.dart';
import '../providers/connections_provider.dart';
import '../providers/profile_provider.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  final String? username;

  const ProfileScreen({super.key, this.username});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  int _activeTab = 0; // 0 = Posts, 1 = Projects, 2 = Activity

  static final ProfileModel _demoProfile = ProfileModel(
    id: 'demo-profile',
    userId: 'demo-user',
    username: 'alexrivera',
    fullName: 'Alex Rivera',
    bio:
        'Full-stack developer building fast Flutter apps, static React/Next.js web tools, and competitive programming utilities.',
    avatarUrl: '',
    location: 'Bengaluru, India',
    website: 'https://alexrivera.sora.app',
    socialLinks: [
      SocialLinkModel(platform: 'github', url: 'https://github.com/alexrivera'),
      SocialLinkModel(platform: 'leetcode', url: 'https://leetcode.com/alex_rivera'),
      SocialLinkModel(platform: 'codeforces', url: 'https://codeforces.com/profile/arivera_cf'),
      SocialLinkModel(platform: 'linkedin', url: 'https://linkedin.com/in/alex-rivera-dev'),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final isOwnProfile = widget.username == null || widget.username!.isEmpty;
    final isDemo = ref.watch(demoModeProvider);

    if (isOwnProfile && isDemo) {
      return _buildProfileView(context, _demoProfile, isOwner: true);
    }

    if (isOwnProfile) {
      final profileAsync = ref.watch(myProfileProvider);
      return profileAsync.when(
        data: (profile) => profile == null
            ? const Center(child: Text('Profile not found'))
            : _buildProfileView(context, profile, isOwner: true),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Error: $err', style: const TextStyle(color: Colors.red)),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () =>
                      ref.read(myProfileProvider.notifier).fetchProfile(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final profileAsync = ref.watch(publicProfileProvider(widget.username!));
    return profileAsync.when(
      data: (profile) => _buildProfileView(context, profile, isOwner: false),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('User @${widget.username} not found'),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => context.pop(),
              child: const Text('Go Back'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileView(
    BuildContext context,
    ProfileModel profile, {
    required bool isOwner,
  }) {
    final connections = ref.watch(connectionsProvider);
    final userPostsAsync = ref.watch(userPostsProvider(profile.username));
    final savedPosts = ref.watch(homeFeedProvider.select((s) => s.savedPosts));
    final projects = ref.watch(projectsProvider.select((s) => s.projects));
    final githubStatus =
        ref.watch(projectsProvider.select((s) => s.githubStatus));
    final connectedCount = connections.where((c) => c.id != 'github' && c.isConnected).length +
        (githubStatus.connected ? 1 : 0);
    final postsCount = userPostsAsync.valueOrNull?.length ?? 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Profile Hero Card
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 112,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        height: 76,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFF4F46E5), Color(0xFF06B6D4)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                      ),
                      Positioned(
                        left: 16,
                        bottom: 0,
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: CircleAvatar(
                            radius: 34,
                            backgroundColor: AppTheme.primarySoft,
                            backgroundImage: profile.avatarUrl.isNotEmpty
                                ? NetworkImage(profile.avatarUrl)
                                : null,
                            child: profile.avatarUrl.isEmpty
                                ? Text(
                                    profile.fullName.isNotEmpty
                                        ? profile.fullName[0].toUpperCase()
                                        : (profile.username.isNotEmpty
                                            ? profile.username[0].toUpperCase()
                                            : '?'),
                                    style: const TextStyle(
                                      fontSize: 26,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.primaryColor,
                                    ),
                                  )
                                : null,
                          ),
                        ),
                      ),
                      if (isOwner)
                        Positioned(
                          right: 8,
                          top: 82,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              OutlinedButton.icon(
                                icon: const Icon(Icons.edit, size: 15),
                                label: const Text('Edit'),
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(76, 32),
                                  padding: const EdgeInsets.symmetric(horizontal: 10),
                                  textStyle: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                onPressed: () => context.push('/edit-profile'),
                              ),
                              const SizedBox(width: 4),
                              IconButton(
                                tooltip: 'Log Out',
                                visualDensity: VisualDensity.compact,
                                icon: const Icon(Icons.logout_rounded, size: 20),
                                onPressed: () async {
                                  ref.read(demoModeProvider.notifier).state = false;
                                  await ref.read(authProvider.notifier).logout();
                                  if (context.mounted) {
                                    context.go('/login');
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.fullName.isNotEmpty
                            ? profile.fullName
                            : profile.username,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '@${profile.username}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                      if (profile.bio.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          profile.bio,
                          style: const TextStyle(fontSize: 13.5, height: 1.45),
                        ),
                      ],
                      if (profile.location.isNotEmpty || profile.website.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 14,
                          runSpacing: 4,
                          children: [
                            if (profile.location.isNotEmpty)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.location_on_outlined,
                                      size: 14, color: AppTheme.textSecondary),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      profile.location,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        color: AppTheme.textSecondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            if (profile.website.isNotEmpty)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.link_rounded,
                                      size: 14, color: AppTheme.primaryColor),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      profile.website,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        color: AppTheme.primaryColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ],
                      const Divider(height: 22),
                      Row(
                        children: [
                          _ProfileStat(label: 'Posts', value: '$postsCount'),
                          _ProfileStat(label: 'Sites', value: '${projects.length}'),
                          _ProfileStat(label: 'Connected', value: '$connectedCount'),
                          const _ProfileStat(label: 'Streak', value: '14d'),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Connections Section (GitHub, Coding Platforms, LinkedIn, Email)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Connections',
                              style: TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              'GitHub, coding platforms, LinkedIn & email',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (isOwner)
                        TextButton(
                          onPressed: () => context.push('/connections'),
                          child: const Text('Manage'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: connections.map((c) {
                      final connected =
                          c.id == 'github' ? githubStatus.connected : c.isConnected;
                      return InkWell(
                        onTap: isOwner ? () => context.push('/connections') : null,
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: connected
                                ? c.accentColor.withValues(alpha: 0.1)
                                : AppTheme.backgroundColor,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: connected
                                  ? c.accentColor.withValues(alpha: 0.35)
                                  : AppTheme.borderColor,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                c.icon,
                                size: 15,
                                color: connected
                                    ? c.accentColor
                                    : AppTheme.textSecondary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                c.name,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: connected
                                      ? AppTheme.textPrimary
                                      : AppTheme.textSecondary,
                                ),
                              ),
                              if (connected) ...[
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.check_circle,
                                  size: 13,
                                  color: AppTheme.successColor,
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Profile Content Tabs
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                _SegmentTab(
                  label: 'Posts',
                  selected: _activeTab == 0,
                  onTap: () => setState(() => _activeTab = 0),
                ),
                _SegmentTab(
                  label: 'Projects',
                  selected: _activeTab == 1,
                  onTap: () => setState(() => _activeTab = 1),
                ),
                _SegmentTab(
                  label: isOwner ? 'Saved' : 'Activity',
                  selected: _activeTab == 2,
                  onTap: () {
                    setState(() => _activeTab = 2);
                    if (isOwner) {
                      ref.read(homeFeedProvider.notifier).fetchSavedPosts();
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          if (_activeTab == 0)
            userPostsAsync.when(
              data: (userPosts) {
                if (userPosts.isEmpty) {
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(
                        child: Text(
                          'No posts yet.',
                          style: TextStyle(color: AppTheme.textSecondary),
                        ),
                      ),
                    ),
                  );
                }
                return Column(
                  children: userPosts
                      .map(
                        (post) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: PostCard(
                            post: post,
                            onTagTap: (tag) {
                              ref
                                  .read(homeFeedProvider.notifier)
                                  .applyTagFilter(tag);
                              context.go('/home');
                            },
                          ),
                        ),
                      )
                      .toList(),
                );
              },
              loading: () => const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (err, _) => Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Failed to load posts: $err',
                    style: const TextStyle(color: AppTheme.errorColor),
                  ),
                ),
              ),
            )
          else if (_activeTab == 1)
            ...projects.take(3).map(
                  (proj) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      child: ListTile(
                        onTap: () => context.push('/projects/${proj.id}'),
                        leading: const Icon(Icons.rocket_launch_rounded,
                            color: AppTheme.primaryColor),
                        title: Text(
                          proj.name,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          '${proj.frameworkLabel} ${proj.staticModeLabel}${proj.resolvedLiveUrl.isNotEmpty ? " • ${proj.resolvedLiveUrl}" : ""}',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: const Icon(Icons.chevron_right),
                      ),
                    ),
                  ),
                )
          else if (isOwner)
            savedPosts.isEmpty
                ? const Card(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(
                        child: Text(
                          'No saved posts yet. Bookmark posts on Home to find them here.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppTheme.textSecondary),
                        ),
                      ),
                    ),
                  )
                : Column(
                    children: savedPosts
                        .map(
                          (post) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: PostCard(
                              post: post,
                              onTagTap: (tag) {
                                ref
                                    .read(homeFeedProvider.notifier)
                                    .applyTagFilter(tag);
                                context.go('/home');
                              },
                            ),
                          ),
                        )
                        .toList(),
                  )
          else
            Card(
              child: Column(
                children: const [
                  ListTile(
                    leading: Icon(Icons.check_circle_outline,
                        color: AppTheme.successColor),
                    title: Text('Deployed algo-visualizer (Next.js Static)'),
                    subtitle: Text('18 minutes ago'),
                  ),
                  Divider(height: 1),
                  ListTile(
                    leading: Icon(Icons.notifications_active_outlined,
                        color: AppTheme.primaryColor),
                    title: Text('Scheduled Codeforces Round 998'),
                    subtitle: Text('Reminder set 30m before start'),
                  ),
                  Divider(height: 1),
                  ListTile(
                    leading: Icon(Icons.auto_awesome_outlined,
                        color: AppTheme.secondaryColor),
                    title: Text('Polished 2 resume bullets with Sora AI'),
                    subtitle: Text('Yesterday'),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  final String label;
  final String value;

  const _ProfileStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11.5, color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _SegmentTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SegmentTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: selected ? AppTheme.primaryColor : AppTheme.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
