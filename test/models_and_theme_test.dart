import 'package:flutter_test/flutter_test.dart';
import 'package:sora/core/theme/app_theme.dart';
import 'package:sora/features/profile/models/profile_model.dart';
import 'package:sora/features/profile/models/social_link_model.dart';
import 'package:sora/features/auth/models/user_model.dart';
import 'package:sora/features/bot/model/bot_model.dart';
import 'package:sora/features/contests/model/contest_model.dart';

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

    test('ContestModel & ContestReminderModel serialization', () {
      final start = DateTime.utc(2026, 12, 26, 14, 30);
      final end = DateTime.utc(2026, 12, 26, 16, 30);
      final json = {
        'id': 'c-1',
        'external_id': '999',
        'name': 'Codeforces Round 999',
        'platform': 'codeforces',
        'url': 'https://codeforces.com/contest/999',
        'start_time': start.toIso8601String(),
        'end_time': end.toIso8601String(),
        'duration_seconds': 7200,
        'source': 'fetched',
        'has_reminder': true,
        'remind_before_minutes': 30,
        'remind_at': start.subtract(const Duration(minutes: 30)).toIso8601String(),
      };

      final contest = ContestModel.fromJson(json);
      expect(contest.id, 'c-1');
      expect(contest.title, 'Codeforces Round 999');
      expect(contest.platform, ContestPlatform.codeforces);
      expect(contest.duration.inMinutes, 120);
      expect(contest.isScheduled, isTrue);
      expect(contest.reminderMinutesBefore, 30);
      expect(contest.isManual, isFalse);

      final reminder = ContestReminderModel.fromJson({
        'id': 'r-1',
        'contest_id': 'c-1',
        'remind_before_minutes': 30,
        'remind_at': start.subtract(const Duration(minutes: 30)).toIso8601String(),
        'notified': false,
        'contest': json,
      });
      expect(reminder.id, 'r-1');
      expect(reminder.contestId, 'c-1');
      expect(reminder.notified, isFalse);
      expect(reminder.contest.title, 'Codeforces Round 999');
    });

    test('ContestSyncResponse serialization', () {
      final sync = ContestSyncResponse.fromJson({
        'synced_at': '2026-12-25T12:00:00Z',
        'total': 12,
        'results': [
          {'platform': 'codeforces', 'fetched': 5, 'upserted': 5},
          {'platform': 'codechef', 'fetched': 0, 'upserted': 0, 'error': 'timeout'},
        ],
      });
      expect(sync.total, 12);
      expect(sync.results.length, 2);
      expect(sync.failedPlatforms, 1);
    });

    test('AiChatResponse & AiConversationDetail serialization', () {
      final convJson = {
        'id': 'conv-1',
        'title': 'Redis vs Postgres',
        'topic': 'system_design',
        'created_at': '2026-12-25T12:00:00Z',
        'updated_at': '2026-12-25T12:01:00Z',
      };
      final userMsgJson = {
        'id': 'm-1',
        'conversation_id': 'conv-1',
        'role': 'user',
        'content': 'Redis or Postgres for cache?',
        'created_at': '2026-12-25T12:00:00Z',
      };
      final assistantMsgJson = {
        'id': 'm-2',
        'conversation_id': 'conv-1',
        'role': 'assistant',
        'content': 'Use Redis for hot ephemeral caching.',
        'model': 'openai/gpt-oss-20b',
        'tokens_used': 120,
        'created_at': '2026-12-25T12:00:02Z',
      };

      final chat = AiChatResponse.fromJson({
        'conversation': convJson,
        'user_message': userMsgJson,
        'assistant_message': assistantMsgJson,
      });
      expect(chat.conversation.topic, AiTopic.systemDesign);
      expect(chat.userMessage.isUser, isTrue);
      expect(chat.assistantMessage.isUser, isFalse);
      expect(chat.assistantMessage.model, 'openai/gpt-oss-20b');

      final detail = AiConversationDetail.fromJson({
        'conversation': convJson,
        'messages': [userMsgJson, assistantMsgJson],
      });
      expect(detail.messages.length, 2);
      expect(detail.conversation.id, 'conv-1');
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
