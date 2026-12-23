import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../components/brutal_widgets.dart';
import '../../../core/theme/app_theme.dart';
import '../model/post_model.dart';
import '../providers/home_provider.dart';

class CreatePostScreen extends ConsumerStatefulWidget {
  final bool startAdvanced;

  const CreatePostScreen({super.key, this.startAdvanced = false});

  @override
  ConsumerState<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends ConsumerState<CreatePostScreen> {
  final _contentController = TextEditingController();
  final _tagController = TextEditingController();
  final _codeController = TextEditingController();
  final List<TextEditingController> _pollControllers = [
    TextEditingController(),
    TextEditingController(),
  ];

  late bool _isAdvanced;
  String _visibility = 'Public';
  String _codeLanguage = 'Dart';
  bool _includeCode = false;
  bool _includePoll = false;
  final List<String> _tags = ['flutter'];
  final List<MediaItem> _selectedMedia = [];

  final List<MediaItem> _mockGallery = const [
    MediaItem(
      id: 'g1',
      kind: MediaKind.image,
      title: 'UI Mockup Preview',
      subtitle: 'Warm brutalist frame',
      gradientColors: [Color(0xFFA35627), Color(0xFFDCA16D)],
      icon: Icons.dashboard_rounded,
    ),
    MediaItem(
      id: 'g2',
      kind: MediaKind.image,
      title: 'Architecture Diagram',
      subtitle: 'System overview snapshot',
      gradientColors: [Color(0xFF321D12), Color(0xFF6B442E)],
      icon: Icons.account_tree_rounded,
    ),
    MediaItem(
      id: 'g3',
      kind: MediaKind.video,
      title: 'Demo Clip (0:24)',
      subtitle: 'Short walkthrough recording',
      gradientColors: [Color(0xFF873F1D), Color(0xFFC47B27)],
      icon: Icons.play_circle_fill_rounded,
    ),
    MediaItem(
      id: 'g4',
      kind: MediaKind.link,
      title: 'sora.app/portfolio',
      subtitle: 'Static site preview card',
      gradientColors: [Color(0xFF355E34), Color(0xFF477A46)],
      icon: Icons.link_rounded,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _isAdvanced = widget.startAdvanced;
  }

  @override
  void dispose() {
    _contentController.dispose();
    _tagController.dispose();
    _codeController.dispose();
    for (final c in _pollControllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _toggleMode(bool advanced) {
    setState(() {
      _isAdvanced = advanced;
      if (!advanced) {
        if (_selectedMedia.length > 1) {
          _selectedMedia.removeRange(1, _selectedMedia.length);
        }
        _includeCode = false;
        _includePoll = false;
      }
    });
  }

  void _toggleMedia(MediaItem item) {
    setState(() {
      final exists = _selectedMedia.any((m) => m.id == item.id);
      if (exists) {
        _selectedMedia.removeWhere((m) => m.id == item.id);
      } else if (_isAdvanced) {
        _selectedMedia.add(item);
      } else {
        _selectedMedia
          ..clear()
          ..add(item);
      }
    });
  }

  void _addTag() {
    final raw = _tagController.text.trim().replaceAll('#', '').toLowerCase();
    if (raw.isEmpty || _tags.contains(raw)) return;
    setState(() {
      _tags.add(raw);
      _tagController.clear();
    });
  }

  void _applyFormatting(String wrapper) {
    final text = _contentController.text;
    final selection = _contentController.selection;
    if (!selection.isValid) {
      _contentController.text = '$text$wrapper';
      return;
    }
    final selected = selection.textInside(text);
    final updated =
        selected.isEmpty ? '${wrapper}text$wrapper' : '$wrapper$selected$wrapper';
    _contentController.text =
        text.replaceRange(selection.start, selection.end, updated);
  }

  void _publish() {
    final content = _contentController.text.trim();
    if (content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Write something before posting')),
      );
      return;
    }

    final media = <MediaItem>[..._selectedMedia];
    PostType type = PostType.basic;

    if (_isAdvanced && _includeCode && _codeController.text.trim().isNotEmpty) {
      media.add(
        MediaItem(
          id: 'code-${DateTime.now().millisecondsSinceEpoch}',
          kind: MediaKind.code,
          title: '$_codeLanguage Snippet',
          language: _codeLanguage,
          codeSnippet: _codeController.text.trim(),
        ),
      );
      type = PostType.code;
    }

    final pollOptions = <PollOption>[];
    if (_isAdvanced && _includePoll) {
      for (var i = 0; i < _pollControllers.length; i++) {
        final label = _pollControllers[i].text.trim();
        if (label.isNotEmpty) {
          pollOptions.add(PollOption(id: 'po-$i', label: label, votes: 0));
        }
      }
      if (pollOptions.length >= 2) {
        type = PostType.poll;
      }
    }

    if (type == PostType.basic && media.isNotEmpty) {
      type = _isAdvanced ? PostType.media : PostType.basic;
    }

    ref.read(homeFeedProvider.notifier).addPost(
          content: content,
          isAdvanced: _isAdvanced,
          type: type,
          mediaItems: media,
          tags: _isAdvanced ? List<String>.from(_tags) : const [],
          pollOptions: pollOptions,
          visibility: _visibility,
        );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isAdvanced ? 'Advanced post published!' : 'Basic post published!',
        ),
      ),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isAdvanced ? 'Advanced Post' : 'New Post'),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(2),
          child: ColoredBox(
            color: AppTheme.borderColor,
            child: SizedBox(width: double.infinity, height: 2),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton(
              onPressed: _publish,
              style: FilledButton.styleFrom(
                minimumSize: const Size(84, 36),
                padding: const EdgeInsets.symmetric(horizontal: 14),
              ),
              child: const Text('Publish'),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Mode Switcher: Basic vs Advanced
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppTheme.softColor,
                borderRadius: BorderRadius.circular(AppTheme.radiusButton),
                border: Border.all(color: AppTheme.borderColor, width: 2),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _ModeTab(
                      label: 'Basic (Single)',
                      icon: Icons.short_text_rounded,
                      selected: !_isAdvanced,
                      onTap: () => _toggleMode(false),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: _ModeTab(
                      label: 'Advanced Media',
                      icon: Icons.auto_awesome_mosaic_rounded,
                      selected: _isAdvanced,
                      onTap: () => _toggleMode(true),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Author & Visibility Row
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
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
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Alex Rivera',
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                      ),
                      Text(
                        '@alexrivera',
                        style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                ),
                DropdownButtonHideUnderline(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppTheme.whiteColor,
                      borderRadius: BorderRadius.circular(AppTheme.radiusButton),
                      border: Border.all(color: AppTheme.borderColor, width: 1.5),
                    ),
                    child: DropdownButton<String>(
                      value: _visibility,
                      isDense: true,
                      dropdownColor: AppTheme.surfaceColor,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.foregroundColor,
                      ),
                      items: const [
                        DropdownMenuItem(value: 'Public', child: Text('Public')),
                        DropdownMenuItem(value: 'Connections', child: Text('Connections')),
                        DropdownMenuItem(value: 'Draft', child: Text('Draft')),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _visibility = v);
                      },
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Formatting toolbar for Advanced Mode
            if (_isAdvanced) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceColor,
                  borderRadius: BorderRadius.circular(AppTheme.radiusInput),
                  border: Border.all(color: AppTheme.borderColor, width: 2),
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _ToolbarBtn(
                        icon: Icons.format_bold,
                        tooltip: 'Bold',
                        onTap: () => _applyFormatting('**'),
                      ),
                      _ToolbarBtn(
                        icon: Icons.format_italic,
                        tooltip: 'Italic',
                        onTap: () => _applyFormatting('_'),
                      ),
                      _ToolbarBtn(
                        icon: Icons.code,
                        tooltip: 'Inline code',
                        onTap: () => _applyFormatting('`'),
                      ),
                      const SizedBox(width: 6),
                      _ToggleFeatureChip(
                        label: 'Code Block',
                        icon: Icons.data_object_rounded,
                        active: _includeCode,
                        onTap: () => setState(() => _includeCode = !_includeCode),
                      ),
                      const SizedBox(width: 6),
                      _ToggleFeatureChip(
                        label: 'Poll',
                        icon: Icons.poll_outlined,
                        active: _includePoll,
                        onTap: () => setState(() => _includePoll = !_includePoll),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],

            // Main text input
            TextField(
              controller: _contentController,
              maxLines: _isAdvanced ? 6 : 4,
              decoration: InputDecoration(
                hintText: _isAdvanced
                    ? 'Share an architecture note, multi-image showcase, code snippet, or poll...'
                    : 'Share a quick update with up to one photo or link...',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 16),

            // Media Picker Card
            BrutalCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          _isAdvanced
                              ? 'Media Attachments (Multi)'
                              : 'Media Attachment (Limit: 1)',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      BrutalBadge(
                        label: _isAdvanced
                            ? '${_selectedMedia.length} selected'
                            : '${_selectedMedia.length}/1 selected',
                        backgroundColor: AppTheme.secondaryColor,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 108,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _mockGallery.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        final item = _mockGallery[index];
                        final selected = _selectedMedia.any((m) => m.id == item.id);
                        return GestureDetector(
                          onTap: () => _toggleMedia(item),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            width: 142,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: item.gradientColors,
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius:
                                  BorderRadius.circular(AppTheme.radiusInput),
                              border: Border.all(
                                color: AppTheme.borderColor,
                                width: selected ? 3 : 1.5,
                              ),
                              boxShadow: selected ? AppTheme.shadowSm : const [],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Icon(item.icon, color: Colors.white, size: 22),
                                    if (selected)
                                      const Icon(
                                        Icons.check_circle,
                                        color: AppTheme.secondaryColor,
                                        size: 20,
                                      ),
                                  ],
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 12,
                                      ),
                                    ),
                                    Text(
                                      item.subtitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: AppTheme.backgroundColor,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            // Code block builder (Advanced Mode)
            if (_isAdvanced && _includeCode) ...[
              const SizedBox(height: 14),
              BrutalCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Code Snippet',
                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                        ),
                        DropdownButton<String>(
                          value: _codeLanguage,
                          isDense: true,
                          dropdownColor: AppTheme.surfaceColor,
                          underline: const SizedBox.shrink(),
                          items: const [
                            DropdownMenuItem(value: 'Dart', child: Text('Dart')),
                            DropdownMenuItem(value: 'TypeScript', child: Text('TypeScript')),
                            DropdownMenuItem(value: 'Python', child: Text('Python')),
                            DropdownMenuItem(value: 'C++', child: Text('C++')),
                            DropdownMenuItem(value: 'Go', child: Text('Go')),
                          ],
                          onChanged: (v) {
                            if (v != null) setState(() => _codeLanguage = v);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _codeController,
                      maxLines: 5,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                        color: AppTheme.backgroundColor,
                      ),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppTheme.codeSurface,
                        hintText: '// Paste your snippet here...',
                        hintStyle: const TextStyle(color: AppTheme.textSecondary),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppTheme.radiusInput),
                          borderSide: const BorderSide(
                            color: AppTheme.borderColor,
                            width: 2,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppTheme.radiusInput),
                          borderSide: const BorderSide(
                            color: AppTheme.borderColor,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Poll Builder (Advanced Mode)
            if (_isAdvanced && _includePoll) ...[
              const SizedBox(height: 14),
              BrutalCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Interactive Poll',
                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                        ),
                        if (_pollControllers.length < 4)
                          TextButton.icon(
                            onPressed: () {
                              setState(() {
                                _pollControllers.add(TextEditingController());
                              });
                            },
                            icon: const Icon(Icons.add, size: 16),
                            label: const Text('Add Option'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    for (var i = 0; i < _pollControllers.length; i++) ...[
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: TextField(
                          controller: _pollControllers[i],
                          decoration: InputDecoration(
                            hintText: 'Option ${i + 1}',
                            prefixIcon: const Icon(
                              Icons.radio_button_unchecked,
                              size: 18,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],

            // Tags (Advanced Mode)
            if (_isAdvanced) ...[
              const SizedBox(height: 14),
              BrutalCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Topics & Tags',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _tagController,
                            decoration: const InputDecoration(
                              hintText: 'Add tag (e.g. nextjs)',
                              prefixIcon: Icon(Icons.tag, size: 18),
                            ),
                            onSubmitted: (_) => _addTag(),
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
                            onPressed: _addTag,
                            color: AppTheme.whiteColor,
                            icon: const Icon(Icons.add),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: _tags
                          .map(
                            (tag) => Chip(
                              label: Text('#$tag'),
                              onDeleted: () => setState(() => _tags.remove(tag)),
                              backgroundColor: AppTheme.secondarySoft,
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _ModeTab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 8),
        decoration: selected
            ? BoxDecoration(
                color: AppTheme.primaryColor,
                borderRadius: BorderRadius.circular(AppTheme.radiusBadge),
                border: Border.all(color: AppTheme.borderColor, width: 1.5),
              )
            : const BoxDecoration(),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected ? AppTheme.whiteColor : AppTheme.foregroundColor,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color:
                      selected ? AppTheme.whiteColor : AppTheme.foregroundColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ToolbarBtn extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _ToolbarBtn({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      icon: Icon(icon, size: 19, color: AppTheme.foregroundColor),
    );
  }
}

class _ToggleFeatureChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const _ToggleFeatureChip({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: active ? AppTheme.secondaryColor : AppTheme.whiteColor,
          borderRadius: BorderRadius.circular(AppTheme.radiusBadge),
          border: Border.all(color: AppTheme.borderColor, width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: AppTheme.foregroundColor),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: AppTheme.foregroundColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
