import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/post_model.dart';

final homeFilterProvider = StateProvider<String>((ref) => 'All');

class HomeFeedNotifier extends StateNotifier<List<PostModel>> {
  HomeFeedNotifier() : super(_initialPosts);

  static final List<PostModel> _initialPosts = [
    const PostModel(
      id: 'post-1',
      authorName: 'Alex Rivera',
      authorUsername: 'alexrivera',
      authorRole: 'Full-Stack Dev',
      avatarInitials: 'AR',
      avatarColor: Color(0xFFA35627),
      timeAgo: '18m',
      content:
          'Just shipped a static Next.js export of my interactive algorithm visualizer! Zero server costs, instant edge caching, and Lighthouse 100 across the board.',
      type: PostType.project,
      isAdvanced: true,
      projectName: 'algo-visualizer',
      projectFramework: 'Next.js Static',
      projectUrl: 'https://algo-visualizer.sora.app',
      tags: ['nextjs', 'static-export', 'algorithms'],
      likesCount: 42,
      commentsCount: 2,
      repostsCount: 9,
      isLiked: true,
      mediaItems: [
        MediaItem(
          id: 'm1',
          kind: MediaKind.image,
          title: 'Dijkstra & A* Live Canvas',
          subtitle: '60fps pathfinding grid with custom weights',
          gradientColors: [Color(0xFF321D12), Color(0xFF873F1D)],
          icon: Icons.hub_rounded,
        ),
        MediaItem(
          id: 'm2',
          kind: MediaKind.image,
          title: 'Sorting Benchmark Mode',
          subtitle: 'Compare QuickSort, MergeSort & HeapSort side by side',
          gradientColors: [Color(0xFFA35627), Color(0xFFDCA16D)],
          icon: Icons.bar_chart_rounded,
        ),
        MediaItem(
          id: 'm3',
          kind: MediaKind.image,
          title: 'Mobile-First Controls',
          subtitle: 'Touch-friendly playback scrubber & step debugger',
          gradientColors: [Color(0xFF473022), Color(0xFF8A7769)],
          icon: Icons.phone_android_rounded,
        ),
      ],
      comments: [
        CommentModel(
          id: 'c1',
          authorName: 'Maya Chen',
          username: 'mayachen',
          text: 'The step scrubber makes A* heuristics way easier to teach!',
          timeAgo: '12m',
        ),
        CommentModel(
          id: 'c2',
          authorName: 'Rohan Patel',
          username: 'rohanp',
          text: 'Nice! Did you use output: "export" in next.config?',
          timeAgo: '6m',
        ),
      ],
    ),
    const PostModel(
      id: 'post-2',
      authorName: 'Maya Chen',
      authorUsername: 'mayachen',
      authorRole: 'Systems Engineer',
      avatarInitials: 'MC',
      avatarColor: Color(0xFF873F1D),
      timeAgo: '2h',
      content:
          'Quick progress update on my weekend study tracker — keeping the post simple with one snapshot of today’s clean streak dashboard.',
      type: PostType.basic,
      isAdvanced: false,
      tags: ['buildinpublic', 'productivity'],
      likesCount: 28,
      commentsCount: 1,
      repostsCount: 4,
      mediaItems: [
        MediaItem(
          id: 'm4',
          kind: MediaKind.image,
          title: '14-Day Coding Streak',
          subtitle: 'Single media preview (Basic Post)',
          gradientColors: [Color(0xFF355E34), Color(0xFF477A46)],
          icon: Icons.local_fire_department_rounded,
        ),
      ],
      comments: [
        CommentModel(
          id: 'c3',
          authorName: 'Dev Kapoor',
          username: 'devkapoor',
          text: 'Consistency beats intensity every time!',
          timeAgo: '1h',
        ),
      ],
    ),
    const PostModel(
      id: 'post-3',
      authorName: 'Kenji Sato',
      authorUsername: 'kenjisato',
      authorRole: 'CP Enthusiast',
      avatarInitials: 'KS',
      avatarColor: Color(0xFF321D12),
      timeAgo: '4h',
      content:
          'Snippet from tonight’s Codeforces practice: clean iterative binary search pattern that avoids off-by-one bugs every single time.',
      type: PostType.code,
      isAdvanced: true,
      tags: ['dsa', 'competitive', 'cpp'],
      likesCount: 89,
      commentsCount: 2,
      repostsCount: 23,
      isBookmarked: true,
      mediaItems: [
        MediaItem(
          id: 'm5',
          kind: MediaKind.code,
          title: 'Lower Bound Template',
          language: 'Dart',
          codeSnippet: '''int lowerBound(List<int> arr, int target) {
  int lo = 0, hi = arr.length;
  while (lo < hi) {
    final mid = lo + ((hi - lo) >> 1);
    if (arr[mid] < target) {
      lo = mid + 1;
    } else {
      hi = mid;
    }
  }
  return lo;
}''',
        ),
      ],
      comments: [
        CommentModel(
          id: 'c4',
          authorName: 'Sara Lin',
          username: 'saralin',
          text: 'Using lo + ((hi - lo) >> 1) is super clean.',
          timeAgo: '3h',
        ),
        CommentModel(
          id: 'c5',
          authorName: 'Alex Rivera',
          username: 'alexrivera',
          text: 'Bookmarked for interview prep!',
          timeAgo: '2h',
        ),
      ],
    ),
    const PostModel(
      id: 'post-4',
      authorName: 'Priya Nair',
      authorUsername: 'priyanair',
      authorRole: 'Frontend Architect',
      avatarInitials: 'PN',
      avatarColor: Color(0xFFC47B27),
      timeAgo: '6h',
      content:
          'For static sites deployed via Sora Projects, what are you reaching for in 2026?',
      type: PostType.poll,
      isAdvanced: true,
      tags: ['react', 'nextjs', 'frontend'],
      likesCount: 64,
      commentsCount: 1,
      repostsCount: 11,
      pollOptions: [
        PollOption(id: 'o1', label: 'Next.js (Static Export)', votes: 54),
        PollOption(id: 'o2', label: 'React + Vite SPA', votes: 41),
        PollOption(id: 'o3', label: 'Depends on SEO needs', votes: 29),
      ],
      comments: [
        CommentModel(
          id: 'c6',
          authorName: 'Noah Brooks',
          username: 'noahb',
          text: 'Vite SPA for dashboards/tools, Next static for portfolios!',
          timeAgo: '5h',
        ),
      ],
    ),
  ];

