import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../auth/providers/auth_provider.dart';
import '../model/post_model.dart';

final homeFilterProvider = StateProvider<String>((ref) => 'All');

class HomeFeedState {
  final List<PostModel> posts;
  final List<PostModel> savedPosts;
  final Map<String, List<PostCommentModel>> commentsByPost;
  final Set<String> loadingCommentsFor;
  final int total;
  final bool isLoading;
  final bool isLoadingMore;
  final bool isLoadingSaved;
  final bool isUploadingMedia;
  final String? error;
  final String? activeTag;
  final String? activeQuery;
  final String? activeUsername;
  final String? activeAuthorId;

  const HomeFeedState({
    this.posts = const [],
    this.savedPosts = const [],
    this.commentsByPost = const {},
    this.loadingCommentsFor = const {},
    this.total = 0,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.isLoadingSaved = false,
    this.isUploadingMedia = false,
    this.error,
    this.activeTag,
    this.activeQuery,
    this.activeUsername,
    this.activeAuthorId,
  });

  bool get hasMore => posts.length < total;

  bool get hasActiveFilters =>
      (activeTag != null && activeTag!.isNotEmpty) ||
      (activeQuery != null && activeQuery!.isNotEmpty) ||
      (activeUsername != null && activeUsername!.isNotEmpty) ||
      (activeAuthorId != null && activeAuthorId!.isNotEmpty);

  HomeFeedState copyWith({
    List<PostModel>? posts,
    List<PostModel>? savedPosts,
    Map<String, List<PostCommentModel>>? commentsByPost,
    Set<String>? loadingCommentsFor,
    int? total,
    bool? isLoading,
    bool? isLoadingMore,
    bool? isLoadingSaved,
    bool? isUploadingMedia,
    String? error,
    bool clearError = false,
    String? activeTag,
    bool clearActiveTag = false,
    String? activeQuery,
    bool clearActiveQuery = false,
    String? activeUsername,
    bool clearActiveUsername = false,
    String? activeAuthorId,
    bool clearActiveAuthorId = false,
  }) {
    return HomeFeedState(
      posts: posts ?? this.posts,
      savedPosts: savedPosts ?? this.savedPosts,
      commentsByPost: commentsByPost ?? this.commentsByPost,
      loadingCommentsFor: loadingCommentsFor ?? this.loadingCommentsFor,
      total: total ?? this.total,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isLoadingSaved: isLoadingSaved ?? this.isLoadingSaved,
      isUploadingMedia: isUploadingMedia ?? this.isUploadingMedia,
      error: clearError ? null : (error ?? this.error),
      activeTag: clearActiveTag ? null : (activeTag ?? this.activeTag),
      activeQuery: clearActiveQuery ? null : (activeQuery ?? this.activeQuery),
      activeUsername:
          clearActiveUsername ? null : (activeUsername ?? this.activeUsername),
      activeAuthorId:
          clearActiveAuthorId ? null : (activeAuthorId ?? this.activeAuthorId),
    );
  }
}

class HomeFeedNotifier extends StateNotifier<HomeFeedState> {
  static const int _pageSize = 20;

  final ApiClient _apiClient;
  final bool _isDemo;
  final bool _isAuthenticated;
  final PostAuthorModel _currentAuthor;

  HomeFeedNotifier(
    this._apiClient, {
    required this._isDemo,
    required this._isAuthenticated,
    required this._currentAuthor,
  }) : super(const HomeFeedState()) {
    fetchPosts();
    if (_isAuthenticated && !_isDemo) {
      fetchSavedPosts();
    }
  }

