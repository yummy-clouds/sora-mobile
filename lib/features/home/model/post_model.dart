import '../../../core/constants/api_constants.dart';

/// Normalizes post tags the same way the backend does:
/// trim, strip leading `#`, lowercase, deduplicate, and drop empty entries.
List<String> normalizePostTags(Iterable<String> rawTags) {
  final seen = <String>{};
  final result = <String>[];
  for (final raw in rawTags) {
    final cleaned = raw.trim().replaceAll(RegExp(r'^#+'), '').toLowerCase();
    if (cleaned.isEmpty || seen.contains(cleaned)) continue;
    seen.add(cleaned);
    result.add(cleaned);
  }
  return result;
}

/// Formats a timestamp into a compact relative string (e.g. `now`, `12m`, `3h`, `2d`).
String formatTimeAgo(DateTime dateTime, {DateTime? now}) {
  final diff = (now ?? DateTime.now()).difference(dateTime);
  if (diff.inSeconds < 45) return 'now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m';
  if (diff.inHours < 24) return '${diff.inHours}h';
  if (diff.inDays < 30) return '${diff.inDays}d';
  final months = diff.inDays ~/ 30;
  if (months < 12) return '${months}mo';
  return '${diff.inDays ~/ 365}y';
}

/// Client-side validator matching the backend's single-image upload rules:
/// magic-byte detection for JPEG, PNG, WebP, and GIF, max 5 MB.
class PostMediaValidator {
  static const int maxBytes = 5 * 1024 * 1024; // 5 MB

  /// Returns detected MIME type (`image/jpeg`, `image/png`, `image/webp`, `image/gif`),
  /// or `null` if the bytes do not match a supported image format.
  static String? detectImageMime(List<int> bytes) {
    if (bytes.length < 12) return null;

    // JPEG: FF D8 FF
    if (bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF) {
      return 'image/jpeg';
    }

    // PNG: 89 50 4E 47 0D 0A 1A 0A
    if (bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47 &&
        bytes[4] == 0x0D &&
        bytes[5] == 0x0A &&
        bytes[6] == 0x1A &&
        bytes[7] == 0x0A) {
      return 'image/png';
    }

    // GIF: GIF87a or GIF89a
    if (bytes[0] == 0x47 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x38 &&
        (bytes[4] == 0x37 || bytes[4] == 0x39) &&
        bytes[5] == 0x61) {
      return 'image/gif';
    }

    // WebP: RIFF....WEBP
    if (bytes[0] == 0x52 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x46 &&
        bytes[8] == 0x57 &&
        bytes[9] == 0x45 &&
        bytes[10] == 0x42 &&
        bytes[11] == 0x50) {
      return 'image/webp';
    }

    return null;
  }

  /// Validates file size and image magic bytes. Returns an error message or null if valid.
  static String? validateBytes(List<int> bytes) {
    if (bytes.isEmpty) {
      return 'Selected file is empty.';
    }
    if (bytes.length > maxBytes) {
      return 'Image must be 5 MB or smaller.';
    }
    if (detectImageMime(bytes) == null) {
      return 'Only JPEG, PNG, WebP, and GIF images are supported.';
    }
    return null;
  }
}

class PostAuthorModel {
  final String userId;
  final String username;
  final String fullName;
  final String avatarUrl;

  const PostAuthorModel({
    required this.userId,
    required this.username,
    this.fullName = '',
    this.avatarUrl = '',
  });

  String get displayName =>
      fullName.trim().isNotEmpty ? fullName.trim() : (username.isNotEmpty ? username : 'Developer');

  String get resolvedAvatarUrl => ApiConstants.resolveMediaUrl(avatarUrl);

  String get initials {
    final source = displayName.trim();
    if (source.isEmpty) return '?';
    final parts = source.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return source.length >= 2
        ? source.substring(0, 2).toUpperCase()
        : source[0].toUpperCase();
  }

