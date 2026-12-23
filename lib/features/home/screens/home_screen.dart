import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../components/brutal_widgets.dart';
import '../../../core/theme/app_theme.dart';
import '../model/post_model.dart';
import '../providers/home_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static const List<String> _filters = [
    'All',
    'Basic',
    'Media',
    'Code',
    'Polls',
    'Projects',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final posts = ref.watch(filteredHomeFeedProvider);
    final activeFilter = ref.watch(homeFilterProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _QuickComposerCard(
                    onTapBasic: () => context.push('/create-post?mode=basic'),
                    onTapAdvanced: () => context.push('/create-post?mode=advanced'),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 36,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _filters.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final label = _filters[index];
                        final selected = activeFilter == label;
                        return ChoiceChip(
                          label: Text(label),
                          selected: selected,
                          showCheckmark: false,
                          onSelected: (_) =>
                              ref.read(homeFilterProvider.notifier).state = label,
                          selectedColor: AppTheme.primaryColor,
                          backgroundColor: AppTheme.surfaceColor,
                          side: const BorderSide(
                            color: AppTheme.borderColor,
                            width: 1.5,
                          ),
                          labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: selected
                                ? AppTheme.whiteColor
                                : AppTheme.foregroundColor,
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (posts.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Text(
                  'No posts match this filter yet.',
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
              sliver: SliverList.separated(
                itemCount: posts.length,
                separatorBuilder: (_, _) => const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  return _PostCard(post: posts[index]);
                },
              ),
            ),
        ],
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTheme.radiusButton),
          boxShadow: AppTheme.shadowSm,
        ),
        child: FloatingActionButton.extended(
          onPressed: () => context.push('/create-post?mode=advanced'),
          icon: const Icon(Icons.edit_square),
          label: const Text('New Post'),
        ),
      ),
    );
  }
}

class _QuickComposerCard extends StatelessWidget {
  final VoidCallback onTapBasic;
  final VoidCallback onTapAdvanced;

  const _QuickComposerCard({
    required this.onTapBasic,
    required this.onTapAdvanced,
  });

