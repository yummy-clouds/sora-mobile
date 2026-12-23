import 'package:flutter/material.dart';

enum PostType { basic, media, code, poll, project }

enum MediaKind { image, video, link, code }

class MediaItem {
  final String id;
  final MediaKind kind;
  final String title;
  final String subtitle;
  final String? codeSnippet;
  final String? language;
  final List<Color> gradientColors;
  final IconData icon;

  const MediaItem({
    required this.id,
    required this.kind,
    required this.title,
    this.subtitle = '',
    this.codeSnippet,
    this.language,
    this.gradientColors = const [Color(0xFF4F46E5), Color(0xFF06B6D4)],
    this.icon = Icons.image_outlined,
  });
}

class PollOption {
  final String id;
  final String label;
  final int votes;

  const PollOption({
    required this.id,
    required this.label,
    required this.votes,
  });

  PollOption copyWith({int? votes}) {
    return PollOption(
      id: id,
      label: label,
      votes: votes ?? this.votes,
    );
  }
}

class CommentModel {
  final String id;
  final String authorName;
  final String username;
  final String text;
  final String timeAgo;

  const CommentModel({
    required this.id,
    required this.authorName,
    required this.username,
    required this.text,
    required this.timeAgo,
  });
}

class PostModel {
  final String id;
  final String authorName;
  final String authorUsername;
  final String authorRole;
  final String avatarInitials;
  final Color avatarColor;
  final String timeAgo;
  final String content;
  final PostType type;
  final bool isAdvanced;
  final List<MediaItem> mediaItems;
  final List<String> tags;
  final List<PollOption> pollOptions;
  final int? selectedPollIndex;
  final String? projectName;
  final String? projectFramework;
  final String? projectUrl;
  final String visibility;
  final int likesCount;
  final int commentsCount;
  final int repostsCount;
  final bool isLiked;
  final bool isBookmarked;
  final bool isReposted;
  final List<CommentModel> comments;

  const PostModel({
    required this.id,
    required this.authorName,
    required this.authorUsername,
    required this.authorRole,
    required this.avatarInitials,
    required this.avatarColor,
    required this.timeAgo,
    required this.content,
    required this.type,
    required this.isAdvanced,
    this.mediaItems = const [],
    this.tags = const [],
    this.pollOptions = const [],
    this.selectedPollIndex,
    this.projectName,
    this.projectFramework,
    this.projectUrl,
    this.visibility = 'Public',
    this.likesCount = 0,
    this.commentsCount = 0,
    this.repostsCount = 0,
    this.isLiked = false,
    this.isBookmarked = false,
    this.isReposted = false,
    this.comments = const [],
  });

  int get totalPollVotes =>
      pollOptions.fold<int>(0, (sum, option) => sum + option.votes);

  PostModel copyWith({
    int? likesCount,
    int? commentsCount,
    int? repostsCount,
    bool? isLiked,
    bool? isBookmarked,
    bool? isReposted,
    List<PollOption>? pollOptions,
    int? selectedPollIndex,
    List<CommentModel>? comments,
  }) {
    return PostModel(
      id: id,
      authorName: authorName,
      authorUsername: authorUsername,
      authorRole: authorRole,
      avatarInitials: avatarInitials,
      avatarColor: avatarColor,
      timeAgo: timeAgo,
      content: content,
      type: type,
      isAdvanced: isAdvanced,
      mediaItems: mediaItems,
      tags: tags,
      pollOptions: pollOptions ?? this.pollOptions,
      selectedPollIndex: selectedPollIndex ?? this.selectedPollIndex,
      projectName: projectName,
      projectFramework: projectFramework,
      projectUrl: projectUrl,
      visibility: visibility,
      likesCount: likesCount ?? this.likesCount,
      commentsCount: commentsCount ?? this.commentsCount,
      repostsCount: repostsCount ?? this.repostsCount,
      isLiked: isLiked ?? this.isLiked,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      isReposted: isReposted ?? this.isReposted,
      comments: comments ?? this.comments,
    );
  }
}
