import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_constants.dart';
import '../../auth/providers/auth_provider.dart';
import '../../home/model/post_model.dart';
import '../../home/providers/home_provider.dart';
import '../../profile/models/profile_model.dart';
import '../../profile/models/social_link_model.dart';

final searchQueryProvider = StateProvider<String>((ref) => '');
final searchCategoryProvider = StateProvider<String>((ref) => 'All');

final _mockDevelopers = <ProfileModel>[
  ProfileModel(
    id: 'd-1',
    userId: 'u-1',
    username: 'mayachen',
    fullName: 'Maya Chen',
    bio: 'Systems engineer exploring Rust, WebAssembly, and edge caching.',
    avatarUrl: '',
    location: 'Singapore',
    website: 'https://mayachen.dev',
    socialLinks: [
      SocialLinkModel(platform: 'github', url: 'https://github.com/mayachen'),
      SocialLinkModel(platform: 'leetcode', url: 'https://leetcode.com/mayachen'),
      SocialLinkModel(platform: 'linkedin', url: 'https://linkedin.com/in/mayachen'),
    ],
  ),
  ProfileModel(
    id: 'd-2',
    userId: 'u-2',
    username: 'kenjisato',
    fullName: 'Kenji Sato',
    bio: 'Competitive programmer (Candidate Master) & C++ tooling builder.',
    avatarUrl: '',
    location: 'Tokyo, Japan',
    website: 'https://kenji.sora.app',
    socialLinks: [
      SocialLinkModel(platform: 'codeforces', url: 'https://codeforces.com/profile/kenjisato'),
      SocialLinkModel(platform: 'github', url: 'https://github.com/kenjisato'),
    ],
  ),
  ProfileModel(
    id: 'd-3',
    userId: 'u-3',
    username: 'priyanair',
    fullName: 'Priya Nair',
    bio: 'Frontend architect crafting accessible React & Next.js static sites.',
    avatarUrl: '',
    location: 'Austin, USA',
    website: 'https://priyanair.dev',
    socialLinks: [
      SocialLinkModel(platform: 'github', url: 'https://github.com/priyanair'),
      SocialLinkModel(platform: 'linkedin', url: 'https://linkedin.com/in/priyanair'),
    ],
  ),
  ProfileModel(
    id: 'd-4',
    userId: 'u-4',
    username: 'rohanp',
    fullName: 'Rohan Patel',
    bio: 'Mobile dev focused on Flutter, Riverpod, and clean design systems.',
    avatarUrl: '',
    location: 'Pune, India',
    website: 'https://rohanp.sora.app',
    socialLinks: [
      SocialLinkModel(platform: 'github', url: 'https://github.com/rohanp'),
      SocialLinkModel(platform: 'leetcode', url: 'https://leetcode.com/rohanp'),
    ],
  ),
];

final searchUsersProvider = FutureProvider<List<ProfileModel>>((ref) async {
  final query = ref.watch(searchQueryProvider).trim().toLowerCase();
  final isDemo = ref.watch(demoModeProvider);

  if (isDemo) {
    if (query.isEmpty) return _mockDevelopers;
    return _mockDevelopers
        .where((u) =>
            u.username.toLowerCase().contains(query) ||
            u.fullName.toLowerCase().contains(query) ||
            u.bio.toLowerCase().contains(query))
        .toList();
  }

  final apiClient = ref.watch(apiClientProvider);

  final response = await apiClient.get(
    ApiConstants.userSearch,
    queryParameters: {'q': query},
  );

  if (response.statusCode == 200) {
    final data = response.data as Map<String, dynamic>;
    final usersRaw = data['users'] as List<dynamic>? ?? [];
    return usersRaw
        .map((u) => ProfileModel.fromJson(u as Map<String, dynamic>))
        .toList();
  }
  return [];
});

/// Searches posts via `GET /api/v1/posts` using `q=...` or `tag=...` when starting with `#`.
final searchPostsProvider = FutureProvider<List<PostModel>>((ref) async {
  final rawQuery = ref.watch(searchQueryProvider).trim();
  final isDemo = ref.watch(demoModeProvider);

  if (isDemo) {
    final posts = ref.watch(homeFeedProvider.select((s) => s.posts));
    if (rawQuery.isEmpty) return posts;
    if (rawQuery.startsWith('#')) {
      final tag = rawQuery.replaceAll(RegExp(r'^#+'), '').toLowerCase();
      return posts.where((p) => p.tags.any((t) => t.contains(tag))).toList();
    }
    final q = rawQuery.toLowerCase();
    return posts
        .where((p) =>
            p.title.toLowerCase().contains(q) ||
            p.content.toLowerCase().contains(q) ||
            p.authorUsername.toLowerCase().contains(q) ||
            p.tags.any((t) => t.contains(q)))
        .toList();
  }

  final apiClient = ref.watch(apiClientProvider);
  final queryParams = <String, dynamic>{'limit': 20, 'offset': 0};
  if (rawQuery.startsWith('#')) {
    final tag = rawQuery.replaceAll(RegExp(r'^#+'), '').toLowerCase();
    if (tag.isNotEmpty) queryParams['tag'] = tag;
  } else if (rawQuery.isNotEmpty) {
    queryParams['q'] = rawQuery;
  }

  final response = await apiClient.get(
    ApiConstants.posts,
    queryParameters: queryParams,
  );
  if (response.statusCode == 200) {
    return PostListResponse.fromJson(response.data).posts;
  }
  return const [];
});
