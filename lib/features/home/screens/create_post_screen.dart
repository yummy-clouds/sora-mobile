import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../components/brutal_widgets.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../model/post_model.dart';
import '../providers/home_provider.dart';
import '../widgets/post_card.dart';

class CreatePostScreen extends ConsumerStatefulWidget {
  final PostModel? editPost;
  final bool focusMedia;

  const CreatePostScreen({
    super.key,
    this.editPost,
    this.focusMedia = false,
  });

  bool get isEditing => editPost != null;

  @override
  ConsumerState<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends ConsumerState<CreatePostScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _tagController = TextEditingController();
  final _mediaPathController = TextEditingController();
  final _mediaUrlController = TextEditingController();

  final List<String> _tags = [];
  bool _useFileUpload = true;
  bool _isPublishing = false;
  bool _isUploading = false;
  String? _uploadedMediaUrl;
  String? _uploadedMediaType;
  String? _mediaError;

  @override
  void initState() {
    super.initState();
    final editing = widget.editPost;
    if (editing != null) {
      _titleController.text = editing.title;
      _contentController.text = editing.content;
      _tags.addAll(editing.tags);
      if (editing.hasMedia) {
        _uploadedMediaUrl = editing.mediaUrl;
        _uploadedMediaType = editing.mediaType.isNotEmpty
            ? editing.mediaType
            : 'image';
        _mediaUrlController.text = editing.mediaUrl;
        _useFileUpload = false;
      }
    } else if (widget.focusMedia) {
      _useFileUpload = true;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _tagController.dispose();
    _mediaPathController.dispose();
    _mediaUrlController.dispose();
    super.dispose();
  }

  void _addTag() {
    final normalized = normalizePostTags([_tagController.text]);
    if (normalized.isEmpty) return;
    final tag = normalized.first;
    if (_tags.contains(tag)) {
      _tagController.clear();
      return;
    }
    setState(() {
      _tags.add(tag);
      _tagController.clear();
    });
  }

  void _clearMedia() {
    setState(() {
      _uploadedMediaUrl = null;
      _uploadedMediaType = null;
      _mediaPathController.clear();
      _mediaUrlController.clear();
      _mediaError = null;
    });
  }

  Future<void> _uploadFromPath() async {
    final path = _mediaPathController.text.trim();
    if (path.isEmpty) {
      setState(() => _mediaError = 'Enter a local image file path to upload.');
      return;
    }

    setState(() {
      _isUploading = true;
      _mediaError = null;
    });

    final (result, err) =
        await ref.read(homeFeedProvider.notifier).uploadMediaFile(path);

    if (!mounted) return;
    if (err != null || result == null) {
      setState(() {
        _isUploading = false;
        _mediaError = err ?? 'Upload failed.';
      });
      return;
    }

    setState(() {
      _isUploading = false;
      _uploadedMediaUrl = result.mediaUrl;
      _uploadedMediaType = result.mediaType;
      _mediaUrlController.text = result.mediaUrl;
      _mediaError = null;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Image uploaded successfully!')),
    );
  }

  String _effectiveMediaUrl() {
    if (_uploadedMediaUrl != null && _uploadedMediaUrl!.trim().isNotEmpty) {
      return _uploadedMediaUrl!.trim();
    }
    if (!_useFileUpload) {
      return _mediaUrlController.text.trim();
    }
    return '';
  }

  Future<void> _submit() async {
    final content = _contentController.text.trim();
    if (content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Write something before publishing')),
      );
      return;
    }

    // Also capture any pending typed tag
    if (_tagController.text.trim().isNotEmpty) {
      _addTag();
    }

    // Auto-upload if user typed a local file path without tapping Upload first
    if (_useFileUpload &&
        (_uploadedMediaUrl == null || _uploadedMediaUrl!.isEmpty) &&
        _mediaPathController.text.trim().isNotEmpty) {
      await _uploadFromPath();
      if (_mediaError != null) return;
    }

    final mediaUrl = _effectiveMediaUrl();
    final mediaType = mediaUrl.isNotEmpty
        ? (_uploadedMediaType?.isNotEmpty == true ? _uploadedMediaType! : 'image')
        : '';

    // Basic URL safety check mirroring backend rules
    if (mediaUrl.isNotEmpty &&
        !mediaUrl.startsWith('http://') &&
        !mediaUrl.startsWith('https://') &&
        !mediaUrl.startsWith('/uploads/')) {
      setState(() {
        _mediaError = 'Media URL must start with http://, https://, or /uploads/.';
      });
      return;
    }

    setState(() => _isPublishing = true);
    final notifier = ref.read(homeFeedProvider.notifier);

    if (widget.isEditing) {
      final (_, err) = await notifier.updatePost(
        postId: widget.editPost!.id,
        title: _titleController.text,
        content: content,
        mediaUrl: mediaUrl,
        mediaType: mediaType,
        tags: _tags,
      );
      if (!mounted) return;
      setState(() => _isPublishing = false);
      if (err != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Post updated!')),
      );
      context.pop();
      return;
    }

    final (_, err) = await notifier.createPost(
      title: _titleController.text,
      content: content,
      mediaUrl: mediaUrl,
      mediaType: mediaType,
      tags: _tags,
    );
    if (!mounted) return;
    setState(() => _isPublishing = false);
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Post published!')),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final currentAuthor = ref.watch(currentPostAuthorProvider);
    final previewMediaUrl = _effectiveMediaUrl();
    final localPath = _mediaPathController.text.trim();
    final hasLocalPreview = _useFileUpload &&
        previewMediaUrl.isEmpty &&
        localPath.isNotEmpty &&
        File(localPath).existsSync();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Post' : 'New Post'),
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
              onPressed: (_isPublishing || _isUploading) ? null : _submit,
              style: FilledButton.styleFrom(
                minimumSize: const Size(88, 36),
                padding: const EdgeInsets.symmetric(horizontal: 14),
              ),
              child: Text(
                _isPublishing
                    ? 'Saving...'
                    : (widget.isEditing ? 'Save' : 'Publish'),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Author Header
            Row(
              children: [
                PostAuthorAvatar(author: currentAuthor, size: 42),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        currentAuthor.displayName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        '@${currentAuthor.username}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const BrutalBadge(
                  label: 'CODING JOURNEY',
                  backgroundColor: AppTheme.secondaryColor,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Title input
            TextField(
              controller: _titleController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Title (optional)',
                hintText: 'e.g. How I cut API latency in half with Postgres indexes',
              ),
            ),
            const SizedBox(height: 14),

            // Body input
            TextField(
              controller: _contentController,
              maxLines: 8,
              decoration: const InputDecoration(
                labelText: 'Story / Post Body *',
                hintText:
                    'Write about what you built, debugged, or learned today...',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 16),

            // Single Media Attachment Card
            BrutalCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Flexible(
                        child: Text(
                          'Cover Image (Single Media)',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      if (previewMediaUrl.isNotEmpty || localPath.isNotEmpty)
                        TextButton.icon(
                          onPressed: _clearMedia,
                          icon: const Icon(Icons.close, size: 15),
                          label: const Text('Remove'),
                        )
                      else
                        const BrutalBadge(
                          label: 'MAX 5 MB',
                          backgroundColor: AppTheme.softColor,
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Supports JPEG, PNG, WebP, or GIF (magic-byte validated by server).',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(
                        value: true,
                        icon: Icon(Icons.upload_file_rounded, size: 16),
                        label: Text('Upload File'),
                      ),
                      ButtonSegment(
                        value: false,
                        icon: Icon(Icons.link_rounded, size: 16),
                        label: Text('Image URL'),
                      ),
                    ],
                    selected: {_useFileUpload},
                    onSelectionChanged: (sel) {
                      setState(() {
                        _useFileUpload = sel.first;
                        _mediaError = null;
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  if (_useFileUpload) ...[
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _mediaPathController,
                            onChanged: (_) => setState(() => _mediaError = null),
                            decoration: const InputDecoration(
                              hintText: '/path/to/image.png',
                              prefixIcon: Icon(Icons.image_outlined, size: 18),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: _isUploading ? null : _uploadFromPath,
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(86, 48),
                          ),
                          child: Text(_isUploading ? '...' : 'Upload'),
                        ),
                      ],
                    ),
                    if (_uploadedMediaUrl != null &&
                        _uploadedMediaUrl!.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(
                            Icons.check_circle_rounded,
                            size: 16,
                            color: AppTheme.successColor,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Uploaded: $_uploadedMediaUrl',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.successColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ] else ...[
                    TextField(
                      controller: _mediaUrlController,
                      onChanged: (val) => setState(() {
                        _uploadedMediaUrl = val.trim().isEmpty ? null : val.trim();
                        _uploadedMediaType = 'image';
                        _mediaError = null;
                      }),
                      decoration: const InputDecoration(
                        hintText: 'https://example.com/diagram.png or /uploads/...',
                        prefixIcon: Icon(Icons.link_rounded, size: 18),
                      ),
                    ),
                  ],
                  if (_mediaError != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _mediaError!,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.errorColor,
                      ),
                    ),
                  ],
                  if (previewMediaUrl.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    PostMediaView(
                      imageUrl: ApiConstants.resolveMediaUrl(previewMediaUrl),
                      maxHeight: 210,
                    ),
                  ] else if (hasLocalPreview) ...[
                    const SizedBox(height: 12),
                    Container(
                      constraints: const BoxConstraints(maxHeight: 210),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
                        border: Border.all(
                          color: AppTheme.borderColor,
                          width: AppTheme.borderWidth,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Image.file(
                        File(localPath),
                        fit: BoxFit.cover,
                        width: double.infinity,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Tags Card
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
                            hintText: 'Add tag (e.g. go, postgres, flutter)',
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
                  if (_tags.isNotEmpty) ...[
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
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
