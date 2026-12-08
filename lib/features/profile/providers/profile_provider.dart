import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/profile_model.dart';
import '../models/social_link_model.dart';

class MyProfileNotifier extends StateNotifier<AsyncValue<ProfileModel?>> {
  final ApiClient _apiClient;

  MyProfileNotifier(this._apiClient) : super(const AsyncValue.loading()) {
    fetchProfile();
  }

  Future<void> fetchProfile() async {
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
    String? location,
    String? website,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (fullName != null) body['full_name'] = fullName.trim();
      if (bio != null) body['bio'] = bio.trim();
      if (avatarUrl != null) body['avatar_url'] = avatarUrl.trim();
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

  Future<bool> updateSocialLinks(List<SocialLinkModel> links) async {
    try {
      final body = {
        'links': links.map((l) => l.toJson()).toList(),
      };
      final response = await _apiClient.put(ApiConstants.mySocials, data: body);
      if (response.statusCode == 200) {
        // Refresh full profile after updating socials
        await fetchProfile();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}

final myProfileProvider =
    StateNotifierProvider<MyProfileNotifier, AsyncValue<ProfileModel?>>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return MyProfileNotifier(apiClient);
});

final publicProfileProvider =
    FutureProvider.family<ProfileModel, String>((ref, username) async {
  final apiClient = ref.watch(apiClientProvider);
  final response = await apiClient.get(ApiConstants.publicProfile(username));
  if (response.statusCode == 200) {
    return ProfileModel.fromJson(response.data as Map<String, dynamic>);
  }
  throw Exception('Profile not found for $username');
});
