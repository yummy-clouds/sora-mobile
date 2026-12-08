import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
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
  final _locationController = TextEditingController();
  final _websiteController = TextEditingController();

  List<SocialLinkModel> _socialLinks = [];
  bool _isLoading = false;
  bool _isInitialized = false;

  final List<String> _platforms = [
    'github',
    'leetcode',
    'codeforces',
    'linkedin',
    'portfolio',
  ];

  @override
  void dispose() {
    _fullNameController.dispose();
    _bioController.dispose();
    _avatarUrlController.dispose();
    _locationController.dispose();
    _websiteController.dispose();
    super.dispose();
  }

  void _initFields(ProfileModel profile) {
    if (!_isInitialized) {
      _fullNameController.text = profile.fullName;
      _bioController.text = profile.bio;
      _avatarUrlController.text = profile.avatarUrl;
      _locationController.text = profile.location;
      _websiteController.text = profile.website;
      _socialLinks = List.from(profile.socialLinks);
      _isInitialized = true;
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final profileSuccess = await ref.read(myProfileProvider.notifier).updateProfile(
          fullName: _fullNameController.text,
          bio: _bioController.text,
          avatarUrl: _avatarUrlController.text,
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
          content: Text('Failed to update profile. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _addSocialDialog() {
    String selectedPlatform = _platforms.first;
    final urlController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add Platform Link'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: selectedPlatform,
                items: _platforms.map((p) {
                  return DropdownMenuItem(
                    value: p,
                    child: Text(p.toUpperCase()),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setDialogState(() => selectedPlatform = val);
                  }
                },
                decoration: const InputDecoration(labelText: 'Platform'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: urlController,
                decoration: const InputDecoration(
                  labelText: 'Profile URL',
                  hintText: 'https://github.com/username',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final url = urlController.text.trim();
                if (url.isNotEmpty) {
                  setState(() {
                    _socialLinks.removeWhere((l) => l.platform == selectedPlatform);
                    _socialLinks.add(
                      SocialLinkModel(platform: selectedPlatform, url: url),
                    );
                  });
                  Navigator.pop(context);
                }
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(myProfileProvider);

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
                                controller: _avatarUrlController,
                                decoration: const InputDecoration(
                                  labelText: 'Avatar URL',
                                  hintText: 'https://example.com/avatar.jpg',
                                  prefixIcon: Icon(Icons.image_outlined),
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
                                    'No platforms linked yet. Add links to show on your profile.',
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
                                        onPressed: () {
                                          setState(() {
                                            _socialLinks.removeAt(index);
                                          });
                                        },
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
