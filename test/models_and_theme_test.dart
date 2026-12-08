import 'package:flutter_test/flutter_test.dart';
import 'package:sora/core/theme/app_theme.dart';
import 'package:sora/features/profile/models/profile_model.dart';
import 'package:sora/features/profile/models/social_link_model.dart';
import 'package:sora/features/auth/models/user_model.dart';

void main() {
  group('Model Serialization Tests', () {
    test('SocialLinkModel serialization', () {
      final json = {'platform': 'github', 'url': 'https://github.com/developer'};
      final model = SocialLinkModel.fromJson(json);

      expect(model.platform, 'github');
      expect(model.url, 'https://github.com/developer');
      expect(model.toJson(), json);
    });

    test('ProfileModel serialization', () {
      final json = {
        'id': 'profile-123',
        'user_id': 'user-123',
        'username': 'john_doe',
        'full_name': 'John Doe',
        'bio': 'Software Engineer',
        'avatar_url': 'https://example.com/avatar.png',
        'location': 'Tokyo',
        'website': 'https://johndoe.dev',
        'social_links': [
          {'platform': 'github', 'url': 'https://github.com/johndoe'},
          {'platform': 'leetcode', 'url': 'https://leetcode.com/johndoe'},
        ],
      };

      final profile = ProfileModel.fromJson(json);
      expect(profile.id, 'profile-123');
      expect(profile.username, 'john_doe');
      expect(profile.fullName, 'John Doe');
      expect(profile.socialLinks.length, 2);
      expect(profile.socialLinks.first.platform, 'github');
    });

    test('UserModel serialization', () {
      final json = {
        'id': 'u-1',
        'email': 'user@example.com',
        'profile': {
          'id': 'p-1',
          'user_id': 'u-1',
          'username': 'user1',
          'full_name': 'User One',
          'bio': '',
          'avatar_url': '',
          'location': '',
          'website': '',
          'social_links': [],
        },
      };

      final user = UserModel.fromJson(json);
      expect(user.id, 'u-1');
      expect(user.email, 'user@example.com');
      expect(user.profile?.username, 'user1');
    });
  });

  group('Theme Tests', () {
    test('AppTheme loads correctly', () {
      final theme = AppTheme.lightTheme;
      expect(theme.useMaterial3, isTrue);
      expect(theme.colorScheme.primary, AppTheme.primaryColor);
    });
  });
}
