import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../models/profile_model.dart';
import '../models/social_link_model.dart';
import '../providers/profile_provider.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _bioController = TextEditingController();
  final _avatarUrlController = TextEditingController();
  final _avatarPathController = TextEditingController();
  final _bannerUrlController = TextEditingController();
  final _bannerPathController = TextEditingController();
  final _locationController = TextEditingController();
  final _websiteController = TextEditingController();

  List<SocialLinkModel> _socialLinks = [];
  bool _isLoading = false;
  bool _isUploadingAvatar = false;
  bool _isUploadingBanner = false;
  bool _isInitialized = false;
  String? _avatarError;
  String? _bannerError;

  static const List<String> _presetPlatforms = [
    'github',
    'leetcode',
    'codeforces',
    'codechef',
    'linkedin',
    'portfolio',
    'twitter',
    'website',
    'custom',
  ];

  @override
  void dispose() {
    _fullNameController.dispose();
    _bioController.dispose();
    _avatarUrlController.dispose();
    _avatarPathController.dispose();
    _bannerUrlController.dispose();
    _bannerPathController.dispose();
    _locationController.dispose();
    _websiteController.dispose();
    super.dispose();
  }

  void _initFields(ProfileModel profile) {
    if (!_isInitialized) {
      _fullNameController.text = profile.fullName;
      _bioController.text = profile.bio;
      _avatarUrlController.text = profile.avatarUrl;
      _bannerUrlController.text = profile.bannerUrl;
      _locationController.text = profile.location;
      _websiteController.text = profile.website;
      _socialLinks = List.from(profile.socialLinks);
      _isInitialized = true;
    }
  }

  Future<void> _uploadAvatar() async {
    final path = _avatarPathController.text.trim();
    if (path.isEmpty) {
      setState(() => _avatarError = 'Enter a local image file path (max 5 MB).');
      return;
    }
    setState(() {
      _isUploadingAvatar = true;
      _avatarError = null;
    });
    final (url, err) =
        await ref.read(myProfileProvider.notifier).uploadAvatarFile(path);
    if (!mounted) return;
    setState(() {
      _isUploadingAvatar = false;
      if (url != null) {
        _avatarUrlController.text = url;
        _avatarPathController.clear();
        _avatarError = null;
      } else {
        _avatarError = err ?? 'Failed to upload profile picture.';
      }
    });
    if (url != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile picture uploaded!')),
      );
    }
  }

  Future<void> _uploadBanner() async {
    final path = _bannerPathController.text.trim();
    if (path.isEmpty) {
      setState(() => _bannerError = 'Enter a local image file path (max 5 MB).');
      return;
    }
    setState(() {
      _isUploadingBanner = true;
      _bannerError = null;
    });
    final (url, err) =
        await ref.read(myProfileProvider.notifier).uploadBannerFile(path);
    if (!mounted) return;
    setState(() {
      _isUploadingBanner = false;
      if (url != null) {
        _bannerUrlController.text = url;
        _bannerPathController.clear();
        _bannerError = null;
      } else {
        _bannerError = err ?? 'Failed to upload banner.';
      }
    });
    if (url != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Banner uploaded!')),
      );
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final profileSuccess = await ref.read(myProfileProvider.notifier).updateProfile(
          fullName: _fullNameController.text,
          bio: _bioController.text,
          avatarUrl: _avatarUrlController.text,
          bannerUrl: _bannerUrlController.text,
          location: _locationController.text,
          website: _websiteController.text,
        );

    final socialsSuccess =
        await ref.read(myProfileProvider.notifier).updateSocialLinks(_socialLinks);

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (profileSuccess && socialsSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully!')),
      );
      context.pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to update profile. Please check URLs and try again.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _addSocialDialog() {
    String selectedPlatform = _presetPlatforms.first;
    final customPlatformController = TextEditingController();
    final urlController = TextEditingController();
    String? dialogError;

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (dialogCtx, setDialogState) => AlertDialog(
          title: const Text('Add Platform Link'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<String>(
                initialValue: selectedPlatform,
                items: _presetPlatforms.map((p) {
                  return DropdownMenuItem(
                    value: p,
                    child: Text(p == 'custom' ? 'CUSTOM PLATFORM' : p.toUpperCase()),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setDialogState(() {
                      selectedPlatform = val;
                      dialogError = null;
                    });
                  }
                },
                decoration: const InputDecoration(labelText: 'Platform'),
              ),
              if (selectedPlatform == 'custom') ...[
                const SizedBox(height: 12),
                TextField(
                  controller: customPlatformController,
                  decoration: const InputDecoration(
                    labelText: 'Platform Name',
                    hintText: 'e.g. kaggle, hackerrank, dribbble',
                  ),
                ),
              ],
              const SizedBox(height: 12),
              TextField(
                controller: urlController,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  labelText: 'Profile URL',
                  hintText: 'https://github.com/username',
                ),
              ),
              if (dialogError != null) ...[
                const SizedBox(height: 8),
                Text(
                  dialogError!,
                  style: const TextStyle(color: AppTheme.errorColor, fontSize: 12),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final platform = (selectedPlatform == 'custom'
                        ? customPlatformController.text
                        : selectedPlatform)
                    .trim()
                    .toLowerCase();
                final url = urlController.text.trim();

                if (platform.isEmpty || !RegExp(r'^[a-z0-9][a-z0-9_-]*$').hasMatch(platform)) {
                  setDialogState(() {
                    dialogError = 'Use lowercase letters, numbers, _ or - for platform.';
                  });
                  return;
                }
                final uri = Uri.tryParse(url);
                if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https') || uri.host.isEmpty) {
                  setDialogState(() {
                    dialogError = 'Enter a valid http:// or https:// URL.';
                  });
                  return;
                }

                final link = SocialLinkModel(platform: platform, url: url);
                final (saved, err) =
                    await ref.read(myProfileProvider.notifier).upsertSocialLink(link);
                if (!dialogCtx.mounted) return;
                if (err != null || saved == null) {
                  setDialogState(() => dialogError = err ?? 'Failed to add link.');
                  return;
                }

                setState(() {
                  _socialLinks.removeWhere(
                    (l) => l.platform.toLowerCase() == saved.platform.toLowerCase(),
                  );
                  _socialLinks.add(saved);
                  _socialLinks.sort((a, b) => a.platform.compareTo(b.platform));
                });
                Navigator.pop(dialogCtx);
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _removeSocialLink(int index) async {
    final link = _socialLinks[index];
    final err = await ref.read(myProfileProvider.notifier).deleteSocialLink(link.platform);
    if (!mounted) return;
    if (err != null) {
      // If link only existed locally (not yet saved), still remove it
      if (!err.toLowerCase().contains('not found')) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(err), backgroundColor: Colors.red),
        );
        return;
      }
    }
    setState(() {
      _socialLinks.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(myProfileProvider);
    final resolvedAvatar = ApiConstants.resolveMediaUrl(_avatarUrlController.text);
    final resolvedBanner = ApiConstants.resolveMediaUrl(_bannerUrlController.text);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
        actions: [
          TextButton.icon(
            icon: _isLoading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check),
            label: const Text('Save'),
            onPressed: _isLoading ? null : _saveProfile,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: profileAsync.when(
        data: (profile) {
          if (profile == null) return const Center(child: Text('Profile not found'));
          _initFields(profile);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 650),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Direct Media Upload Card (Avatar & Banner, max 5 MB each)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Profile Picture & Banner',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Upload JPEG, PNG, WebP or GIF directly (max 5 MB each).',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 14),

                              // Banner preview
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Container(
                                  height: 96,
                                  width: double.infinity,
                                  decoration: const BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [Color(0xFF4F46E5), Color(0xFF06B6D4)],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                  ),
                                  child: resolvedBanner.isNotEmpty
                                      ? Image.network(
                                          resolvedBanner,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, _, _) => const SizedBox.shrink(),
                                        )
                                      : const Center(
                                          child: Text(
                                            'Banner Preview',
                                            style: TextStyle(
                                              color: Colors.white70,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: _bannerPathController,
                                      decoration: const InputDecoration(
                                        labelText: 'Banner Image File Path (≤ 5 MB)',
                                        hintText: '/path/to/banner.png',
                                        prefixIcon: Icon(Icons.panorama_outlined),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  FilledButton(
                                    onPressed: _isUploadingBanner ? null : _uploadBanner,
                                    child: _isUploadingBanner
                                        ? const SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                        : const Text('Upload'),
                                  ),
                                ],
                              ),
                              if (_bannerError != null) ...[
                                const SizedBox(height: 6),
                                Text(
                                  _bannerError!,
                                  style: const TextStyle(color: AppTheme.errorColor, fontSize: 12),
                                ),
                              ],
                              const SizedBox(height: 10),
                              TextFormField(
                                controller: _bannerUrlController,
                                onChanged: (_) => setState(() {}),
                                decoration: const InputDecoration(
                                  labelText: 'Or Banner URL',
                                  hintText: 'https://example.com/banner.jpg',
                                  prefixIcon: Icon(Icons.link_outlined),
                                ),
                              ),

                              const Divider(height: 28),

                              // Avatar preview & upload
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 30,
                                    backgroundColor: AppTheme.primarySoft,
                                    backgroundImage: resolvedAvatar.isNotEmpty
                                        ? NetworkImage(resolvedAvatar)
                                        : null,
                                    child: resolvedAvatar.isEmpty
                                        ? const Icon(
                                            Icons.person_outline,
                                            size: 28,
                                            color: AppTheme.primaryColor,
                                          )
                                        : null,
                                  ),
                                  const SizedBox(width: 12),
                                  const Expanded(
                                    child: Text(
                                      'Profile Picture (Avatar)\nMax 5 MB • JPEG, PNG, WebP, GIF',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: AppTheme.textSecondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: _avatarPathController,
                                      decoration: const InputDecoration(
                                        labelText: 'Avatar Image File Path (≤ 5 MB)',
                                        hintText: '/path/to/avatar.jpg',
                                        prefixIcon: Icon(Icons.upload_file_outlined),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  FilledButton(
                                    onPressed: _isUploadingAvatar ? null : _uploadAvatar,
                                    child: _isUploadingAvatar
                                        ? const SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                        : const Text('Upload'),
                                  ),
                                ],
                              ),
                              if (_avatarError != null) ...[
                                const SizedBox(height: 6),
                                Text(
                                  _avatarError!,
                                  style: const TextStyle(color: AppTheme.errorColor, fontSize: 12),
                                ),
                              ],
                              const SizedBox(height: 10),
                              TextFormField(
                                controller: _avatarUrlController,
                                onChanged: (_) => setState(() {}),
                                decoration: const InputDecoration(
                                  labelText: 'Or Avatar URL',
                                  hintText: 'https://example.com/avatar.jpg',
                                  prefixIcon: Icon(Icons.image_outlined),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Personal Information Card
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Personal Information',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _fullNameController,
                                decoration: const InputDecoration(
                                  labelText: 'Full Name',
                                  prefixIcon: Icon(Icons.badge_outlined),
                                ),
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _bioController,
                                maxLines: 3,
                                decoration: const InputDecoration(
                                  labelText: 'Bio',
                                  hintText: 'Passionate Go & Flutter developer...',
                                  alignLabelWithHint: true,
                                ),
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _locationController,
                                decoration: const InputDecoration(
                                  labelText: 'Location',
                                  hintText: 'Tokyo, Japan',
                                  prefixIcon: Icon(Icons.location_on_outlined),
                                ),
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _websiteController,
                                decoration: const InputDecoration(
                                  labelText: 'Personal Website',
                                  hintText: 'https://mywebsite.com',
                                  prefixIcon: Icon(Icons.language_outlined),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Social & Coding Profiles Card
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Coding & Social Profiles',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  TextButton.icon(
                                    icon: const Icon(Icons.add),
                                    label: const Text('Add Link'),
                                    onPressed: _addSocialDialog,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              if (_socialLinks.isEmpty)
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 12.0),
                                  child: Text(
                                    'No platforms linked yet. Add GitHub, LeetCode, Portfolio, or custom links.',
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                )
                              else
                                ListView.separated(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: _socialLinks.length,
                                  separatorBuilder: (context, index) => const Divider(),
                                  itemBuilder: (context, index) {
                                    final link = _socialLinks[index];
                                    return ListTile(
                                      contentPadding: EdgeInsets.zero,
                                      leading: CircleAvatar(
                                        backgroundColor:
                                            Theme.of(context).colorScheme.primaryContainer,
                                        child: Text(
                                          link.platform.isNotEmpty
                                              ? link.platform[0].toUpperCase()
                                              : '?',
                                          style: TextStyle(
                                            color: Theme.of(context).colorScheme.primary,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      title: Text(link.platform.toUpperCase()),
                                      subtitle: Text(
                                        link.url,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      trailing: IconButton(
                                        icon: const Icon(Icons.delete_outline,
                                            color: Colors.red),
                                        onPressed: () => _removeSocialLink(index),
                                      ),
                                    );
                                  },
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      ElevatedButton(
                        onPressed: _isLoading ? null : _saveProfile,
                        child: _isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('Save Profile'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
    );
  }
}