  static List<PostModel> _seedDemoPosts() {
    final now = DateTime.now();
    const alex = PostAuthorModel(
      userId: 'demo-user',
      username: 'alexrivera',
      fullName: 'Alex Rivera',
    );
    const maya = PostAuthorModel(
      userId: 'u-maya',
      username: 'mayachen',
      fullName: 'Maya Chen',
    );
    const kenji = PostAuthorModel(
      userId: 'u-kenji',
      username: 'kenjisato',
      fullName: 'Kenji Sato',
    );
    const priya = PostAuthorModel(
      userId: 'u-priya',
      username: 'priyanair',
      fullName: 'Priya Nair',
    );

    final orig1 = PostModel(
      id: 'post-1',
      authorId: alex.userId,
      author: alex,
      title: 'Shipping a Static Next.js Algorithm Visualizer',
      content:
          'Today I exported my pathfinding visualizer as a fully static Next.js build. Zero cold starts, crisp 60fps canvas rendering, and Lighthouse 100 across the board.Biggest lesson: keep graph state outside React re-renders and batch grid updates on requestAnimationFrame.',
      tags: const ['nextjs', 'algorithms', 'buildinpublic'],
      likesCount: 42,
      commentsCount: 3,
      savesCount: 14,
      sharesCount: 6,
      resharesCount: 5,
      isLiked: true,
      createdAt: now.subtract(const Duration(minutes: 24)),
      updatedAt: now.subtract(const Duration(minutes: 24)),
    );

    final post2 = PostModel(
      id: 'post-2',
      authorId: maya.userId,
      author: maya,
      title: 'Day 14: Building a Lock-Free Queue in Go',
      content:
          'Replaced a mutex-guarded ring buffer with atomic compare-and-swap slots. Latency tail (p99) dropped from 4.8ms to 0.7ms under bursty producer tests. Keeping the design small and verifiable with `-race` tests saved hours of debugging.',
      tags: const ['go', 'systems', 'concurrency'],
      likesCount: 67,
      commentsCount: 1,
      savesCount: 22,
      sharesCount: 9,
      resharesCount: 8,
      isSaved: true,
      createdAt: now.subtract(const Duration(hours: 3)),
      updatedAt: now.subtract(const Duration(hours: 3)),
    );

    final post3 = PostModel(
      id: 'post-3',
      authorId: kenji.userId,
      author: kenji,
      title: 'One Binary Search Template to End Off-by-One Bugs',
      content:
          'Switching to the half-open interval `[lo, hi)` invariant changed how I solve Codeforces problems. Always ask: does `mid` satisfy the monotonic predicate? Keep the answer inside `[lo, hi)` and loop while `lo < hi`.',
      tags: const ['dsa', 'competitive', 'binarysearch'],
      likesCount: 89,
      commentsCount: 0,
      savesCount: 31,
      sharesCount: 12,
      resharesCount: 11,
      createdAt: now.subtract(const Duration(hours: 7)),
      updatedAt: now.subtract(const Duration(hours: 7)),
    );

    final reshare = PostModel(
      id: 'post-4',
      authorId: priya.userId,
      author: priya,
      content:
          'Must-read for anyone tuning Go services — keeping benchmarks paired with `-race` is underrated.',
      isReshare: true,
      originalPostId: post2.id,
      originalPost: post2,
      likesCount: 19,
      commentsCount: 0,
      savesCount: 4,
      sharesCount: 2,
      resharesCount: 0,
      createdAt: now.subtract(const Duration(hours: 1, minutes: 30)),
      updatedAt: now.subtract(const Duration(hours: 1, minutes: 30)),
    );

    return [orig1, reshare, post2, post3];
  }

  static Map<String, List<PostCommentModel>> _seedDemoComments() {
    final now = DateTime.now();
    const alex = PostAuthorModel(
      userId: 'demo-user',
      username: 'alexrivera',
      fullName: 'Alex Rivera',
    );
    const maya = PostAuthorModel(
      userId: 'u-maya',
      username: 'mayachen',
      fullName: 'Maya Chen',
    );
    const rohan = PostAuthorModel(
      userId: 'u-rohan',
      username: 'rohanp',
      fullName: 'Rohan Patel',
    );

    return {
      'post-1': [
        PostCommentModel(
          id: 'c-1',
          postId: 'post-1',
          authorId: maya.userId,
          author: maya,
          content: 'Keeping graph state outside React re-renders makes a huge difference!',
          createdAt: now.subtract(const Duration(minutes: 18)),
          updatedAt: now.subtract(const Duration(minutes: 18)),
          replies: [
            PostCommentModel(
              id: 'c-1-r1',
              postId: 'post-1',
              authorId: alex.userId,
              parentId: 'c-1',
              author: alex,
              content: 'Exactly! Moving to a typed array + rAF cut frame drops to zero.',
              createdAt: now.subtract(const Duration(minutes: 12)),
              updatedAt: now.subtract(const Duration(minutes: 12)),
            ),
          ],
        ),
        PostCommentModel(
          id: 'c-2',
          postId: 'post-1',
          authorId: rohan.userId,
          author: rohan,
          content: 'Did you use `output: "export"` in next.config?',
          createdAt: now.subtract(const Duration(minutes: 9)),
          updatedAt: now.subtract(const Duration(minutes: 9)),
        ),
      ],
      'post-2': [
        PostCommentModel(
          id: 'c-3',
          postId: 'post-2',
          authorId: alex.userId,
          author: alex,
          content: '0.7ms p99 is wild! Would love to see the benchmark breakdown.',
          createdAt: now.subtract(const Duration(hours: 2)),
          updatedAt: now.subtract(const Duration(hours: 2)),
        ),
      ],
    };
  }

  /// Helper to transform a post everywhere in state (main list, saved list, and nested reshares).
  PostModel _transformRecursive(
    PostModel post,
    String targetId,
    PostModel Function(PostModel) transform,
  ) {
    var updated = post;
    if (post.originalPost != null && post.originalPost!.id == targetId) {
      updated = updated.copyWith(originalPost: transform(post.originalPost!));
    }
    if (post.id == targetId) {
      updated = transform(updated);
    }
    return updated;
  }

  void _updatePostInState(String targetId, PostModel Function(PostModel) transform) {
    final posts = state.posts
        .map((p) => _transformRecursive(p, targetId, transform))
        .toList();
    final saved = state.savedPosts
        .map((p) => _transformRecursive(p, targetId, transform))
        .toList();
    state = state.copyWith(posts: posts, savedPosts: saved);
  }

  PostModel? _findPostById(String postId) {
    for (final p in state.posts) {
      if (p.id == postId) return p;
      if (p.originalPost?.id == postId) return p.originalPost;
    }
    for (final p in state.savedPosts) {
      if (p.id == postId) return p;
      if (p.originalPost?.id == postId) return p.originalPost;
    }
    return null;
  }

  PostModel _extractPost(dynamic data) {
    if (data is Map<String, dynamic>) {
      final inner = data['post'];
      if (inner is Map<String, dynamic>) {
        return PostModel.fromJson(inner);
      }
      return PostModel.fromJson(data);
    }
    throw const FormatException('Unexpected post response format');
  }

