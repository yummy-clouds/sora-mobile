import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../auth/providers/auth_provider.dart';
import '../../home/model/post_model.dart';
import '../models/profile_model.dart';
import '../models/social_link_model.dart';

class MyProfileNotifier extends StateNotifier<AsyncValue<ProfileModel?>> {
  final ApiClient _apiClient;
  final bool _isDemo;

  MyProfileNotifier(this._apiClient, {this._isDemo = false})
      : super(const AsyncValue.loading()) {
    fetchProfile();
  }

  static final ProfileModel _demoProfile = ProfileModel(
    id: 'demo-profile',
    userId: 'demo-user',
    username: 'alexrivera',
    fullName: 'Alex Rivera',
    bio:
        'Full-stack developer building fast Flutter apps, static React/Next.js web tools, and competitive programming utilities.',
    avatarUrl: '',
    bannerUrl: '',
    location: 'Bengaluru, India',
    website: 'https://alexrivera.sora.app',
    socialLinks: [
      SocialLinkModel(platform: 'github', url: 'https://github.com/alexrivera'),
      SocialLinkModel(platform: 'leetcode', url: 'https://leetcode.com/alex_rivera'),
      SocialLinkModel(platform: 'codeforces', url: 'https://codeforces.com/profile/arivera_cf'),
      SocialLinkModel(platform: 'linkedin', url: 'https://linkedin.com/in/alex-rivera-dev'),
    ],
  );

  Future<void> fetchProfile() async {
    if (_isDemo) {
      state = AsyncValue.data(_demoProfile);
      return;
    }
    state = const AsyncValue.loading();
    try {
      final response = await _apiClient.get(ApiConstants.myProfile);
      if (response.statusCode == 200) {
        final profile = ProfileModel.fromJson(response.data as Map<String, dynamic>);
        state = AsyncValue.data(profile);
      } else {
        state = AsyncValue.error('Failed to load profile', StackTrace.current);
      }
    } catch (e, st) {
      state = AsyncValue.error(ApiClient.getErrorMessage(e), st);
    }
  }

  Future<bool> updateProfile({
    String? fullName,
    String? bio,
    String? avatarUrl,
    String? bannerUrl,
    String? location,
    String? website,
  }) async {
    if (_isDemo) {
      final current = state.valueOrNull ?? _demoProfile;
      state = AsyncValue.data(
        current.copyWith(
          fullName: fullName?.trim(),
          bio: bio?.trim(),
          avatarUrl: avatarUrl?.trim(),
          bannerUrl: bannerUrl?.trim(),
          location: location?.trim(),
          website: website?.trim(),
        ),
      );
      return true;
    }
    try {
      final body = <String, dynamic>{};
      if (fullName != null) body['full_name'] = fullName.trim();
      if (bio != null) body['bio'] = bio.trim();
      if (avatarUrl != null) body['avatar_url'] = avatarUrl.trim();
      if (bannerUrl != null) body['banner_url'] = bannerUrl.trim();
      if (location != null) body['location'] = location.trim();
      if (website != null) body['website'] = website.trim();

      final response = await _apiClient.put(ApiConstants.myProfile, data: body);
      if (response.statusCode == 200) {
        final updated = ProfileModel.fromJson(response.data as Map<String, dynamic>);
        state = AsyncValue.data(updated);
        return true;
      }
      return false;
    } catch (e, st) {
      state = AsyncValue.error(ApiClient.getErrorMessage(e), st);
      return false;
    }
  }

  Future<(String?, String?)> uploadAvatarFile(String filePath) {
    return _uploadProfileImage(
      filePath: filePath,
      endpoint: ApiConstants.myAvatar,
      responseKey: 'avatar_url',
      isBanner: false,
    );
  }

  Future<(String?, String?)> uploadBannerFile(String filePath) {
    return _uploadProfileImage(
      filePath: filePath,
      endpoint: ApiConstants.myBanner,
      responseKey: 'banner_url',
      isBanner: true,
    );
  }

