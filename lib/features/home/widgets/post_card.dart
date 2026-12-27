import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../components/brutal_widgets.dart';
import '../../../core/theme/app_theme.dart';
import '../model/post_model.dart';
import '../providers/home_provider.dart';
import 'comments_sheet.dart';

/// Deterministic accent color for an author avatar based on username/id.
Color authorAvatarColor(String seed) {
  const palette = [
    AppTheme.primaryColor,
    AppTheme.accentColor,
    AppTheme.successColor,
    Color(0xFF6B3FA0),
    Color(0xFF0E7490),
    Color(0xFFB45309),
  ];
  if (seed.isEmpty) return AppTheme.primaryColor;
  final hash = seed.codeUnits.fold<int>(0, (acc, code) => acc + code);
  return palette[hash % palette.length];
}

class PostAuthorAvatar extends StatelessWidget {
  final PostAuthorModel author;
  final double size;

  const PostAuthorAvatar({
    super.key,
    required this.author,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = authorAvatarColor(author.username.isNotEmpty ? author.username : author.userId);
    final url = author.resolvedAvatarUrl;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusButton),
        border: Border.all(color: AppTheme.borderColor, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: url.isNotEmpty
          ? Image.network(
              url,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Center(
                child: Text(
                  author.initials,
                  style: TextStyle(
                    color: AppTheme.whiteColor,
                    fontWeight: FontWeight.w800,
                    fontSize: size * 0.34,
                  ),
                ),
              ),
            )
          : Center(
              child: Text(
                author.initials,
                style: TextStyle(
                  color: AppTheme.whiteColor,
                  fontWeight: FontWeight.w800,
                  fontSize: size * 0.34,
                ),
              ),
            ),
    );
  }
}

class PostMediaView extends StatelessWidget {
  final String imageUrl;
  final double maxHeight;
  final bool expandable;

  const PostMediaView({
    super.key,
    required this.imageUrl,
    this.maxHeight = 280,
    this.expandable = true,
  });

  void _openLightbox(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black87,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        shape: const RoundedRectangleBorder(),
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            InteractiveViewer(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppTheme.radiusCard),
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => _brokenPlaceholder(),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: IconButton.filled(
                style: IconButton.styleFrom(
                  backgroundColor: AppTheme.surfaceColor,
                  foregroundColor: AppTheme.foregroundColor,
                  side: const BorderSide(color: AppTheme.borderColor, width: 2),
                ),
                onPressed: () => Navigator.pop(ctx),
                icon: const Icon(Icons.close),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _brokenPlaceholder() {
    return Container(
      height: 140,
      width: double.infinity,
      color: AppTheme.softColor,
      alignment: Alignment.center,
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.broken_image_outlined, size: 32, color: AppTheme.textSecondary),
          SizedBox(height: 6),
          Text(
            'Image could not be loaded',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = Container(
      width: double.infinity,
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: BoxDecoration(
        color: AppTheme.softColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        border: Border.all(color: AppTheme.borderColor, width: AppTheme.borderWidth),
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.network(
        imageUrl,
        fit: BoxFit.cover,
        width: double.infinity,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return Container(
            height: 160,
            color: AppTheme.softColor,
            alignment: Alignment.center,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              value: progress.expectedTotalBytes != null
                  ? progress.cumulativeBytesLoaded / progress.expectedTotalBytes!
                  : null,
            ),
          );
        },
        errorBuilder: (_, _, _) => _brokenPlaceholder(),
      ),
    );

    if (!expandable) return media;
    return GestureDetector(
      onTap: () => _openLightbox(context),
      child: media,
    );
  }
}

/// Shows the reshare confirmation/commentary sheet or undoes an existing reshare.
Future<void> showReshareSheet(
  BuildContext context,
  WidgetRef ref,
  PostModel post,
) async {
  final target = post.isReshare && post.originalPost != null
      ? post.originalPost!
      : post;

  if (target.isReshared) {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove reshare?'),
        content: const Text(
          'This will undo your reshare of this post from the feed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: AppTheme.errorColor),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      final err =
          await ref.read(homeFeedProvider.notifier).undoReshare(target.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(err ?? 'Reshare removed')),
        );
      }
    }
    return;
  }