  PostCommentModel _extractComment(dynamic data) {
    if (data is Map<String, dynamic>) {
      final inner = data['comment'] ?? data['reply'];
      if (inner is Map<String, dynamic>) {
        return PostCommentModel.fromJson(inner);
      }
      return PostCommentModel.fromJson(data);
    }
    throw const FormatException('Unexpected comment response format');
  }

  /// GET /api/v1/posts
  Future<void> fetchPosts({
    String? authorId,
    String? username,
    String? tag,
    String? q,
    bool useActiveFilters = false,
    bool loadMore = false,
  }) async {
    final effAuthorId = useActiveFilters ? state.activeAuthorId : authorId;
    final effUsername = useActiveFilters ? state.activeUsername : username;
    final effTag = useActiveFilters ? state.activeTag : tag;
    final effQ = useActiveFilters ? state.activeQuery : q;

    if (_isDemo) {
      if (state.posts.isEmpty && !loadMore) {
        final seeded = _seedDemoPosts();
        state = state.copyWith(
          posts: seeded,
          savedPosts: seeded.where((p) => p.isSaved).toList(),
          commentsByPost: _seedDemoComments(),
          total: seeded.length,
          isLoading: false,
          isLoadingMore: false,
          clearError: true,
          activeTag: effTag,
          clearActiveTag: effTag == null || effTag.isEmpty,
          activeQuery: effQ,
          clearActiveQuery: effQ == null || effQ.isEmpty,
          activeUsername: effUsername,
          clearActiveUsername: effUsername == null || effUsername.isEmpty,
          activeAuthorId: effAuthorId,
          clearActiveAuthorId: effAuthorId == null || effAuthorId.isEmpty,
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          isLoadingMore: false,
          clearError: true,
          activeTag: effTag,
          clearActiveTag: effTag == null || effTag.isEmpty,
          activeQuery: effQ,
          clearActiveQuery: effQ == null || effQ.isEmpty,
          activeUsername: effUsername,
          clearActiveUsername: effUsername == null || effUsername.isEmpty,
          activeAuthorId: effAuthorId,
          clearActiveAuthorId: effAuthorId == null || effAuthorId.isEmpty,
        );
      }
      return;
    }

    if (loadMore) {
      if (state.isLoadingMore || !state.hasMore) return;
      state = state.copyWith(isLoadingMore: true, clearError: true);
    } else {
      state = state.copyWith(
        isLoading: true,
        clearError: true,
        activeTag: effTag,
        clearActiveTag: effTag == null || effTag.isEmpty,
        activeQuery: effQ,
        clearActiveQuery: effQ == null || effQ.isEmpty,
        activeUsername: effUsername,
        clearActiveUsername: effUsername == null || effUsername.isEmpty,
        activeAuthorId: effAuthorId,
        clearActiveAuthorId: effAuthorId == null || effAuthorId.isEmpty,
      );
    }

    try {
      final query = <String, dynamic>{
        'limit': _pageSize,
        'offset': loadMore ? state.posts.length : 0,
      };
      if (effAuthorId != null && effAuthorId.trim().isNotEmpty) {
        query['author_id'] = effAuthorId.trim();
      }
      if (effUsername != null && effUsername.trim().isNotEmpty) {
        query['username'] = effUsername.trim();
      }
      if (effTag != null && effTag.trim().isNotEmpty) {
        query['tag'] = effTag.trim().replaceAll(RegExp(r'^#+'), '').toLowerCase();
      }
      if (effQ != null && effQ.trim().isNotEmpty) {
        query['q'] = effQ.trim();
      }

      final response = await _apiClient.get(
        ApiConstants.posts,
        queryParameters: query,
      );
      if (response.statusCode == 200) {
        final parsed = PostListResponse.fromJson(response.data);
        final nextPosts = loadMore
            ? [
                ...state.posts,
                ...parsed.posts.where(
                  (incoming) => !state.posts.any((e) => e.id == incoming.id),
                ),
              ]
            : parsed.posts;

        state = state.copyWith(
          posts: nextPosts,
          total: parsed.total,
          isLoading: false,
          isLoadingMore: false,
          clearError: true,
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          isLoadingMore: false,
          error: 'Failed to load posts',
        );
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        isLoadingMore: false,
        error: ApiClient.getErrorMessage(e),
      );
    }
  }

  Future<void> applyTagFilter(String? tag) async {
    final normalized = tag?.trim().replaceAll(RegExp(r'^#+'), '').toLowerCase();
    await fetchPosts(
      tag: (normalized == null || normalized.isEmpty) ? null : normalized,
      q: state.activeQuery,
    );
  }

  Future<void> clearFilters() async {
    await fetchPosts();
  }

  /// GET /api/v1/posts/saved (auth)
  Future<void> fetchSavedPosts() async {
    if (_isDemo) {
      state = state.copyWith(
        savedPosts: state.posts.where((p) => p.isSaved).toList(),
        isLoadingSaved: false,
      );
      return;
    }

    if (!_isAuthenticated) {
      state = state.copyWith(savedPosts: const [], isLoadingSaved: false);
      return;
    }

    state = state.copyWith(isLoadingSaved: true);
    try {
      final response = await _apiClient.get(ApiConstants.savedPosts);
      if (response.statusCode == 200) {
        final parsed = PostListResponse.fromJson(response.data);
        state = state.copyWith(
          savedPosts: parsed.posts,
          isLoadingSaved: false,
        );
      } else {
        state = state.copyWith(isLoadingSaved: false);
      }
    } catch (_) {
      state = state.copyWith(isLoadingSaved: false);
    }
  }