  void toggleLike(String postId) {
    state = state.map((post) {
      if (post.id != postId) return post;
      final liked = !post.isLiked;
      return post.copyWith(
        isLiked: liked,
        likesCount: post.likesCount + (liked ? 1 : -1),
      );
    }).toList();
  }

  void toggleBookmark(String postId) {
    state = state.map((post) {
      if (post.id != postId) return post;
      return post.copyWith(isBookmarked: !post.isBookmarked);
    }).toList();
  }

  void toggleRepost(String postId) {
    state = state.map((post) {
      if (post.id != postId) return post;
      final reposted = !post.isReposted;
      return post.copyWith(
        isReposted: reposted,
        repostsCount: post.repostsCount + (reposted ? 1 : -1),
      );
    }).toList();
  }

  void votePoll(String postId, int optionIndex) {
    state = state.map((post) {
      if (post.id != postId) return post;
      if (post.selectedPollIndex == optionIndex) return post;

      final updatedOptions = List<PollOption>.generate(post.pollOptions.length, (i) {
        final option = post.pollOptions[i];
        var votes = option.votes;
        if (post.selectedPollIndex == i) votes -= 1;
        if (i == optionIndex) votes += 1;
        return option.copyWith(votes: votes < 0 ? 0 : votes);
      });

      return post.copyWith(
        pollOptions: updatedOptions,
        selectedPollIndex: optionIndex,
      );
    }).toList();
  }

  void addComment(String postId, String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    state = state.map((post) {
      if (post.id != postId) return post;
      final newComment = CommentModel(
        id: 'c-${DateTime.now().millisecondsSinceEpoch}',
        authorName: 'Alex Rivera',
        username: 'alexrivera',
        text: trimmed,
        timeAgo: 'now',
      );
      return post.copyWith(
        comments: [...post.comments, newComment],
        commentsCount: post.commentsCount + 1,
      );
    }).toList();
  }

  void addPost({
    required String content,
    required bool isAdvanced,
    required PostType type,
    List<MediaItem> mediaItems = const [],
    List<String> tags = const [],
    List<PollOption> pollOptions = const [],
    String visibility = 'Public',
  }) {
    final newPost = PostModel(
      id: 'post-${DateTime.now().millisecondsSinceEpoch}',
      authorName: 'Alex Rivera',
      authorUsername: 'alexrivera',
      authorRole: 'Full-Stack Dev',
      avatarInitials: 'AR',
      avatarColor: const Color(0xFFA35627),
      timeAgo: 'Just now',
      content: content.trim(),
      type: type,
      isAdvanced: isAdvanced,
      mediaItems: mediaItems,
      tags: tags,
      pollOptions: pollOptions,
      visibility: visibility,
    );
    state = [newPost, ...state];
  }
}

final homeFeedProvider =
    StateNotifierProvider<HomeFeedNotifier, List<PostModel>>((ref) {
  return HomeFeedNotifier();
});

final filteredHomeFeedProvider = Provider<List<PostModel>>((ref) {
  final posts = ref.watch(homeFeedProvider);
  final filter = ref.watch(homeFilterProvider);

  switch (filter) {
    case 'Basic':
      return posts.where((p) => !p.isAdvanced).toList();
    case 'Media':
      return posts
          .where((p) =>
              p.mediaItems.any((m) => m.kind == MediaKind.image || m.kind == MediaKind.video))
          .toList();
    case 'Code':
      return posts
          .where((p) => p.type == PostType.code || p.mediaItems.any((m) => m.kind == MediaKind.code))
          .toList();
    case 'Polls':
      return posts.where((p) => p.type == PostType.poll).toList();
    case 'Projects':
      return posts.where((p) => p.type == PostType.project).toList();
    default:
      return posts;
  }
});