  final noteController = TextEditingController();
  bool submitting = false;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetCtx) {
      return StatefulBuilder(
        builder: (ctx, setSheetState) {
          return Padding(
            padding: EdgeInsets.fromLTRB(
              18,
              14,
              18,
              MediaQuery.of(sheetCtx).viewInsets.bottom + 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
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
                const SizedBox(height: 14),
                const Text(
                  'Reshare Post',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  post.isReshare
                      ? 'Resharing links directly to @${target.authorUsername}\'s original post.'
                      : 'Add optional thoughts about @${target.authorUsername}\'s post.',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: noteController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText: 'Add a note (optional)...',
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.backgroundColor,
                    borderRadius: BorderRadius.circular(AppTheme.radiusInput),
                    border: Border.all(color: AppTheme.borderColor, width: 1.5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${target.authorName} (@${target.authorUsername})',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      if (target.title.isNotEmpty)
                        Text(
                          target.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      Text(
                        target.content,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: submitting
                      ? null
                      : () async {
                          setSheetState(() => submitting = true);
                          final (_, err) = await ref
                              .read(homeFeedProvider.notifier)
                              .resharePost(
                                target.id,
                                content: noteController.text,
                              );
                          if (sheetCtx.mounted) {
                            Navigator.pop(sheetCtx);
                          }
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(err ?? 'Post reshared!'),
                              ),
                            );
                          }
                        },
                  icon: const Icon(Icons.repeat_rounded, size: 18),
                  label: Text(submitting ? 'Resharing...' : 'Reshare Now'),
                ),
              ],
            ),
          );
        },
      );
    },
  );
  noteController.dispose();
}

class PostCard extends ConsumerWidget {
  final PostModel post;
  final bool isDetailView;
  final ValueChanged<String>? onTagTap;
  final VoidCallback? onDeleted;
  final VoidCallback? onCommentTap;

  const PostCard({
    super.key,
    required this.post,
    this.isDetailView = false,
    this.onTagTap,
    this.onDeleted,
    this.onCommentTap,
  });