  /// GET /api/v1/posts/:id
  Future<PostModel?> getPost(String postId) async {
    if (_isDemo) {
      return _findPostById(postId);
    }
    try {
      final response = await _apiClient.get(ApiConstants.postById(postId));
      if (response.statusCode == 200) {
        final post = _extractPost(response.data);
        _updatePostInState(post.id, (_) => post);
        return post;
      }
      return null;
    } catch (_) {
      return _findPostById(postId);
    }
  }

  /// POST /api/v1/posts/media (multipart/form-data single image, max 5 MB)
  Future<(PostMediaUploadResult?, String?)> uploadMediaFile(
    String filePath,
  ) async {
    try {
      final file = File(filePath.trim());
      if (!await file.exists()) {
        return (null, 'File does not exist at that path.');
      }
      final bytes = await file.readAsBytes();
      final name = file.uri.pathSegments.isNotEmpty
          ? file.uri.pathSegments.last
          : 'upload.png';
      return await uploadMediaBytes(bytes, name);
    } catch (e) {
      return (null, 'Could not read image file: $e');
    }
  }

  Future<(PostMediaUploadResult?, String?)> uploadMediaBytes(
    Uint8List bytes,
    String filename,
  ) async {
    final validationError = PostMediaValidator.validateBytes(bytes);
    if (validationError != null) {
      return (null, validationError);
    }

    final mime = PostMediaValidator.detectImageMime(bytes) ?? 'image/png';
    final parts = mime.split('/');

    if (_isDemo) {
      final fake = PostMediaUploadResult(
        mediaUrl: 'https://picsum.photos/seed/${DateTime.now().millisecondsSinceEpoch}/1200/675',
        mediaType: mime,
        filename: filename,
        size: bytes.length,
      );
      return (fake, null);
    }

    state = state.copyWith(isUploadingMedia: true);
    try {
      final formData = FormData.fromMap({
        'file': MultipartFile.fromBytes(
          bytes,
          filename: filename,
          contentType: DioMediaType(parts[0], parts[1]),
        ),
      });

      final response = await _apiClient.postMultipart(
        ApiConstants.postMedia,
        formData: formData,
      );

      state = state.copyWith(isUploadingMedia: false);
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data is Map<String, dynamic>
            ? response.data as Map<String, dynamic>
            : <String, dynamic>{};
        final result = PostMediaUploadResult.fromJson(data);
        if (result.mediaUrl.isEmpty) {
          return (null, 'Server did not return a media URL.');
        }
        return (result, null);
      }
      return (null, 'Failed to upload image.');
    } catch (e) {
      state = state.copyWith(isUploadingMedia: false);
      return (null, ApiClient.getErrorMessage(e));
    }
  }

  /// POST /api/v1/posts
  Future<(PostModel?, String?)> createPost({
    String title = '',
    required String content,
    String mediaUrl = '',
    String mediaType = '',
    List<String> tags = const [],
  }) async {
    final trimmedTitle = title.trim();
    final trimmedContent = content.trim();
    final trimmedMediaUrl = mediaUrl.trim();
    final normalizedTags = normalizePostTags(tags);

    if (trimmedContent.isEmpty) {
      return (null, 'Post content cannot be empty.');
    }

    if (_isDemo) {
      final now = DateTime.now();
      final created = PostModel(
        id: 'post-${now.millisecondsSinceEpoch}',
        authorId: _currentAuthor.userId,
        author: _currentAuthor,
        title: trimmedTitle,
        content: trimmedContent,
        mediaUrl: trimmedMediaUrl,
        mediaType: trimmedMediaUrl.isNotEmpty
            ? (mediaType.isNotEmpty ? mediaType : 'image')
            : '',
        tags: normalizedTags,
        createdAt: now,
        updatedAt: now,
      );
      state = state.copyWith(
        posts: [created, ...state.posts],
        total: state.total + 1,
      );
      return (created, null);
    }

    try {
      final body = <String, dynamic>{
        'content': trimmedContent,
        'tags': normalizedTags,
      };
      if (trimmedTitle.isNotEmpty) body['title'] = trimmedTitle;
      if (trimmedMediaUrl.isNotEmpty) {
        body['media_url'] = trimmedMediaUrl;
        body['media_type'] = mediaType.isNotEmpty ? mediaType : 'image';
      }

      final response = await _apiClient.post(ApiConstants.posts, data: body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        final created = _extractPost(response.data);
        state = state.copyWith(
          posts: [created, ...state.posts],
          total: state.total + 1,
        );
        return (created, null);
      }
      return (null, 'Failed to publish post.');
    } catch (e) {
      return (null, ApiClient.getErrorMessage(e));
    }
  }

  /// PUT /api/v1/posts/:id
  Future<(PostModel?, String?)> updatePost({
    required String postId,
    String title = '',
    required String content,
    String? mediaUrl,
    String? mediaType,
    List<String> tags = const [],
  }) async {
    final trimmedTitle = title.trim();
    final trimmedContent = content.trim();
    final normalizedTags = normalizePostTags(tags);

    if (trimmedContent.isEmpty) {
      return (null, 'Post content cannot be empty.');
    }

    if (_isDemo) {
      PostModel? updatedPost;
      _updatePostInState(postId, (p) {
        updatedPost = p.copyWith(
          title: trimmedTitle,
          content: trimmedContent,
          mediaUrl: mediaUrl ?? '',
          mediaType: (mediaUrl != null && mediaUrl.trim().isNotEmpty)
              ? (mediaType ?? 'image')
              : '',
          clearMedia: mediaUrl == null || mediaUrl.trim().isEmpty,
          tags: normalizedTags,
          updatedAt: DateTime.now(),
        );
        return updatedPost!;
      });
      return (updatedPost, null);
    }

    try {
      final body = <String, dynamic>{
        'title': trimmedTitle,
        'content': trimmedContent,
        'tags': normalizedTags,
        'media_url': (mediaUrl ?? '').trim(),
        'media_type': (mediaUrl != null && mediaUrl.trim().isNotEmpty)
            ? (mediaType ?? 'image')
            : '',
      };

      final response =
          await _apiClient.put(ApiConstants.postById(postId), data: body);
      if (response.statusCode == 200) {
        final updated = _extractPost(response.data);
        _updatePostInState(postId, (_) => updated);
        return (updated, null);
      }
      return (null, 'Failed to update post.');
    } catch (e) {
      return (null, ApiClient.getErrorMessage(e));
    }
  }

  /// DELETE /api/v1/posts/:id
  Future<String?> deletePost(String postId) async {
    if (!_isDemo) {
      try {
        final response = await _apiClient.delete(ApiConstants.postById(postId));
        if (response.statusCode != 200 && response.statusCode != 204) {
          return 'Failed to delete post.';
        }
      } catch (e) {
        return ApiClient.getErrorMessage(e);
      }
    }

    // Remove post locally and null out originalPost on any reshare referencing it
    // (mirrors PostgreSQL ON DELETE SET NULL paired with is_reshare).
    List<PostModel> removeAndDetach(List<PostModel> list) {
      return list
          .where((p) => p.id != postId)
          .map((p) {
            if (p.originalPostId == postId || p.originalPost?.id == postId) {
              return p.copyWith(isReshare: true, clearOriginalPost: true);
            }
            return p;
          })
          .toList();
    }

    final removedFromMain = state.posts.any((p) => p.id == postId);
    final updatedComments = Map<String, List<PostCommentModel>>.from(
      state.commentsByPost,
    )..remove(postId);

    state = state.copyWith(
      posts: removeAndDetach(state.posts),
      savedPosts: removeAndDetach(state.savedPosts),
      commentsByPost: updatedComments,
      total: removedFromMain && state.total > 0 ? state.total - 1 : state.total,
    );
    return null;
  }

  /// POST/DELETE /api/v1/posts/:id/like (idempotent)
  Future<String?> toggleLike(String postId) async {
    final existing = _findPostById(postId);
    if (existing == null) return null;

    final nextLiked = !existing.isLiked;
    final prevCount = existing.likesCount;

    _updatePostInState(
      postId,
      (p) => p.copyWith(
        isLiked: nextLiked,
        likesCount: (p.likesCount + (nextLiked ? 1 : -1)).clamp(0, 1 << 30),
      ),
    );

    if (_isDemo) return null;

    try {
      final response = nextLiked
          ? await _apiClient.post(ApiConstants.postLike(postId))
          : await _apiClient.delete(ApiConstants.postLike(postId));

      if (response.statusCode == 200 || response.statusCode == 204) {
        if (response.data is Map<String, dynamic>) {
          final data = response.data as Map<String, dynamic>;
          final serverCount = (data['likes_count'] as num?)?.toInt();
          final serverLiked = data['is_liked'] as bool?;
          if (serverCount != null || serverLiked != null) {
            _updatePostInState(
              postId,
              (p) => p.copyWith(
                isLiked: serverLiked ?? nextLiked,
                likesCount: serverCount ?? p.likesCount,
              ),
            );
          }
        }
        return null;
      }

      // Revert on non-success
      _updatePostInState(
        postId,
        (p) => p.copyWith(isLiked: !nextLiked, likesCount: prevCount),
      );
      return 'Failed to update like.';
    } catch (e) {
      _updatePostInState(
        postId,
        (p) => p.copyWith(isLiked: !nextLiked, likesCount: prevCount),
      );
      return ApiClient.getErrorMessage(e);
    }
  }

  /// POST/DELETE /api/v1/posts/:id/save (idempotent)
  Future<String?> toggleSave(String postId) async {
    final existing = _findPostById(postId);
    if (existing == null) return null;

    final nextSaved = !existing.isSaved;
    final prevCount = existing.savesCount;

    _updatePostInState(
      postId,
      (p) => p.copyWith(
        isSaved: nextSaved,
        savesCount: (p.savesCount + (nextSaved ? 1 : -1)).clamp(0, 1 << 30),
      ),
    );

    // Sync savedPosts list immediately
    if (nextSaved) {
      final updatedPost = _findPostById(postId);
      if (updatedPost != null && !state.savedPosts.any((p) => p.id == postId)) {
        state = state.copyWith(savedPosts: [updatedPost, ...state.savedPosts]);
      }
    } else {
      state = state.copyWith(
        savedPosts: state.savedPosts.where((p) => p.id != postId).toList(),
      );
    }

    if (_isDemo) return null;

    try {
      final response = nextSaved
          ? await _apiClient.post(ApiConstants.postSave(postId))
          : await _apiClient.delete(ApiConstants.postSave(postId));

      if (response.statusCode == 200 || response.statusCode == 204) {
        if (response.data is Map<String, dynamic>) {
          final data = response.data as Map<String, dynamic>;
          final serverCount = (data['saves_count'] as num?)?.toInt();
          final serverSaved = data['is_saved'] as bool?;
          if (serverCount != null || serverSaved != null) {
            _updatePostInState(
              postId,
              (p) => p.copyWith(
                isSaved: serverSaved ?? nextSaved,
                savesCount: serverCount ?? p.savesCount,
              ),
            );
          }
        }
        return null;
      }

      // Revert
      _updatePostInState(
        postId,
        (p) => p.copyWith(isSaved: !nextSaved, savesCount: prevCount),
      );
      fetchSavedPosts();
      return 'Failed to update saved state.';
    } catch (e) {
      _updatePostInState(
        postId,
        (p) => p.copyWith(isSaved: !nextSaved, savesCount: prevCount),
      );
      fetchSavedPosts();
      return ApiClient.getErrorMessage(e);
    }
  }

  /// POST /api/v1/posts/:id/share
  Future<(PostShareResult?, String?)> sharePost(String postId) async {
    final fallbackUrl = '${ApiConstants.serverOrigin}/posts/$postId';

    if (_isDemo) {
      int nextCount = 1;
      _updatePostInState(postId, (p) {
        nextCount = p.sharesCount + 1;
        return p.copyWith(sharesCount: nextCount);
      });
      return (
        PostShareResult(shareUrl: fallbackUrl, sharesCount: nextCount),
        null,
      );
    }

    try {
      final response = await _apiClient.post(ApiConstants.postShare(postId));
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data is Map<String, dynamic>
            ? response.data as Map<String, dynamic>
            : <String, dynamic>{};
        final result = PostShareResult.fromJson(data);
        final resolvedUrl =
            result.shareUrl.isNotEmpty ? result.shareUrl : fallbackUrl;
        _updatePostInState(
          postId,
          (p) => p.copyWith(
            sharesCount: result.sharesCount ?? (p.sharesCount + 1),
          ),
        );
        return (
          PostShareResult(
            shareUrl: resolvedUrl,
            sharesCount: result.sharesCount,
          ),
          null,
        );
      }
      return (null, 'Failed to share post.');
    } catch (e) {
      return (null, ApiClient.getErrorMessage(e));
    }
  }

  /// POST /api/v1/posts/:id/reshare (flattened reshare chains)
  Future<(PostModel?, String?)> resharePost(
    String postId, {
    String content = '',
  }) async {
    final existing = _findPostById(postId);
    final targetId = existing?.reshareTargetId ?? postId;
    final trimmedNote = content.trim();

    if (_isDemo) {
      final original = _findPostById(targetId) ?? existing;
      if (original == null) {
        return (null, 'Original post no longer exists.');
      }
      if (original.isReshared) {
        return (null, 'You have already reshared this post.');
      }
      final now = DateTime.now();
      final updatedOriginal = original.copyWith(
        isReshared: true,
        resharesCount: original.resharesCount + 1,
      );
      _updatePostInState(original.id, (_) => updatedOriginal);
      final reshare = PostModel(
        id: 'reshare-${now.millisecondsSinceEpoch}',
        authorId: _currentAuthor.userId,
        author: _currentAuthor,
        content: trimmedNote,
        isReshare: true,
        originalPostId: original.id,
        originalPost: updatedOriginal,
        createdAt: now,
        updatedAt: now,
      );
      state = state.copyWith(
        posts: [reshare, ...state.posts],
        total: state.total + 1,
      );
      return (reshare, null);
    }

    try {
      final body = <String, dynamic>{
        if (trimmedNote.isNotEmpty) 'content': trimmedNote,
      };
      final response = await _apiClient.post(
        ApiConstants.postReshare(targetId),
        data: body,
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        PostModel? created;
        if (response.data is Map<String, dynamic>) {
          final parsed = _extractPost(response.data);
          if (parsed.id.isNotEmpty) {
            created = parsed;
          }
        }
        _updatePostInState(
          targetId,
          (p) => p.copyWith(
            isReshared: true,
            resharesCount: p.resharesCount + 1,
          ),
        );
        if (created != null && !state.posts.any((p) => p.id == created!.id)) {
          state = state.copyWith(
            posts: [created, ...state.posts],
            total: state.total + 1,
          );
        }
        return (created, null);
      }
      return (null, 'Failed to reshare post.');
    } catch (e) {
      return (null, ApiClient.getErrorMessage(e));
    }
  }

  /// DELETE /api/v1/posts/:id/reshare
  Future<String?> undoReshare(String postId) async {
    final existing = _findPostById(postId);
    final targetId = existing?.reshareTargetId ?? postId;

    if (!_isDemo) {
      try {
        final response = await _apiClient.delete(
          ApiConstants.postReshare(targetId),
        );
        if (response.statusCode != 200 && response.statusCode != 204) {
          return 'Failed to undo reshare.';
        }
      } catch (e) {
        return ApiClient.getErrorMessage(e);
      }
    }

    _updatePostInState(
      targetId,
      (p) => p.copyWith(
        isReshared: false,
        resharesCount: (p.resharesCount - 1).clamp(0, 1 << 30),
      ),
    );

    final nextPosts = state.posts
        .where(
          (p) =>
              !(p.isReshare &&
                  p.authorId == _currentAuthor.userId &&
                  p.originalPostId == targetId),
        )
        .toList();
    final removedCount = state.posts.length - nextPosts.length;
    state = state.copyWith(
      posts: nextPosts,
      total: (state.total - removedCount).clamp(0, 1 << 30),
    );
    return null;
  }

  /// GET /api/v1/posts/:id/comments
  Future<List<PostCommentModel>> fetchComments(String postId) async {
    if (_isDemo) {
      return state.commentsByPost[postId] ?? const [];
    }

    final loading = Set<String>.from(state.loadingCommentsFor)..add(postId);
    state = state.copyWith(loadingCommentsFor: loading);

    try {
      final response = await _apiClient.get(ApiConstants.postComments(postId));
      final nextLoading = Set<String>.from(state.loadingCommentsFor)
        ..remove(postId);

      if (response.statusCode == 200) {
        final raw = response.data;
        List<dynamic> list = const [];
        if (raw is List) {
          list = raw;
        } else if (raw is Map<String, dynamic>) {
          list = (raw['comments'] ?? raw['items'] ?? const []) as List<dynamic>;
        }
        final parsed = list
            .whereType<Map<String, dynamic>>()
            .map(PostCommentModel.fromJson)
            .toList();
        final threaded = PostCommentModel.buildThread(parsed);
        final updatedMap = Map<String, List<PostCommentModel>>.from(
          state.commentsByPost,
        )..[postId] = threaded;

        state = state.copyWith(
          commentsByPost: updatedMap,
          loadingCommentsFor: nextLoading,
        );
        _updatePostInState(
          postId,
          (p) => p.copyWith(commentsCount: PostCommentModel.totalCount(threaded)),
        );
        return threaded;
      }

      state = state.copyWith(loadingCommentsFor: nextLoading);
      return state.commentsByPost[postId] ?? const [];
    } catch (_) {
      final nextLoading = Set<String>.from(state.loadingCommentsFor)
        ..remove(postId);
      state = state.copyWith(loadingCommentsFor: nextLoading);
      return state.commentsByPost[postId] ?? const [];
    }
  }

  /// POST /api/v1/posts/:id/comments
  Future<String?> addComment(String postId, String content) async {
    final trimmed = content.trim();
    if (trimmed.isEmpty) return 'Comment cannot be empty.';

    PostCommentModel created;
    if (_isDemo) {
      final now = DateTime.now();
      created = PostCommentModel(
        id: 'c-${now.millisecondsSinceEpoch}',
        postId: postId,
        authorId: _currentAuthor.userId,
        author: _currentAuthor,
        content: trimmed,
        createdAt: now,
        updatedAt: now,
      );
    } else {
      try {
        final response = await _apiClient.post(
          ApiConstants.postComments(postId),
          data: {'content': trimmed},
        );
        if (response.statusCode != 200 && response.statusCode != 201) {
          return 'Failed to post comment.';
        }
        created = _extractComment(response.data);
      } catch (e) {
        return ApiClient.getErrorMessage(e);
      }
    }

    final existing = List<PostCommentModel>.from(
      state.commentsByPost[postId] ?? const [],
    );
    final updated = [...existing, created];
    final updatedMap = Map<String, List<PostCommentModel>>.from(
      state.commentsByPost,
    )..[postId] = updated;

    state = state.copyWith(commentsByPost: updatedMap);
    _updatePostInState(
      postId,
      (p) => p.copyWith(commentsCount: PostCommentModel.totalCount(updated)),
    );
    return null;
  }

  /// POST /api/v1/posts/:id/comments/:commentId/replies (strictly 1-level deep)
  Future<String?> addReply(
    String postId,
    String parentCommentId,
    String content,
  ) async {
    final trimmed = content.trim();
    if (trimmed.isEmpty) return 'Reply cannot be empty.';

    // Client-side guard matching backend ErrCommentReplyDepthExceeded.
    final currentComments = state.commentsByPost[postId] ?? const [];
    final isTopLevel = currentComments.any((c) => c.id == parentCommentId);
    if (!isTopLevel && currentComments.isNotEmpty) {
      return 'Replies can only be added one level deep.';
    }

    PostCommentModel reply;
    if (_isDemo) {
      final now = DateTime.now();
      reply = PostCommentModel(
        id: 'r-${now.millisecondsSinceEpoch}',
        postId: postId,
        authorId: _currentAuthor.userId,
        parentId: parentCommentId,
        author: _currentAuthor,
        content: trimmed,
        createdAt: now,
        updatedAt: now,
      );
    } else {
      try {
        final response = await _apiClient.post(
          ApiConstants.postCommentReplies(postId, parentCommentId),
          data: {'content': trimmed},
        );
        if (response.statusCode != 200 && response.statusCode != 201) {
          return 'Failed to post reply.';
        }
        reply = _extractComment(response.data);
      } catch (e) {
        return ApiClient.getErrorMessage(e);
      }
    }

    final updated = currentComments.map((c) {
      if (c.id != parentCommentId) return c;
      return c.copyWith(replies: [...c.replies, reply]);
    }).toList();
    final updatedMap = Map<String, List<PostCommentModel>>.from(
      state.commentsByPost,
    )..[postId] = updated;

    state = state.copyWith(commentsByPost: updatedMap);
    _updatePostInState(
      postId,
      (p) => p.copyWith(commentsCount: PostCommentModel.totalCount(updated)),
    );
    return null;
  }

  /// PUT /api/v1/posts/:id/comments/:commentId
  Future<String?> updateComment(
    String postId,
    String commentId,
    String content,
  ) async {
    final trimmed = content.trim();
    if (trimmed.isEmpty) return 'Comment cannot be empty.';

    DateTime updatedAt = DateTime.now();
    if (!_isDemo) {
      try {
        final response = await _apiClient.put(
          ApiConstants.postCommentById(postId, commentId),
          data: {'content': trimmed},
        );
        if (response.statusCode != 200) {
          return 'Failed to update comment.';
        }
        if (response.data is Map<String, dynamic>) {
          updatedAt = _extractComment(response.data).updatedAt;
        }
      } catch (e) {
        return ApiClient.getErrorMessage(e);
      }
    }

    final current = state.commentsByPost[postId] ?? const [];
    final updated = current.map((c) {
      if (c.id == commentId) {
        return c.copyWith(content: trimmed, updatedAt: updatedAt);
      }
      final updatedReplies = c.replies.map((r) {
        if (r.id == commentId) {
          return r.copyWith(content: trimmed, updatedAt: updatedAt);
        }
        return r;
      }).toList();
      return c.copyWith(replies: updatedReplies);
    }).toList();

    final updatedMap = Map<String, List<PostCommentModel>>.from(
      state.commentsByPost,
    )..[postId] = updated;

    state = state.copyWith(commentsByPost: updatedMap);
    return null;
  }

  /// DELETE /api/v1/posts/:id/comments/:commentId
  Future<String?> deleteComment(String postId, String commentId) async {
    if (!_isDemo) {
      try {
        final response = await _apiClient.delete(
          ApiConstants.postCommentById(postId, commentId),
        );
        if (response.statusCode != 200 && response.statusCode != 204) {
          return 'Failed to delete comment.';
        }
      } catch (e) {
        return ApiClient.getErrorMessage(e);
      }
    }

    final current = state.commentsByPost[postId] ?? const [];
    final updated = current
        .where((c) => c.id != commentId)
        .map(
          (c) => c.copyWith(
            replies: c.replies.where((r) => r.id != commentId).toList(),
          ),
        )
        .toList();

    final updatedMap = Map<String, List<PostCommentModel>>.from(
      state.commentsByPost,
    )..[postId] = updated;

    state = state.copyWith(commentsByPost: updatedMap);
    _updatePostInState(
      postId,
      (p) => p.copyWith(commentsCount: PostCommentModel.totalCount(updated)),
    );
    return null;
  }
}

