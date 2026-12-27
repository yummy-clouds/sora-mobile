import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../model/post_model.dart';
import '../providers/home_provider.dart';
import 'post_card.dart';

/// Opens a draggable bottom sheet showing comments and strictly 1-level-deep replies.
Future<void> showPostCommentsSheet(BuildContext context, PostModel post) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _PostCommentsSheetBody(postId: post.id),
  );
}

class _PostCommentsSheetBody extends ConsumerStatefulWidget {
  final String postId;

  const _PostCommentsSheetBody({required this.postId});

  @override
  ConsumerState<_PostCommentsSheetBody> createState() =>
      _PostCommentsSheetBodyState();
}

class _PostCommentsSheetBodyState
    extends ConsumerState<_PostCommentsSheetBody> {
  final _inputController = TextEditingController();
  final _focusNode = FocusNode();
  PostCommentModel? _replyingTo;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(homeFeedProvider.notifier).fetchComments(widget.postId),
    );
  }

  @override
  void dispose() {
    _inputController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _startReply(PostCommentModel parent) {
    setState(() => _replyingTo = parent);
    _focusNode.requestFocus();
  }

  Future<void> _submit() async {
    final text = _inputController.text.trim();
    if (text.isEmpty || _submitting) return;
    setState(() => _submitting = true);

    final notifier = ref.read(homeFeedProvider.notifier);
    final err = _replyingTo != null
        ? await notifier.addReply(widget.postId, _replyingTo!.id, text)
        : await notifier.addComment(widget.postId, text);

    if (!mounted) return;
    setState(() => _submitting = false);

    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }

    _inputController.clear();
    setState(() => _replyingTo = null);
  }

  @override
  Widget build(BuildContext context) {
    final feed = ref.watch(homeFeedProvider);
    final comments = feed.commentsByPost[widget.postId] ?? const [];
    final isLoading = feed.loadingCommentsFor.contains(widget.postId);
    final total = PostCommentModel.totalCount(comments);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: DraggableScrollableSheet(
        initialChildSize: 0.65,
        minChildSize: 0.4,
        maxChildSize: 0.92,
        expand: false,
        builder: (_, scrollController) {
          return Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: AppTheme.foregroundColor,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Comments ($total)',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              const Divider(),
              Expanded(
                child: isLoading && comments.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : comments.isEmpty
                        ? const Center(
                            child: Text(
                              'No comments yet. Start the discussion!',
                              style: TextStyle(
                                color: AppTheme.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          )
                        : ListView.separated(
                            controller: scrollController,
                            padding: const EdgeInsets.all(16),
                            itemCount: comments.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 14),
                            itemBuilder: (_, index) => PostCommentTile(
                              postId: widget.postId,
                              comment: comments[index],
                              onReply: _startReply,
                            ),
                          ),
              ),
              const Divider(),
              if (_replyingTo != null)
                Container(
                  color: AppTheme.secondarySoft,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  child: Row(
                    children: [
                      const Icon(Icons.reply_rounded, size: 16),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Replying to @${_replyingTo!.author.username.isNotEmpty ? _replyingTo!.author.username : _replyingTo!.author.displayName}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () => setState(() => _replyingTo = null),
                        child: const Icon(Icons.close_rounded, size: 18),
                      ),
                    ],
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _inputController,
                        focusNode: _focusNode,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _submit(),
                        decoration: InputDecoration(
                          hintText: _replyingTo != null
                              ? 'Write a reply...'
                              : 'Write a comment...',
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor,
                        borderRadius:
                            BorderRadius.circular(AppTheme.radiusButton),
                        border:
                            Border.all(color: AppTheme.borderColor, width: 2),
                      ),
                      child: IconButton(
                        color: AppTheme.whiteColor,
                        onPressed: _submitting ? null : _submit,
                        icon: _submitting
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppTheme.whiteColor,
                                ),
                              )
                            : const Icon(Icons.send_rounded, size: 18),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Renders a top-level comment along with its 1-level-deep replies.
/// Replies never show a "Reply" button to match the backend's depth rule.
class PostCommentTile extends ConsumerWidget {
  final String postId;
  final PostCommentModel comment;
  final ValueChanged<PostCommentModel> onReply;

  const PostCommentTile({
    super.key,
    required this.postId,
    required this.comment,
    required this.onReply,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SingleCommentRow(
          postId: postId,
          comment: comment,
          isReply: false,
          onReply: () => onReply(comment),
        ),
        if (comment.replies.isNotEmpty) ...[
          const SizedBox(height: 8),
          Container(
            margin: const EdgeInsets.only(left: 18),
            padding: const EdgeInsets.only(left: 12),
            decoration: const BoxDecoration(
              border: Border(
                left: BorderSide(color: AppTheme.borderColor, width: 2),
              ),
            ),
            child: Column(
              children: comment.replies
                  .map(
                    (reply) => Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: _SingleCommentRow(
                        postId: postId,
                        comment: reply,
                        isReply: true,
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ],
    );
  }
}

class _SingleCommentRow extends ConsumerWidget {
  final String postId;
  final PostCommentModel comment;
  final bool isReply;
  final VoidCallback? onReply;

  const _SingleCommentRow({
    required this.postId,
    required this.comment,
    required this.isReply,
    this.onReply,
  });

  Future<void> _editComment(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController(text: comment.content);
    final updated = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isReply ? 'Edit reply' : 'Edit comment'),
        content: TextField(
          controller: controller,
          maxLines: 4,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Update text...'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (updated == null || updated.isEmpty) return;
    final err = await ref
        .read(homeFeedProvider.notifier)
        .updateComment(postId, comment.id, updated);
    if (err != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
    }
  }

  Future<void> _deleteComment(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isReply ? 'Delete reply?' : 'Delete comment?'),
        content: Text(
          isReply
              ? 'This reply will be permanently removed.'
              : 'This comment and all of its replies will be deleted.',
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
    final err = await ref
        .read(homeFeedProvider.notifier)
        .deleteComment(postId, comment.id);
    if (err != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentAuthor = ref.watch(currentPostAuthorProvider);
    final isOwner = comment.authorId == currentAuthor.userId ||
        (comment.author.username.isNotEmpty &&
            comment.author.username.toLowerCase() ==
                currentAuthor.username.toLowerCase());

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PostAuthorAvatar(author: comment.author, size: isReply ? 28 : 34),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isReply ? AppTheme.backgroundColor : AppTheme.whiteColor,
              borderRadius: BorderRadius.circular(AppTheme.radiusInput),
              border: Border.all(color: AppTheme.borderColor, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        comment.author.displayName,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      comment.timeAgo,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const Spacer(),
                    if (isOwner)
                      SizedBox(
                        width: 24,
                        height: 24,
                        child: PopupMenuButton<String>(
                          padding: EdgeInsets.zero,
                          icon: const Icon(Icons.more_vert, size: 15),
                          onSelected: (value) {
                            if (value == 'edit') {
                              _editComment(context, ref);
                            } else if (value == 'delete') {
                              _deleteComment(context, ref);
                            }
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(value: 'edit', child: Text('Edit')),
                            PopupMenuItem(
                              value: 'delete',
                              child: Text(
                                'Delete',
                                style: TextStyle(color: AppTheme.errorColor),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  comment.content,
                  style: const TextStyle(fontSize: 13, height: 1.4),
                ),
                // Strictly 1-level-deep: only top-level comments show Reply
                if (!isReply && onReply != null) ...[
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: onReply,
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.reply_rounded,
                            size: 14,
                            color: AppTheme.primaryColor,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Reply',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