  @override
  Widget build(BuildContext context) {
    return BrutalCard(
      shadow: AppTheme.shadow,
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          InkWell(
            onTap: onTapBasic,
            borderRadius: BorderRadius.circular(AppTheme.radiusInput),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor,
                    borderRadius: BorderRadius.circular(AppTheme.radiusButton),
                    border: Border.all(color: AppTheme.borderColor, width: 2),
                  ),
                  child: const Text(
                    'AR',
                    style: TextStyle(
                      color: AppTheme.whiteColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.whiteColor,
                      borderRadius: BorderRadius.circular(AppTheme.radiusInput),
                      border: Border.all(
                        color: AppTheme.borderColor,
                        width: 1.5,
                      ),
                    ),
                    child: const Text(
                      'Share an update, code snippet, or deploy...',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppTheme.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 22),
          Wrap(
            alignment: WrapAlignment.spaceAround,
            spacing: 8,
            runSpacing: 6,
            children: [
              _ComposerAction(
                icon: Icons.photo_outlined,
                label: 'Single',
                color: AppTheme.successColor,
                onTap: onTapBasic,
              ),
              _ComposerAction(
                icon: Icons.collections_outlined,
                label: 'Carousel',
                color: AppTheme.primaryColor,
                onTap: onTapAdvanced,
              ),
              _ComposerAction(
                icon: Icons.code_rounded,
                label: 'Snippet',
                color: AppTheme.foregroundColor,
                onTap: onTapAdvanced,
              ),
              _ComposerAction(
                icon: Icons.poll_outlined,
                label: 'Poll',
                color: AppTheme.warningColor,
                onTap: onTapAdvanced,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ComposerAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ComposerAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.radiusBadge),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: AppTheme.softColor,
          borderRadius: BorderRadius.circular(AppTheme.radiusBadge),
          border: Border.all(color: AppTheme.borderColor, width: 1.25),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: AppTheme.foregroundColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PostCard extends ConsumerStatefulWidget {
  final PostModel post;

  const _PostCard({required this.post});

  @override
  ConsumerState<_PostCard> createState() => _PostCardState();
}

class _PostCardState extends ConsumerState<_PostCard> {
  int _carouselIndex = 0;

  void _openCommentsSheet(BuildContext context, PostModel post) {
    final controller = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetCtx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetCtx).viewInsets.bottom,
          ),
          child: Consumer(
            builder: (context, sheetRef, _) {
              final latestPost = sheetRef
                  .watch(homeFeedProvider)
                  .firstWhere((p) => p.id == post.id, orElse: () => post);
              return DraggableScrollableSheet(
                initialChildSize: 0.55,
                minChildSize: 0.35,
                maxChildSize: 0.85,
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
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Comments (${latestPost.comments.length})',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            IconButton(
                              onPressed: () => Navigator.pop(sheetCtx),
                              icon: const Icon(Icons.close),
                            ),
                          ],
                        ),
                      ),
                      const Divider(),
                      Expanded(
                        child: latestPost.comments.isEmpty
                            ? const Center(
                                child: Text(
                                  'Be the first to comment!',
                                  style: TextStyle(color: AppTheme.textSecondary),
                                ),
                              )
                            : ListView.separated(
                                controller: scrollController,
                                padding: const EdgeInsets.all(16),
                                itemCount: latestPost.comments.length,
                                separatorBuilder: (_, _) => const SizedBox(height: 12),
                                itemBuilder: (_, i) {
                                  final c = latestPost.comments[i];
                                  return Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 32,
                                        height: 32,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: AppTheme.secondaryColor,
                                          borderRadius:
                                              BorderRadius.circular(AppTheme.radiusBadge),
                                          border: Border.all(
                                            color: AppTheme.borderColor,
                                            width: 1.5,
                                          ),
                                        ),
                                        child: Text(
                                          c.authorName[0].toUpperCase(),
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w800,
                                            color: AppTheme.foregroundColor,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Container(
                                          padding: const EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                            color: AppTheme.whiteColor,
                                            borderRadius:
                                                BorderRadius.circular(AppTheme.radiusInput),
                                            border: Border.all(
                                              color: AppTheme.borderColor,
                                              width: 1.5,
                                            ),
                                          ),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Flexible(
                                                    child: Text(
                                                      c.authorName,
                                                      overflow: TextOverflow.ellipsis,
                                                      style: const TextStyle(
                                                        fontSize: 13,
                                                        fontWeight: FontWeight.w800,
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 6),
                                                  Text(
                                                    c.timeAgo,
                                                    style: const TextStyle(
                                                      fontSize: 11,
                                                      color: AppTheme.textSecondary,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 4),
                                              Text(c.text, style: const TextStyle(fontSize: 13)),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                      ),
                      const Divider(),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: controller,
                                decoration: const InputDecoration(
                                  hintText: 'Write a comment...',
                                  contentPadding: EdgeInsets.symmetric(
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
                                border: Border.all(
                                  color: AppTheme.borderColor,
                                  width: 2,
                                ),
                              ),
                              child: IconButton(
                                color: AppTheme.whiteColor,
                                onPressed: () {
                                  sheetRef
                                      .read(homeFeedProvider.notifier)
                                      .addComment(post.id, controller.text);
                                  controller.clear();
                                },
                                icon: const Icon(Icons.send_rounded, size: 18),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.post;
    final visualMedia =
        post.mediaItems.where((m) => m.kind != MediaKind.code).toList();
    final codeMedia =
        post.mediaItems.where((m) => m.kind == MediaKind.code).toList();

    return BrutalCard(
      shadow: AppTheme.shadow,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: post.avatarColor,
                  borderRadius: BorderRadius.circular(AppTheme.radiusButton),
                  border: Border.all(color: AppTheme.borderColor, width: 2),
                ),
                child: Text(
                  post.avatarInitials,
                  style: const TextStyle(
                    color: AppTheme.whiteColor,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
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
                        const SizedBox(width: 6),
                        BrutalBadge(
                          label: post.isAdvanced ? 'ADVANCED' : 'BASIC',
                          backgroundColor: post.isAdvanced
                              ? AppTheme.secondaryColor
                              : AppTheme.softColor,
                          foregroundColor: AppTheme.foregroundColor,
                        ),
                      ],
                    ),
                    Text(
                      '@${post.authorUsername} • ${post.authorRole} • ${post.timeAgo}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () {
                  ref.read(homeFeedProvider.notifier).toggleBookmark(post.id);
                },
                icon: Icon(
                  post.isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                  color: post.isBookmarked
                      ? AppTheme.primaryColor
                      : AppTheme.foregroundColor,
                  size: 20,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Body copy
          Text(
            post.content,
            style: const TextStyle(fontSize: 14, height: 1.45),
          ),

          // Tags
          if (post.tags.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: post.tags
                  .map(
                    (tag) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.softColor,
                        borderRadius: BorderRadius.circular(AppTheme.radiusBadge),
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
                  )
                  .toList(),
            ),
          ],

          // Embedded Project Preview Card
          if (post.projectName != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.secondarySoft,
                borderRadius: BorderRadius.circular(AppTheme.radiusInput),
                border: Border.all(color: AppTheme.borderColor, width: 1.5),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor,
                      borderRadius: BorderRadius.circular(AppTheme.radiusBadge),
                      border: Border.all(color: AppTheme.borderColor, width: 1.5),
                    ),
                    child: const Icon(
                      Icons.rocket_launch_rounded,
                      size: 16,
                      color: AppTheme.whiteColor,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          post.projectName!,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          post.projectUrl ?? '',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontFamily: 'monospace',
                            color: AppTheme.primaryColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  BrutalBadge(
                    label: post.projectFramework ?? 'Static',
                    backgroundColor: AppTheme.whiteColor,
                  ),
                ],
              ),
            ),
          ],

          // Visual Media (single or carousel)
          if (visualMedia.isNotEmpty) ...[
            const SizedBox(height: 12),
            SizedBox(
              height: 168,
              child: Stack(
                children: [
                  PageView.builder(
                    itemCount: visualMedia.length,
                    onPageChanged: (i) => setState(() => _carouselIndex = i),
                    itemBuilder: (context, index) {
                      final m = visualMedia[index];
                      return Container(
                        margin: EdgeInsets.only(
                          right: visualMedia.length > 1 ? 2 : 0,
                        ),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: m.gradientColors,
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(AppTheme.radiusCard),
                          border: Border.all(
                            color: AppTheme.borderColor,
                            width: AppTheme.borderWidth,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(9),
                                  decoration: BoxDecoration(
                                    color: AppTheme.backgroundColor,
                                    borderRadius:
                                        BorderRadius.circular(AppTheme.radiusButton),
                                    border: Border.all(
                                      color: AppTheme.borderColor,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Icon(
                                    m.icon,
                                    color: AppTheme.foregroundColor,
                                    size: 22,
                                  ),
                                ),
                                if (visualMedia.length > 1)
                                  BrutalBadge(
                                    label: '${index + 1}/${visualMedia.length}',
                                    backgroundColor: AppTheme.backgroundColor,
                                  ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  m.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppTheme.whiteColor,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                if (m.subtitle.isNotEmpty) ...[
                                  const SizedBox(height: 3),
                                  Text(
                                    m.subtitle,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: AppTheme.backgroundColor,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  if (visualMedia.length > 1)
                    Positioned(
                      bottom: 10,
                      right: 12,
                      child: Row(
                        children: List.generate(visualMedia.length, (i) {
                          final active = i == _carouselIndex;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            margin: const EdgeInsets.only(left: 4),
                            width: active ? 18 : 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: active
                                  ? AppTheme.secondaryColor
                                  : AppTheme.whiteColor.withValues(alpha: 0.6),
                              borderRadius: BorderRadius.circular(3),
                              border: Border.all(
                                color: AppTheme.borderColor,
                                width: 1,
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                ],
              ),
            ),
          ],

          // Code Snippet Block (Advanced)
          for (final code in codeMedia) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppTheme.codeSurface,
                borderRadius: BorderRadius.circular(AppTheme.radiusCard),
                border: Border.all(color: AppTheme.borderColor, width: 2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 8, 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Row(
                            children: [
                              const Icon(
                                Icons.terminal,
                                size: 14,
                                color: AppTheme.secondaryColor,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  '${code.title} • ${code.language ?? "Code"}',
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppTheme.secondaryColor,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    fontFamily: 'monospace',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          icon: const Icon(
                            Icons.copy,
                            size: 15,
                            color: AppTheme.backgroundColor,
                          ),
                          onPressed: () {
                            Clipboard.setData(
                              ClipboardData(text: code.codeSnippet ?? ''),
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Snippet copied')),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: AppTheme.textSecondary),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      code.codeSnippet ?? '',
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                        height: 1.45,
                        color: AppTheme.backgroundColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Interactive Poll (Advanced)
          if (post.pollOptions.isNotEmpty) ...[
            const SizedBox(height: 12),
            ...List.generate(post.pollOptions.length, (i) {
              final opt = post.pollOptions[i];
              final total = post.totalPollVotes;
              final ratio = total > 0 ? opt.votes / total : 0.0;
              final isSelected = post.selectedPollIndex == i;
              final showResults = post.selectedPollIndex != null;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: InkWell(
                  onTap: () =>
                      ref.read(homeFeedProvider.notifier).votePoll(post.id, i),
                  borderRadius: BorderRadius.circular(AppTheme.radiusInput),
                  child: Container(
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppTheme.whiteColor,
                      borderRadius: BorderRadius.circular(AppTheme.radiusInput),
                      border: Border.all(
                        color: AppTheme.borderColor,
                        width: isSelected ? 2.5 : 1.5,
                      ),
                    ),
                    child: Stack(
                      children: [
                        if (showResults)
                          FractionallySizedBox(
                            widthFactor: ratio.clamp(0.0, 1.0),
                            child: Container(
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppTheme.secondaryColor
                                    : AppTheme.softColor,
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    if (isSelected)
                                      const Padding(
                                        padding: EdgeInsets.only(right: 6),
                                        child: Icon(
                                          Icons.check_circle,
                                          size: 16,
                                          color: AppTheme.foregroundColor,
                                        ),
                                      ),
                                    Flexible(
                                      child: Text(
                                        opt.label,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: isSelected
                                              ? FontWeight.w800
                                              : FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (showResults)
                                Text(
                                  '${(ratio * 100).round()}%',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.foregroundColor,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
            Text(
              '${post.totalPollVotes} votes • Tap an option to vote',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppTheme.textSecondary,
              ),
            ),
          ],

          const Divider(height: 22),

          // Engagement bar
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 4,
            children: [
              _ActionMetric(
                icon: post.isLiked ? Icons.favorite : Icons.favorite_border,
                label: '${post.likesCount}',
                active: post.isLiked,
                activeColor: AppTheme.errorColor,
                onTap: () => ref.read(homeFeedProvider.notifier).toggleLike(post.id),
              ),
              _ActionMetric(
                icon: Icons.chat_bubble_outline_rounded,
                label: '${post.commentsCount}',
                onTap: () => _openCommentsSheet(context, post),
              ),
              _ActionMetric(
                icon: Icons.repeat_rounded,
                label: '${post.repostsCount}',
                active: post.isReposted,
                activeColor: AppTheme.successColor,
                onTap: () => ref.read(homeFeedProvider.notifier).toggleRepost(post.id),
              ),
              _ActionMetric(
                icon: Icons.share_outlined,
                label: 'Share',
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Post link copied to clipboard')),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionMetric extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final Color activeColor;
  final VoidCallback onTap;

  const _ActionMetric({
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
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