  Future<(String?, String?)> _uploadProfileImage({
    required String filePath,
    required String endpoint,
    required String responseKey,
    required bool isBanner,
  }) async {
    final cleaned = filePath.trim();
    if (cleaned.isEmpty) {
      return (null, 'Enter a local image file path to upload.');
    }

    final file = File(cleaned);
    if (!await file.exists()) {
      return (null, 'File not found: $cleaned');
    }

    final bytes = await file.readAsBytes();
    final validationError = PostMediaValidator.validateBytes(bytes);
    if (validationError != null) {
      return (null, validationError);
    }

    final mime = PostMediaValidator.detectImageMime(bytes) ?? 'image/png';
    final parts = mime.split('/');
    final filename = cleaned.split(RegExp(r'[/\\]')).last;

    if (_isDemo) {
      final url =
          'https://picsum.photos/seed/${DateTime.now().millisecondsSinceEpoch}/${isBanner ? "1200/400" : "400/400"}';
      final current = state.valueOrNull ?? _demoProfile;
      state = AsyncValue.data(
        isBanner ? current.copyWith(bannerUrl: url) : current.copyWith(avatarUrl: url),
      );
      return (url, null);
    }

    try {
      final formData = FormData.fromMap({
        'file': MultipartFile.fromBytes(
          bytes,
          filename: filename.isEmpty ? (isBanner ? 'banner.png' : 'avatar.png') : filename,
          contentType: DioMediaType(parts[0], parts[1]),
        ),
      });

      final response = await _apiClient.postMultipart(endpoint, formData: formData);
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data is Map<String, dynamic>
            ? response.data as Map<String, dynamic>
            : <String, dynamic>{};
        final url = (data[responseKey] as String?) ?? (data['media_url'] as String?) ?? '';
        if (url.isEmpty) {
          return (null, 'Server did not return an uploaded image URL.');
        }
        final current = state.valueOrNull;
        if (current != null) {
          state = AsyncValue.data(
            isBanner ? current.copyWith(bannerUrl: url) : current.copyWith(avatarUrl: url),
          );
        }
        return (url, null);
      }
      return (null, 'Failed to upload image.');
    } catch (e) {
      return (null, ApiClient.getErrorMessage(e));
    }
  }

  Future<bool> updateSocialLinks(List<SocialLinkModel> links) async {
    if (_isDemo) {
      final current = state.valueOrNull ?? _demoProfile;
      state = AsyncValue.data(current.copyWith(socialLinks: links));
      return true;
    }
    try {
      final body = {
        'links': links.map((l) => l.toJson()).toList(),
      };
      final response = await _apiClient.put(ApiConstants.mySocials, data: body);
      if (response.statusCode == 200) {
        await fetchProfile();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<(SocialLinkModel?, String?)> upsertSocialLink(SocialLinkModel link) async {
    final platform = link.platform.trim().toLowerCase();
    final url = link.url.trim();
    if (_isDemo) {
      final current = state.valueOrNull ?? _demoProfile;
      final updated = [...current.socialLinks]
        ..removeWhere((l) => l.platform.toLowerCase() == platform)
        ..add(SocialLinkModel(platform: platform, url: url));
      state = AsyncValue.data(current.copyWith(socialLinks: updated));
      return (SocialLinkModel(platform: platform, url: url), null);
    }
    try {
      final response = await _apiClient.post(
        ApiConstants.mySocials,
        data: {'platform': platform, 'url': url},
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        final saved = SocialLinkModel.fromJson(response.data as Map<String, dynamic>);
        final current = state.valueOrNull;
        if (current != null) {
          final updated = [...current.socialLinks]
            ..removeWhere((l) => l.platform.toLowerCase() == saved.platform.toLowerCase())
            ..add(saved);
          updated.sort((a, b) => a.platform.compareTo(b.platform));
          state = AsyncValue.data(current.copyWith(socialLinks: updated));
        }
        return (saved, null);
      }
      return (null, 'Failed to save link.');
    } catch (e) {
      return (null, ApiClient.getErrorMessage(e));
    }
  }

  Future<String?> deleteSocialLink(String platform) async {
    final clean = platform.trim().toLowerCase();
    if (_isDemo) {
      final current = state.valueOrNull ?? _demoProfile;
      final updated = current.socialLinks
          .where((l) => l.platform.toLowerCase() != clean)
          .toList();
      state = AsyncValue.data(current.copyWith(socialLinks: updated));
      return null;
    }
    try {
      final response = await _apiClient.delete(ApiConstants.mySocialLink(clean));
      if (response.statusCode == 200) {
        final current = state.valueOrNull;
        if (current != null) {
          final updated = current.socialLinks
              .where((l) => l.platform.toLowerCase() != clean)
              .toList();
          state = AsyncValue.data(current.copyWith(socialLinks: updated));
        }
        return null;
      }
      return 'Failed to delete link.';
    } catch (e) {
      return ApiClient.getErrorMessage(e);
    }
  }
}

final myProfileProvider =
    StateNotifierProvider<MyProfileNotifier, AsyncValue<ProfileModel?>>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  final isDemo = ref.watch(demoModeProvider);
  return MyProfileNotifier(apiClient, isDemo: isDemo);
});

final publicProfileProvider =
    FutureProvider.family<ProfileModel, String>((ref, username) async {
  final isDemo = ref.watch(demoModeProvider);
  if (isDemo) {
    return ProfileModel(
      id: 'demo-$username',
      userId: 'user-$username',
      username: username,
      fullName: username[0].toUpperCase() + username.substring(1),
      bio: 'Developer on Sora exploring static web deployments and competitive programming.',
      avatarUrl: '',
      bannerUrl: '',
      location: 'Remote',
      website: 'https://$username.sora.app',
      socialLinks: [
        SocialLinkModel(platform: 'github', url: 'https://github.com/$username'),
        SocialLinkModel(platform: 'linkedin', url: 'https://linkedin.com/in/$username'),
      ],
    );
  }

  final apiClient = ref.watch(apiClientProvider);
  final response = await apiClient.get(ApiConstants.publicProfile(username));
  if (response.statusCode == 200) {
    return ProfileModel.fromJson(response.data as Map<String, dynamic>);
  }
  throw Exception('Profile not found for $username');
});