  Future<void> _handleShare(BuildContext context, WidgetRef ref) async {
    final (result, err) =
        await ref.read(homeFeedProvider.notifier).sharePost(post.id);
    if (!context.mounted) return;
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    if (result != null && result.shareUrl.isNotEmpty) {
      await Clipboard.setData(ClipboardData(text: result.shareUrl));
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Share link copied to clipboard')),
      );
    }
  }

  Future<void> _handleDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete post?'),
        content: const Text(
          'This action cannot be undone. Any reshares will show that the original post was deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: AppTheme.errorColor),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final err = await ref.read(homeFeedProvider.notifier).deletePost(post.id);
    if (!context.mounted) return;
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Post deleted')),
    );
    onDeleted?.call();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentAuthor = ref.watch(currentPostAuthorProvider);
    final isOwner = post.authorId == currentAuthor.userId ||
        (post.authorUsername.isNotEmpty &&
            post.authorUsername.toLowerCase() ==
                currentAuthor.username.toLowerCase());

    final cardContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (post.isReshare) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                const Icon(
                  Icons.repeat_rounded,
                  size: 14,
                  color: AppTheme.successColor,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'Reshared by @${post.authorUsername.isNotEmpty ? post.authorUsername : post.authorName}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.successColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],

        // Header
        Row(
          children: [
            GestureDetector(
              onTap: post.authorUsername.isNotEmpty
                  ? () => context.push('/profile/${post.authorUsername}')
                  : null,
              child: PostAuthorAvatar(author: post.author),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: GestureDetector(
                onTap: post.authorUsername.isNotEmpty
                    ? () => context.push('/profile/${post.authorUsername}')
                    : null,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            post.authorName,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14.5,
                            ),
                          ),
                        ),
                        if (post.isReshare) ...[
                          const SizedBox(width: 6),
                          const BrutalBadge(
                            label: 'RESHARE',
                            backgroundColor: AppTheme.successSoft,
                            foregroundColor: AppTheme.successColor,
                          ),
                        ],
                      ],
                    ),
                    Text(
                      '@${post.authorUsername.isNotEmpty ? post.authorUsername : "dev"} • ${post.timeAgo}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            PopupMenuButton<String>(
              icon: const Icon(
                Icons.more_horiz_rounded,
                color: AppTheme.foregroundColor,
                size: 20,
              ),
              color: AppTheme.surfaceColor,
              onSelected: (value) {
                switch (value) {
                  case 'view':
                    context.push('/posts/${post.id}');
                    break;
                  case 'edit':
                    context.push('/edit-post', extra: post);
                    break;
                  case 'delete':
                    _handleDelete(context, ref);
                    break;
                  case 'share':
                    _handleShare(context, ref);
                    break;
                }
              },
              itemBuilder: (_) => [
                if (!isDetailView)
                  const PopupMenuItem(
                    value: 'view',
                    child: ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.open_in_new_rounded, size: 18),
                      title: Text('View full post'),
                    ),
                  ),
                const PopupMenuItem(
                  value: 'share',
                  child: ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.link_rounded, size: 18),
                    title: Text('Copy share link'),
                  ),
                ),
                if (isOwner && !post.isReshare)
                  const PopupMenuItem(
                    value: 'edit',
                    child: ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.edit_outlined, size: 18),
                      title: Text('Edit post'),
                    ),
                  ),
                if (isOwner)
                  const PopupMenuItem(
                    value: 'delete',
                    child: ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        Icons.delete_outline_rounded,
                        size: 18,
                        color: AppTheme.errorColor,
                      ),
                      title: Text(
                        'Delete post',
                        style: TextStyle(color: AppTheme.errorColor),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),

        // Blog Title
        if (post.title.trim().isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(
            post.title,
            style: TextStyle(
              fontSize: isDetailView ? 20 : 16.5,
              fontWeight: FontWeight.w800,
              height: 1.25,
              letterSpacing: -0.2,
            ),
          ),
        ],

        // Body Content
        if (post.content.trim().isNotEmpty) ...[
          SizedBox(height: post.title.trim().isNotEmpty ? 6 : 10),
          Text(
            post.content,
            maxLines: isDetailView ? null : 6,
            overflow: isDetailView ? TextOverflow.visible : TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 14, height: 1.48),
          ),
        ],

        // Tags
        if (post.tags.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: post.tags
                .map(
                  (tag) => InkWell(
                    onTap: onTagTap != null ? () => onTagTap!(tag) : null,
                    borderRadius: BorderRadius.circular(AppTheme.radiusBadge),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.softColor,
                        borderRadius: BorderRadius.circular(AppTheme.radiusBadge),
                        border: Border.all(
                          color: AppTheme.borderColor,
                          width: 1,
                        ),
                      ),
                      child: Text(
                        '#$tag',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],

        // Single Media Attachment
        if (post.hasMedia) ...[
          const SizedBox(height: 12),
          PostMediaView(
            imageUrl: post.displayMediaUrl,
            maxHeight: isDetailView ? 380 : 250,
          ),
        ],

        // Reshared Original Post Preview (or deleted original placeholder)
        if (post.isReshare) ...[
          const SizedBox(height: 12),
          if (post.originalPost != null)
            _QuotedOriginalCard(
              original: post.originalPost!,
              onTap: () => context.push('/posts/${post.originalPost!.id}'),
            )
          else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.backgroundColor,
                borderRadius: BorderRadius.circular(AppTheme.radiusInput),
                border: Border.all(color: AppTheme.borderColor, width: 1.5),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.delete_outline_rounded,
                    size: 16,
                    color: AppTheme.textSecondary,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Original post was deleted.',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],

        const Divider(height: 22),

        // Engagement Bar
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _EngagementButton(
              icon: post.isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              label: '${post.likesCount}',
              active: post.isLiked,
              activeColor: AppTheme.errorColor,
              onTap: () async {
                final err = await ref
                    .read(homeFeedProvider.notifier)
                    .toggleLike(post.id);
                if (err != null && context.mounted) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(err)));
                }
              },
            ),
            _EngagementButton(
              icon: Icons.chat_bubble_outline_rounded,
              label: '${post.commentsCount}',
              onTap: () {
                if (onCommentTap != null) {
                  onCommentTap!();
                  return;
                }
                if (isDetailView) {
                  return;
                }
                showPostCommentsSheet(context, post);
              },
            ),
            _EngagementButton(
              icon: Icons.repeat_rounded,
              label: '${post.resharesCount}',
              active: post.isReshared,
              activeColor: AppTheme.successColor,
              onTap: () => showReshareSheet(context, ref, post),
            ),
            _EngagementButton(
              icon: Icons.share_outlined,
              label: post.sharesCount > 0 ? '${post.sharesCount}' : 'Share',
              onTap: () => _handleShare(context, ref),
            ),
            _EngagementButton(
              icon: post.isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              label: post.savesCount > 0 ? '${post.savesCount}' : '',
              active: post.isSaved,
              activeColor: AppTheme.primaryColor,
              onTap: () async {
                final err = await ref
                    .read(homeFeedProvider.notifier)
                    .toggleSave(post.id);
                if (err != null && context.mounted) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(err)));
                }
              },
            ),
          ],
        ),
      ],
    );

    if (isDetailView) {
      return BrutalCard(
        shadow: AppTheme.shadow,
        padding: const EdgeInsets.all(16),
        child: cardContent,
      );
    }

    return BrutalCard(
      shadow: AppTheme.shadow,
      padding: const EdgeInsets.all(14),
      onTap: () => context.push('/posts/${post.id}'),
      child: cardContent,
    );
  }
}

class _QuotedOriginalCard extends StatelessWidget {
  final PostModel original;
  final VoidCallback onTap;

  const _QuotedOriginalCard({
    required this.original,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.radiusInput),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.backgroundColor,
          borderRadius: BorderRadius.circular(AppTheme.radiusInput),
          border: Border.all(color: AppTheme.borderColor, width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                PostAuthorAvatar(author: original.author, size: 24),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${original.authorName} • @${original.authorUsername}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(
                  original.timeAgo,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
            if (original.title.trim().isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                original.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
            if (original.content.trim().isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                original.content,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13, height: 1.4),
              ),
            ],
            if (original.hasMedia) ...[
              const SizedBox(height: 8),
              PostMediaView(
                imageUrl: original.displayMediaUrl,
                maxHeight: 150,
                expandable: false,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _EngagementButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final Color activeColor;
  final VoidCallback onTap;

  const _EngagementButton({
    required this.icon,
    required this.label,
    this.active = false,
    this.activeColor = AppTheme.primaryColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? activeColor : AppTheme.foregroundColor;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.radiusBadge),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: color),
            if (label.isNotEmpty) ...[
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