final currentPostAuthorProvider = Provider<PostAuthorModel>((ref) {
  final isDemo = ref.watch(demoModeProvider);
  final user = ref.watch(authProvider.select((s) => s.user));
  if (isDemo || user == null) {
    return const PostAuthorModel(
      userId: 'demo-user',
      username: 'alexrivera',
      fullName: 'Alex Rivera',
    );
  }
  return PostAuthorModel(
    userId: user.id,
    username: user.profile?.username ?? user.email.split('@').first,
    fullName: user.profile?.fullName ?? '',
    avatarUrl: user.profile?.avatarUrl ?? '',
  );
});

final homeFeedProvider =
    StateNotifierProvider<HomeFeedNotifier, HomeFeedState>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  final isDemo = ref.watch(demoModeProvider);
  final token = ref.watch(authProvider.select((s) => s.token));
  final currentAuthor = ref.watch(currentPostAuthorProvider);
  return HomeFeedNotifier(
    apiClient,
    isDemo: isDemo,
    isAuthenticated: token != null && token.isNotEmpty,
    currentAuthor: currentAuthor,
  );
});

final filteredHomeFeedProvider = Provider<List<PostModel>>((ref) {
  final feed = ref.watch(homeFeedProvider);
  final filter = ref.watch(homeFilterProvider);

  switch (filter) {
    case 'Saved':
      return feed.savedPosts;
    case 'With Media':
      return feed.posts
          .where((p) => p.hasMedia || (p.originalPost?.hasMedia ?? false))
          .toList();
    case 'Reshares':
      return feed.posts.where((p) => p.isReshare).toList();
    default:
      return feed.posts;
  }
});

/// Fetches posts authored by a specific username (for profile screens).
final userPostsProvider =
    FutureProvider.family<List<PostModel>, String>((ref, username) async {
  final normalized = username.trim().toLowerCase();
  final isDemo = ref.watch(demoModeProvider);
  if (isDemo) {
    final all = ref.watch(homeFeedProvider.select((s) => s.posts));
    return all
        .where((p) => p.authorUsername.toLowerCase() == normalized)
        .toList();
  }

  final apiClient = ref.watch(apiClientProvider);
  final response = await apiClient.get(
    ApiConstants.posts,
    queryParameters: {'username': username.trim(), 'limit': 30, 'offset': 0},
  );
  if (response.statusCode == 200) {
    return PostListResponse.fromJson(response.data).posts;
  }
  return const [];
});
