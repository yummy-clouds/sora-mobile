import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../model/post_model.dart';
import '../providers/home_provider.dart';
import '../widgets/comments_sheet.dart';
import '../widgets/post_card.dart';

class PostDetailScreen extends ConsumerStatefulWidget {
  final String postId;

  const PostDetailScreen({super.key, required this.postId});

  @override
  ConsumerState<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends ConsumerState<PostDetailScreen> {
  final _commentController = TextEditingController();
  final _focusNode = FocusNode();
  PostModel? _fetchedPost;
  bool _loadingPost = true;
  bool _submitting = false;
  PostCommentModel? _replyingTo;

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  @override
  void dispose() {
    _commentController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final notifier = ref.read(homeFeedProvider.notifier);
    final results = await Future.wait([
      notifier.getPost(widget.postId),
      notifier.fetchComments(widget.postId),
    ]);
    if (!mounted) return;
    setState(() {
      _fetchedPost = results[0] as PostModel?;
      _loadingPost = false;
    });
  }

  PostModel? _resolvePost(HomeFeedState feed) {
    for (final p in feed.posts) {
      if (p.id == widget.postId) return p;
      if (p.originalPost?.id == widget.postId) return p.originalPost;
    }
    for (final p in feed.savedPosts) {
      if (p.id == widget.postId) return p;
      if (p.originalPost?.id == widget.postId) return p.originalPost;
    }
    return _fetchedPost;
  }

  void _startReply(PostCommentModel parent) {
    setState(() => _replyingTo = parent);
    _focusNode.requestFocus();
  }

  Future<void> _submitComment() async {
    final text = _commentController.text.trim();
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

    _commentController.clear();
    setState(() => _replyingTo = null);
  }

  @override
  Widget build(BuildContext context) {
    final feed = ref.watch(homeFeedProvider);
    final post = _resolvePost(feed);
    final comments = feed.commentsByPost[widget.postId] ?? const [];
    final loadingComments = feed.loadingCommentsFor.contains(widget.postId);
    final totalComments = PostCommentModel.totalCount(comments);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Post'),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(2),
          child: ColoredBox(
            color: AppTheme.borderColor,
            child: SizedBox(width: double.infinity, height: 2),
          ),
        ),
      ),
      body: _loadingPost && post == null
          ? const Center(child: CircularProgressIndicator())
          : post == null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.article_outlined,
                          size: 48,
                          color: AppTheme.textSecondary,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Post not found or was deleted.',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: () => context.pop(),
                          child: const Text('Go Back'),
                        ),
                      ],
                    ),
                  ),
                )
              : Column(
                  children: [
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: _load,
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                          children: [
                            PostCard(
                              post: post,
                              isDetailView: true,
                              onCommentTap: () => _focusNode.requestFocus(),
                              onTagTap: (tag) {
                                ref
                                    .read(homeFeedProvider.notifier)
                                    .applyTagFilter(tag);
                                context.go('/home');
                              },
                              onDeleted: () {
                                if (context.mounted) context.pop();
                              },
                            ),
                            const SizedBox(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Comments ($totalComments)',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const Text(
                                  '1-level replies',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            if (loadingComments && comments.isEmpty)
                              const Padding(
                                padding: EdgeInsets.all(24),
                                child:
                                    Center(child: CircularProgressIndicator()),
                              )
                            else if (comments.isEmpty)
                              Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: AppTheme.surfaceColor,
                                  borderRadius: BorderRadius.circular(
                                    AppTheme.radiusCard,
                                  ),
                                  border: Border.all(
                                    color: AppTheme.borderColor,
                                    width: 1.5,
                                  ),
                                ),
                                child: const Text(
                                  'No comments yet. Share your thoughts below!',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              )
                            else
                              for (var i = 0; i < comments.length; i++) ...[
                                PostCommentTile(
                                  postId: widget.postId,
                                  comment: comments[i],
                                  onReply: _startReply,
                                ),
                                if (i < comments.length - 1)
                                  const SizedBox(height: 12),
                              ],
                          ],
                        ),
                      ),
                    ),
                    const Divider(),
                    if (_replyingTo != null)
                      Container(
                        color: AppTheme.secondarySoft,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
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
                    SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _commentController,
                                focusNode: _focusNode,
                                textInputAction: TextInputAction.send,
                                onSubmitted: (_) => _submitComment(),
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
                                borderRadius: BorderRadius.circular(
                                  AppTheme.radiusButton,
                                ),
                                border: Border.all(
                                  color: AppTheme.borderColor,
                                  width: 2,
                                ),
                              ),
                              child: IconButton(
                                color: AppTheme.whiteColor,
                                onPressed: _submitting ? null : _submitComment,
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
                    ),
                  ],
                ),
    );
  }
}
