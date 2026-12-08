import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/profile_model.dart';
import '../models/social_link_model.dart';
import '../providers/profile_provider.dart';

class ProfileScreen extends ConsumerWidget {
  final String? username;

  const ProfileScreen({super.key, this.username});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOwnProfile = username == null || username!.isEmpty;

    if (isOwnProfile) {
      final profileAsync = ref.watch(myProfileProvider);
      return profileAsync.when(
        data: (profile) => profile == null
            ? const Center(child: Text('Profile not found'))
            : _buildProfileView(context, ref, profile, isOwner: true),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Error: $err', style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => ref.read(myProfileProvider.notifier).fetchProfile(),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    } else {
      final profileAsync = ref.watch(publicProfileProvider(username!));
      return profileAsync.when(
        data: (profile) => _buildProfileView(context, ref, profile, isOwner: false),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('User @$username not found'),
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
  }

  Widget _buildProfileView(
    BuildContext context,
    WidgetRef ref,
    ProfileModel profile, {
    required bool isOwner,
  }) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Profile Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Avatar
                          CircleAvatar(
                            radius: 40,
                            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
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
                                    style: TextStyle(
                                      fontSize: 32,
                                      fontWeight: FontWeight.bold,
                                      color: Theme.of(context).colorScheme.primary,
                                    ),
                                  )
                                : null,
                          ),
                          const SizedBox(width: 20),
                          // Name and Details
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        profile.fullName.isNotEmpty
                                            ? profile.fullName
                                            : profile.username,
                                        style: const TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    if (isOwner)
                                      OutlinedButton.icon(
                                        icon: const Icon(Icons.edit, size: 16),
                                        label: const Text('Edit Profile'),
                                        style: OutlinedButton.styleFrom(
                                          minimumSize: const Size(120, 36),
                                          padding: const EdgeInsets.symmetric(horizontal: 12),
                                        ),
                                        onPressed: () => context.push('/edit-profile'),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '@${profile.username}',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Theme.of(context).colorScheme.primary,
                                  ),
                                ),
                                if (profile.location.isNotEmpty || profile.website.isNotEmpty) ...[
                                  const SizedBox(height: 10),
                                  Wrap(
                                    spacing: 16,
                                    runSpacing: 4,
                                    children: [
                                      if (profile.location.isNotEmpty)
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(Icons.location_on_outlined,
                                                size: 15, color: Colors.grey),
                                            const SizedBox(width: 4),
                                            Text(
                                              profile.location,
                                              style: const TextStyle(
                                                  fontSize: 13, color: Colors.grey),
                                            ),
                                          ],
                                        ),
                                      if (profile.website.isNotEmpty)
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(Icons.link_rounded,
                                                size: 15, color: Colors.grey),
                                            const SizedBox(width: 4),
                                            Text(
                                              profile.website,
                                              style: const TextStyle(
                                                  fontSize: 13, color: Colors.blue),
                                            ),
                                          ],
                                        ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (profile.bio.isNotEmpty) ...[
                        const Divider(height: 32),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            profile.bio,
                            style: const TextStyle(
                              fontSize: 15,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Social & Competitive Programming Section
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Platforms & Profiles',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (isOwner)
                            TextButton.icon(
                              icon: const Icon(Icons.add_link, size: 18),
                              label: const Text('Manage Links'),
                              onPressed: () => context.push('/edit-profile'),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (profile.socialLinks.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16.0),
                          child: Center(
                            child: Text(
                              isOwner
                                  ? 'No social or coding profiles added yet. Click Manage Links to add your GitHub, LeetCode, or LinkedIn!'
                                  : 'No profiles linked yet.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.grey[500], fontSize: 13),
                            ),
                          ),
                        )
                      else
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: profile.socialLinks.map((link) {
                            return _buildPlatformChip(context, link);
                          }).toList(),
                        ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Projects Skeleton (Phase 2 Preview placeholder)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.rocket_launch_outlined, size: 20),
                          const SizedBox(width: 8),
                          const Text(
                            'Projects & Deployments',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.blue.shade50,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'Phase 2 Ready',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.blue.shade700,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Project showcase and one-click AWS deployments will activate in Phase 2.',
                        style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlatformChip(BuildContext context, SocialLinkModel link) {
    IconData iconData = Icons.link;
    Color chipColor = Colors.grey.shade100;
    Color textColor = Colors.black87;

    switch (link.platform.toLowerCase()) {
      case 'github':
        iconData = Icons.code;
        chipColor = const Color(0xFF24292E);
        textColor = Colors.white;
        break;
      case 'leetcode':
        iconData = Icons.psychology;
        chipColor = const Color(0xFFFFA116);
        textColor = Colors.white;
        break;
      case 'codeforces':
        iconData = Icons.bar_chart;
        chipColor = const Color(0xFF1F8ACB);
        textColor = Colors.white;
        break;
      case 'linkedin':
        iconData = Icons.business_center;
        chipColor = const Color(0xFF0077B5);
        textColor = Colors.white;
        break;
      case 'portfolio':
        iconData = Icons.language;
        chipColor = const Color(0xFF4F46E5);
        textColor = Colors.white;
        break;
    }

    return Chip(
      avatar: Icon(iconData, size: 16, color: textColor),
      label: Text(
        link.platform.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
      ),
      backgroundColor: chipColor,
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    );
  }
}
