import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../components/brutal_widgets.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/home_provider.dart';
import '../widgets/post_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _scrollController = ScrollController();

  static const List<String> _filters = [
    'All',
    'Saved',
    'With Media',
    'Reshares',
  ];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 240) {
      final activeFilter = ref.read(homeFilterProvider);
      if (activeFilter != 'Saved') {
        ref
            .read(homeFeedProvider.notifier)
            .fetchPosts(useActiveFilters: true, loadMore: true);
      }
    }
  }

  Future<void> _refresh() async {
    final activeFilter = ref.read(homeFilterProvider);
    final notifier = ref.read(homeFeedProvider.notifier);
    if (activeFilter == 'Saved') {
      await notifier.fetchSavedPosts();
    } else {
      await notifier.fetchPosts(useActiveFilters: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final feed = ref.watch(homeFeedProvider);
    final posts = ref.watch(filteredHomeFeedProvider);
    final activeFilter = ref.watch(homeFilterProvider);
    final currentAuthor = ref.watch(currentPostAuthorProvider);

    final isLoading =
        activeFilter == 'Saved' ? feed.isLoadingSaved : feed.isLoading;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: CustomScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _QuickComposerCard(
                      initials: currentAuthor.initials,
                      onWritePost: () => context.push('/create-post'),
                      onAddImage: () => context.push('/create-post?media=1'),
                      onViewSaved: () {
                        ref.read(homeFilterProvider.notifier).state = 'Saved';
                        ref.read(homeFeedProvider.notifier).fetchSavedPosts();
                      },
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
                            onSelected: (_) {
                              ref.read(homeFilterProvider.notifier).state =
                                  label;
                              if (label == 'Saved') {
                                ref
                                    .read(homeFeedProvider.notifier)
                                    .fetchSavedPosts();
                              }
                            },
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
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          );
                        },
                      ),
                    ),
                    if (feed.hasActiveFilters) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (feed.activeTag != null &&
                              feed.activeTag!.isNotEmpty)
                            InputChip(
                              label: Text('#${feed.activeTag}'),
                              backgroundColor: AppTheme.secondarySoft,
                              onDeleted: () => ref
                                  .read(homeFeedProvider.notifier)
                                  .applyTagFilter(null),
                            ),
                          if (feed.activeQuery != null &&
                              feed.activeQuery!.isNotEmpty)
                            InputChip(
                              label: Text('Search: "${feed.activeQuery}"'),
                              backgroundColor: AppTheme.secondarySoft,
                              onDeleted: () => ref
                                  .read(homeFeedProvider.notifier)
                                  .clearFilters(),
                            ),
                          TextButton(
                            onPressed: () => ref
                                .read(homeFeedProvider.notifier)
                                .clearFilters(),
                            child: const Text('Clear all'),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (isLoading && posts.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CircularProgressIndicator()),
              )
            else if (feed.error != null && posts.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.cloud_off_rounded,
                          size: 42,
                          color: AppTheme.errorColor,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          feed.error!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: _refresh,
                          icon: const Icon(Icons.refresh_rounded, size: 18),
                          label: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else if (posts.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          activeFilter == 'Saved'
                              ? Icons.bookmark_border_rounded
                              : Icons.edit_note_rounded,
                          size: 48,
                          color: AppTheme.textSecondary,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          activeFilter == 'Saved'
                              ? 'No saved posts yet. Bookmark posts to read them later.'
                              : 'No posts match this view yet.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (activeFilter != 'Saved') ...[
                          const SizedBox(height: 12),
                          FilledButton.icon(
                            onPressed: () => context.push('/create-post'),
                            icon: const Icon(Icons.edit_square, size: 18),
                            label: const Text('Write First Post'),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              )
            else ...[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                sliver: SliverList.separated(
                  itemCount: posts.length + (feed.isLoadingMore ? 1 : 0),
                  separatorBuilder: (_, _) => const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                    if (index >= posts.length) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    final post = posts[index];
                    return PostCard(
                      post: post,
                      onTagTap: (tag) {
                        ref.read(homeFilterProvider.notifier).state = 'All';
                        ref.read(homeFeedProvider.notifier).applyTagFilter(tag);
                      },
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTheme.radiusButton),
          boxShadow: AppTheme.shadowSm,
        ),
        child: FloatingActionButton.extended(
          onPressed: () => context.push('/create-post'),
          icon: const Icon(Icons.edit_square),
          label: const Text('New Post'),
        ),
      ),
    );
  }
}

class _QuickComposerCard extends StatelessWidget {
  final String initials;
  final VoidCallback onWritePost;
  final VoidCallback onAddImage;
  final VoidCallback onViewSaved;

  const _QuickComposerCard({
    required this.initials,
    required this.onWritePost,
    required this.onAddImage,
    required this.onViewSaved,
  });

  @override
  Widget build(BuildContext context) {
    return BrutalCard(
      shadow: AppTheme.shadow,
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          InkWell(
            onTap: onWritePost,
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
                  child: Text(
                    initials,
                    style: const TextStyle(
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
                      'Share a coding journey update or blog...',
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
            spacing: 10,
            runSpacing: 6,
            children: [
              _ComposerAction(
                icon: Icons.article_outlined,
                label: 'Write Blog',
                color: AppTheme.primaryColor,
                onTap: onWritePost,
              ),
              _ComposerAction(
                icon: Icons.add_photo_alternate_outlined,
                label: 'Upload Image',
                color: AppTheme.successColor,
                onTap: onAddImage,
              ),
              _ComposerAction(
                icon: Icons.bookmarks_outlined,
                label: 'Saved',
                color: AppTheme.warningColor,
                onTap: onViewSaved,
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
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppTheme.softColor,
          borderRadius: BorderRadius.circular(AppTheme.radiusBadge),
          border: Border.all(color: AppTheme.borderColor, width: 1.25),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: color),
            const SizedBox(width: 5),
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