  factory PostAuthorModel.fromJson(
    Map<String, dynamic> json, {
    String fallbackAuthorId = '',
  }) {
    return PostAuthorModel(
      userId: (json['user_id'] ?? json['id'] ?? fallbackAuthorId).toString(),
      username: (json['username'] ?? json['author_username'] ?? '').toString(),
      fullName: (json['full_name'] ??
              json['author_full_name'] ??
              json['author_name'] ??
              json['name'] ??
              '')
          .toString(),
      avatarUrl: (json['avatar_url'] ?? json['author_avatar_url'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'username': username,
      'full_name': fullName,
      'avatar_url': avatarUrl,
    };
  }
}

class PostCommentModel {
  final String id;
  final String postId;
  final String authorId;
  final String? parentId;
  final PostAuthorModel author;
  final String content;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<PostCommentModel> replies;

  const PostCommentModel({
    required this.id,
    required this.postId,
    required this.authorId,
    this.parentId,
    required this.author,
    required this.content,
    required this.createdAt,
    required this.updatedAt,
    this.replies = const [],
  });

  bool get isReply => parentId != null && parentId!.isNotEmpty;

  String get timeAgo => formatTimeAgo(createdAt);

  factory PostCommentModel.fromJson(Map<String, dynamic> json) {
    final authorId = (json['author_id'] ?? json['user_id'] ?? '').toString();
    final authorRaw = json['author'];
    final author = authorRaw is Map<String, dynamic>
        ? PostAuthorModel.fromJson(authorRaw, fallbackAuthorId: authorId)
        : PostAuthorModel.fromJson(json, fallbackAuthorId: authorId);

    final rawParentId = json['parent_id'] ?? json['parent_comment_id'];
    final parentId = rawParentId != null && rawParentId.toString().isNotEmpty
        ? rawParentId.toString()
        : null;

    final createdAt = (DateTime.tryParse(json['created_at']?.toString() ?? '') ??
            DateTime.now())
        .toLocal();
    final updatedAt = (DateTime.tryParse(json['updated_at']?.toString() ?? '') ??
            createdAt)
        .toLocal();

    final rawReplies = json['replies'];
    final replies = rawReplies is List
        ? rawReplies
            .whereType<Map<String, dynamic>>()
            .map(PostCommentModel.fromJson)
            .toList()
        : const <PostCommentModel>[];

    return PostCommentModel(
      id: (json['id'] ?? '').toString(),
      postId: (json['post_id'] ?? '').toString(),
      authorId: authorId.isNotEmpty ? authorId : author.userId,
      parentId: parentId,
      author: author,
      content: (json['content'] ?? json['text'] ?? json['body'] ?? '').toString(),
      createdAt: createdAt,
      updatedAt: updatedAt,
      replies: replies,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'post_id': postId,
      'author_id': authorId,
      if (parentId != null) 'parent_id': parentId,
      'author': author.toJson(),
      'content': content,
      'created_at': createdAt.toUtc().toIso8601String(),
      'updated_at': updatedAt.toUtc().toIso8601String(),
      if (replies.isNotEmpty)
        'replies': replies.map((r) => r.toJson()).toList(),
    };
  }

  PostCommentModel copyWith({
    String? content,
    DateTime? updatedAt,
    List<PostCommentModel>? replies,
  }) {
    return PostCommentModel(
      id: id,
      postId: postId,
      authorId: authorId,
      parentId: parentId,
      author: author,
      content: content ?? this.content,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      replies: replies ?? this.replies,
    );
  }

  /// Normalizes either nested comments or flat `parent_id`-linked rows into a
  /// strictly 1-level-deep list of top-level comments with nested `replies`.
  static List<PostCommentModel> buildThread(List<PostCommentModel> raw) {
    final topLevel = <String, PostCommentModel>{};
    final orderedTopIds = <String>[];
    final repliesByParent = <String, List<PostCommentModel>>{};
    final seenReplyIds = <String>{};

    void recordReply(String parentId, PostCommentModel reply) {
      if (reply.id.isNotEmpty && !seenReplyIds.add(reply.id)) return;
      final normalized = reply.copyWith(replies: const []);
      repliesByParent.putIfAbsent(parentId, () => []).add(normalized);
    }

    for (final comment in raw) {
      if (!comment.isReply) {
        if (!topLevel.containsKey(comment.id)) {
          orderedTopIds.add(comment.id);
        }
        topLevel[comment.id] = comment.copyWith(replies: const []);
        for (final nested in comment.replies) {
          recordReply(comment.id, nested);
        }
      } else {
        recordReply(comment.parentId!, comment);
      }
    }

    final result = <PostCommentModel>[];
    for (final id in orderedTopIds) {
      final parent = topLevel[id]!;
      final replies = repliesByParent[id] ?? const <PostCommentModel>[];
      result.add(parent.copyWith(replies: replies));
    }
    return result;
  }

  /// Counts total comments including all 1-level replies.
  static int totalCount(List<PostCommentModel> threaded) {
    var count = 0;
    for (final c in threaded) {
      count += 1 + c.replies.length;
    }
    return count;
  }
}

class PostMediaUploadResult {
  final String mediaUrl;
  final String mediaType;
  final String filename;
  final int size;

  const PostMediaUploadResult({
    required this.mediaUrl,
    this.mediaType = 'image',
    this.filename = '',
    this.size = 0,
  });

  String get resolvedUrl => ApiConstants.resolveMediaUrl(mediaUrl);

  factory PostMediaUploadResult.fromJson(Map<String, dynamic> json) {
    final url = (json['media_url'] ?? json['url'] ?? json['path'] ?? '').toString();
    return PostMediaUploadResult(
      mediaUrl: url,
      mediaType: (json['media_type'] ?? json['content_type'] ?? 'image').toString(),
      filename: (json['filename'] ?? json['file_name'] ?? '').toString(),
      size: (json['size'] as num?)?.toInt() ?? 0,
    );
  }
}

class PostShareResult {
  final String shareUrl;
  final int? sharesCount;

  const PostShareResult({
    required this.shareUrl,
    this.sharesCount,
  });

  factory PostShareResult.fromJson(Map<String, dynamic> json) {
    return PostShareResult(
      shareUrl: (json['share_url'] ?? json['url'] ?? '').toString(),
      sharesCount: (json['shares_count'] as num?)?.toInt(),
    );
  }
}

class PostModel {
  final String id;
  final String authorId;
  final PostAuthorModel author;
  final String title;
  final String content;
  final String mediaUrl;
  final String mediaType;
  final List<String> tags;
  final bool isReshare;
  final String? originalPostId;
  final PostModel? originalPost;
  final int likesCount;
  final int commentsCount;
  final int savesCount;
  final int sharesCount;
  final int resharesCount;
  final bool isLiked;
  final bool isSaved;
  final bool isReshared;
  final DateTime createdAt;
  final DateTime updatedAt;

  const PostModel({
    required this.id,
    required this.authorId,
    required this.author,
    this.title = '',
    required this.content,
    this.mediaUrl = '',
    this.mediaType = '',
    this.tags = const [],
    this.isReshare = false,
    this.originalPostId,
    this.originalPost,
    this.likesCount = 0,
    this.commentsCount = 0,
    this.savesCount = 0,
    this.sharesCount = 0,
    this.resharesCount = 0,
    this.isLiked = false,
    this.isSaved = false,
    this.isReshared = false,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get hasMedia => mediaUrl.trim().isNotEmpty;
  String get displayMediaUrl => ApiConstants.resolveMediaUrl(mediaUrl);

  /// True when this post is a reshare whose original post has been deleted.
  bool get isDeletedOriginal => isReshare && originalPost == null;

  String get timeAgo => formatTimeAgo(createdAt);
  String get authorName => author.displayName;
  String get authorUsername => author.username;
  String get avatarInitials => author.initials;

  /// Target ID to reshare (flattens reshare chains to the original post ID).
  String get reshareTargetId =>
      isReshare && originalPostId != null && originalPostId!.isNotEmpty
          ? originalPostId!
          : id;

  factory PostModel.fromJson(Map<String, dynamic> json) {
    final authorId = (json['author_id'] ?? json['user_id'] ?? '').toString();
    final authorRaw = json['author'];
    final author = authorRaw is Map<String, dynamic>
        ? PostAuthorModel.fromJson(authorRaw, fallbackAuthorId: authorId)
        : PostAuthorModel.fromJson(json, fallbackAuthorId: authorId);

    final rawTags = json['tags'];
    final tags = rawTags is List
        ? normalizePostTags(rawTags.map((t) => t.toString()))
        : const <String>[];

    final rawOrigId = json['original_post_id'];
    final originalPostId = rawOrigId != null && rawOrigId.toString().isNotEmpty
        ? rawOrigId.toString()
        : null;

    final origRaw = json['original_post'];
    final originalPost =
        origRaw is Map<String, dynamic> ? PostModel.fromJson(origRaw) : null;

    final isReshare = (json['is_reshare'] as bool?) ??
        (originalPostId != null || originalPost != null);

    final createdAt = (DateTime.tryParse(json['created_at']?.toString() ?? '') ??
            DateTime.now())
        .toLocal();
    final updatedAt = (DateTime.tryParse(json['updated_at']?.toString() ?? '') ??
            createdAt)
        .toLocal();

    bool parseBool(List<String> keys) {
      for (final k in keys) {
        final v = json[k];
        if (v is bool) return v;
      }
      return false;
    }

    return PostModel(
      id: (json['id'] ?? '').toString(),
      authorId: authorId.isNotEmpty ? authorId : author.userId,
      author: author,
      title: (json['title'] ?? '').toString(),
      content: (json['content'] ?? json['body'] ?? '').toString(),
      mediaUrl: (json['media_url'] ?? '').toString(),
      mediaType: (json['media_type'] ?? '').toString(),
      tags: tags,
      isReshare: isReshare,
      originalPostId: originalPostId,
      originalPost: originalPost,
      likesCount: (json['likes_count'] as num?)?.toInt() ?? 0,
      commentsCount: (json['comments_count'] as num?)?.toInt() ?? 0,
      savesCount: (json['saves_count'] as num?)?.toInt() ?? 0,
      sharesCount: (json['shares_count'] as num?)?.toInt() ?? 0,
      resharesCount: (json['reshares_count'] as num?)?.toInt() ?? 0,
      isLiked: parseBool(['is_liked', 'liked_by_me', 'viewer_has_liked']),
      isSaved: parseBool(['is_saved', 'saved_by_me', 'viewer_has_saved']),
      isReshared:
          parseBool(['is_reshared', 'reshared_by_me', 'viewer_has_reshared']),
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'author_id': authorId,
      'author': author.toJson(),
      if (title.isNotEmpty) 'title': title,
      'content': content,
      if (mediaUrl.isNotEmpty) 'media_url': mediaUrl,
      if (mediaType.isNotEmpty) 'media_type': mediaType,
      'tags': tags,
      'is_reshare': isReshare,
      if (originalPostId != null) 'original_post_id': originalPostId,
      if (originalPost != null) 'original_post': originalPost!.toJson(),
      'likes_count': likesCount,
      'comments_count': commentsCount,
      'saves_count': savesCount,
      'shares_count': sharesCount,
      'reshares_count': resharesCount,
      'is_liked': isLiked,
      'is_saved': isSaved,
      'is_reshared': isReshared,
      'created_at': createdAt.toUtc().toIso8601String(),
      'updated_at': updatedAt.toUtc().toIso8601String(),
    };
  }

  PostModel copyWith({
    String? title,
    String? content,
    String? mediaUrl,
    String? mediaType,
    bool clearMedia = false,
    List<String>? tags,
    bool? isReshare,
    String? originalPostId,
    PostModel? originalPost,
    bool clearOriginalPost = false,
    int? likesCount,
    int? commentsCount,
    int? savesCount,
    int? sharesCount,
    int? resharesCount,
    bool? isLiked,
    bool? isSaved,
    bool? isReshared,
    DateTime? updatedAt,
  }) {
    return PostModel(
      id: id,
      authorId: authorId,
      author: author,
      title: title ?? this.title,
      content: content ?? this.content,
      mediaUrl: clearMedia ? '' : (mediaUrl ?? this.mediaUrl),
      mediaType: clearMedia ? '' : (mediaType ?? this.mediaType),
      tags: tags ?? this.tags,
      isReshare: isReshare ?? this.isReshare,
      originalPostId:
          clearOriginalPost ? null : (originalPostId ?? this.originalPostId),
      originalPost:
          clearOriginalPost ? null : (originalPost ?? this.originalPost),
      likesCount: likesCount ?? this.likesCount,
      commentsCount: commentsCount ?? this.commentsCount,
      savesCount: savesCount ?? this.savesCount,
      sharesCount: sharesCount ?? this.sharesCount,
      resharesCount: resharesCount ?? this.resharesCount,
      isLiked: isLiked ?? this.isLiked,
      isSaved: isSaved ?? this.isSaved,
      isReshared: isReshared ?? this.isReshared,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class PostListResponse {
  final List<PostModel> posts;
  final int total;
  final int limit;
  final int offset;

  const PostListResponse({
    required this.posts,
    required this.total,
    this.limit = 20,
    this.offset = 0,
  });

  factory PostListResponse.fromJson(dynamic data) {
    if (data is List) {
      final posts = data
          .whereType<Map<String, dynamic>>()
          .map(PostModel.fromJson)
          .toList();
      return PostListResponse(posts: posts, total: posts.length);
    }
    if (data is Map<String, dynamic>) {
      final rawList = (data['posts'] ?? data['items'] ?? const []) as List<dynamic>;
      final posts = rawList
          .whereType<Map<String, dynamic>>()
          .map(PostModel.fromJson)
          .toList();
      return PostListResponse(
        posts: posts,
        total: (data['total'] as num?)?.toInt() ?? posts.length,
        limit: (data['limit'] as num?)?.toInt() ?? 20,
        offset: (data['offset'] as num?)?.toInt() ?? 0,
      );
    }
    return const PostListResponse(posts: [], total: 0);
  }
}
