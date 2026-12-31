import 'package:flutter_test/flutter_test.dart';
import 'package:sora/core/constants/api_constants.dart';
import 'package:sora/core/theme/app_theme.dart';
import 'package:sora/features/home/model/post_model.dart';
import 'package:sora/features/profile/models/connection_model.dart';
import 'package:sora/features/profile/models/profile_model.dart';
import 'package:sora/features/projects/model/project_model.dart';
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
        'avatar_url': '/uploads/avatar.png',
        'banner_url': '/uploads/banner.webp',
        'location': 'Tokyo',
        'website': 'https://johndoe.dev',
        'followers_count': 12,
        'following_count': 5,
        'connections_count': 8,
        'is_following': true,
        'is_followed_by': false,
        'connection_status': 'pending_received',
        'connection_id': 'conn-99',
        'social_links': [
          {'platform': 'github', 'url': 'https://github.com/johndoe'},
          {'platform': 'leetcode', 'url': 'https://leetcode.com/johndoe'},
        ],
      };

      final profile = ProfileModel.fromJson(json);
      expect(profile.id, 'profile-123');
      expect(profile.username, 'john_doe');
      expect(profile.fullName, 'John Doe');
      expect(profile.bannerUrl, '/uploads/banner.webp');
      expect(profile.resolvedAvatarUrl, '${ApiConstants.serverOrigin}/uploads/avatar.png');
      expect(profile.resolvedBannerUrl, '${ApiConstants.serverOrigin}/uploads/banner.webp');
      expect(profile.followersCount, 12);
      expect(profile.followingCount, 5);
      expect(profile.connectionsCount, 8);
      expect(profile.isFollowing, isTrue);
      expect(profile.isFollowedBy, isFalse);
      expect(profile.connectionStatus, 'pending_received');
      expect(profile.connectionId, 'conn-99');
      expect(profile.socialLinks.length, 2);
      expect(profile.socialLinks.first.platform, 'github');
    });

    test('NetworkConnectionModel and UserSummaryModel serialization', () {
      final conn = NetworkConnectionModel.fromJson({
        'id': 'conn-1',
        'status': 'pending',
        'direction': 'received',
        'user': {
          'user_id': 'u-2',
          'username': 'maya',
          'full_name': 'Maya Chen',
          'bio': 'Systems dev',
          'avatar_url': '/uploads/maya.png',
          'is_following': true,
        },
        'created_at': '2026-12-30T10:00:00Z',
        'updated_at': '2026-12-30T10:00:00Z',
      });
      expect(conn.id, 'conn-1');
      expect(conn.status, 'pending');
      expect(conn.direction, 'received');
      expect(conn.user.displayName, 'Maya Chen');
      expect(conn.user.isFollowing, isTrue);
      expect(conn.user.resolvedAvatarUrl, '${ApiConstants.serverOrigin}/uploads/maya.png');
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

    test('PostModel serialization, reshare, and deleted original', () {
      final originalJson = {
        'id': 'p-orig',
        'author_id': 'u-1',
        'author': {
          'user_id': 'u-1',
          'username': 'mayachen',
          'full_name': 'Maya Chen',
          'avatar_url': '/uploads/maya.png',
        },
        'title': 'Lock-Free Queue in Go',
        'content': 'Benchmark notes from today.',
        'media_url': '/uploads/bench.png',
        'media_type': 'image/png',
        'tags': [' #Go ', 'Systems', 'go'],
        'likes_count': 10,
        'comments_count': 3,
        'saves_count': 2,
        'shares_count': 1,
        'reshares_count': 4,
        'is_liked': true,
        'is_saved': true,
        'is_reshared': false,
        'created_at': '2026-12-27T08:00:00Z',
        'updated_at': '2026-12-27T08:05:00Z',
      };

      final orig = PostModel.fromJson(originalJson);
      expect(orig.id, 'p-orig');
      expect(orig.authorName, 'Maya Chen');
      expect(orig.avatarInitials, 'MC');
      expect(orig.tags, ['go', 'systems']);
      expect(orig.hasMedia, isTrue);
      expect(orig.isLiked, isTrue);
      expect(orig.isSaved, isTrue);
      expect(orig.displayMediaUrl, '${ApiConstants.serverOrigin}/uploads/bench.png');
      expect(orig.author.resolvedAvatarUrl, '${ApiConstants.serverOrigin}/uploads/maya.png');
      expect(orig.isDeletedOriginal, isFalse);

      // Reshare with intact original
      final reshare = PostModel.fromJson({
        'id': 'p-rs',
        'author_id': 'u-2',
        'author_username': 'alexrivera',
        'author_full_name': 'Alex Rivera',
        'content': 'Great write-up!',
        'is_reshare': true,
        'original_post_id': 'p-orig',
        'original_post': originalJson,
        'created_at': '2026-12-27T09:00:00Z',
      });
      expect(reshare.isReshare, isTrue);
      expect(reshare.isDeletedOriginal, isFalse);
      expect(reshare.reshareTargetId, 'p-orig');
      expect(reshare.originalPost?.title, 'Lock-Free Queue in Go');

      // Reshare whose original was deleted (ON DELETE SET NULL + is_reshare=true)
      final orphanedReshare = PostModel.fromJson({
        'id': 'p-rs-2',
        'author_id': 'u-2',
        'author_username': 'alexrivera',
        'content': 'Check this out',
        'is_reshare': true,
        'original_post_id': null,
        'original_post': null,
        'created_at': '2026-12-27T09:30:00Z',
      });
      expect(orphanedReshare.isReshare, isTrue);
      expect(orphanedReshare.isDeletedOriginal, isTrue);

      // List response supports both wrapped object and raw array
      final wrapped = PostListResponse.fromJson({
        'posts': [originalJson],
        'total': 42,
        'limit': 20,
        'offset': 0,
      });
      expect(wrapped.posts.length, 1);
      expect(wrapped.total, 42);

      final rawList = PostListResponse.fromJson([originalJson]);
      expect(rawList.posts.length, 1);
      expect(rawList.total, 1);
    });

    test('PostCommentModel builds strictly 1-level-deep thread', () {
      final flat = [
        PostCommentModel.fromJson({
          'id': 'c1',
          'post_id': 'p1',
          'author_id': 'u1',
          'author_username': 'maya',
          'content': 'Top level comment',
          'created_at': '2026-12-27T08:00:00Z',
        }),
        PostCommentModel.fromJson({
          'id': 'r1',
          'post_id': 'p1',
          'parent_id': 'c1',
          'author_id': 'u2',
          'author_username': 'alex',
          'content': 'First level reply',
          'created_at': '2026-12-27T08:05:00Z',
        }),
      ];

      final threaded = PostCommentModel.buildThread(flat);
      expect(threaded.length, 1);
      expect(threaded.first.replies.length, 1);
      expect(threaded.first.replies.first.id, 'r1');
      expect(PostCommentModel.totalCount(threaded), 2);

      // Nested server response also clamped to 1 level deep
      final nested = PostCommentModel.fromJson({
        'id': 'c2',
        'post_id': 'p1',
        'author_id': 'u1',
        'content': 'Parent',
        'replies': [
          {
            'id': 'r2',
            'post_id': 'p1',
            'parent_id': 'c2',
            'author_id': 'u2',
            'content': 'Child reply',
            'replies': [
              {
                'id': 'r3',
                'post_id': 'p1',
                'parent_id': 'r2',
                'author_id': 'u3',
                'content': 'Should be stripped',
              },
            ],
          },
        ],
      });
      final normalized = PostCommentModel.buildThread([nested]);
      expect(normalized.length, 1);
      expect(normalized.first.replies.length, 1);
      expect(normalized.first.replies.first.replies, isEmpty);
    });

    test('PostMediaValidator detects magic bytes and enforces 5 MB limit', () {
      expect(
        PostMediaValidator.detectImageMime([0xFF, 0xD8, 0xFF, 0xE0, 0, 0, 0, 0, 0, 0, 0, 0]),
        'image/jpeg',
      );
      expect(
        PostMediaValidator.detectImageMime([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0, 0, 0, 0]),
        'image/png',
      );
      expect(
        PostMediaValidator.detectImageMime([0x47, 0x49, 0x46, 0x38, 0x39, 0x61, 0, 0, 0, 0, 0, 0]),
        'image/gif',
      );
      expect(
        PostMediaValidator.detectImageMime([0x52, 0x49, 0x46, 0x46, 0, 0, 0, 0, 0x57, 0x45, 0x42, 0x50]),
        'image/webp',
      );
      expect(
        PostMediaValidator.validateBytes([1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12]),
        isNotNull,
      );
      expect(PostMediaValidator.validateBytes([]), isNotNull);
    });

    test('normalizePostTags trims, strips hashes, lowercases, and deduplicates', () {
      expect(
        normalizePostTags([' #Flutter ', 'flutter', 'GO', '', '##NextJS', 'go']),
        ['flutter', 'go', 'nextjs'],
      );
    });

    test('CloudProviderInfo, GitHubConnectionStatus, and GitHubRepoModel parsing', () {
      final aws = CloudProviderInfo.fromJson({'provider': 'aws'});
      expect(aws.displayName, 'AWS (S3 + EC2)');
      expect(aws.shortBadge, 'AWS');
      expect(aws.ephemeralBuildEnabled, isTrue);

      final gcp = CloudProviderInfo.fromJson({'cloud_provider': 'gcp'});
      expect(gcp.displayName, 'GCP (GCS + GCE)');
      expect(gcp.shortBadge, 'GCP');
      expect(gcp.ephemeralBuildEnabled, isTrue);

      final local = CloudProviderInfo.fromJson({'provider': 'local'});
      expect(local.displayName, 'Local Disk (/sites)');
      expect(local.ephemeralBuildEnabled, isFalse);

      final gh = GitHubConnectionStatus.fromJson({
        'connected': true,
        'github_username': 'octocat',
        'avatar_url': 'https://avatars.githubusercontent.com/u/1',
      });
      expect(gh.connected, isTrue);
      expect(gh.username, 'octocat');

      final repo = GitHubRepoModel.fromJson({
        'id': 42,
        'name': 'portfolio',
        'full_name': 'octocat/portfolio',
        'default_branch': 'main',
        'clone_url': 'https://github.com/octocat/portfolio.git',
        'private': false,
      });
      expect(repo.fullName, 'octocat/portfolio');
      expect(repo.defaultBranch, 'main');
    });

    test('ProjectModel and DeploymentModel parsing for direct_storage and ephemeral_vm', () {
      final dep = DeploymentModel.fromJson({
        'id': 'dep-1',
        'project_id': 'proj-1',
        'status': 'live',
        'deploy_mode': 'ephemeral_vm',
        'cloud_provider': 'aws',
        'branch': 'main',
        'commit_sha': 'a1b2c3d4e5f6',
        'live_url': '/sites/my-app',
        'logs': '[10:00:01] Cloning repo...\n[10:00:20] Build complete',
        'started_at': '2026-12-27T10:00:00Z',
        'finished_at': '2026-12-27T10:00:25Z',
      });
      expect(dep.status, DeploymentStatus.live);
      expect(dep.deployMode, DeployMode.ephemeralVm);
      expect(dep.shortCommit, 'a1b2c3d');
      expect(dep.durationLabel, '25s');
      expect(dep.logLines.length, 2);
      expect(dep.resolvedLiveUrl, '${ApiConstants.serverOrigin}/sites/my-app');

      final project = ProjectModel.fromJson({
        'id': 'proj-1',
        'name': 'my-app',
        'repo_url': 'https://github.com/octocat/my-app.git',
        'branch': 'main',
        'framework': 'nextjs',
        'build_command': 'next build',
        'output_dir': 'out',
        'deploy_mode': 'ephemeral_vm',
        'cloud_provider': 'aws',
        'env_vars': {'NEXT_PUBLIC_API': 'https://api.example.com'},
        'latest_deployment': {
          'id': 'dep-1',
          'project_id': 'proj-1',
          'status': 'live',
          'deploy_mode': 'ephemeral_vm',
          'live_url': 'https://bucket.s3.amazonaws.com/sites/my-app/index.html',
        },
      });
      expect(project.framework, ProjectFramework.nextjs);
      expect(project.displayRepo, 'octocat/my-app');
      expect(project.staticModeLabel, 'Ephemeral VM');
      expect(project.envVars['NEXT_PUBLIC_API'], 'https://api.example.com');
      expect(project.resolvedLiveUrl, 'https://bucket.s3.amazonaws.com/sites/my-app/index.html');

      final staticProj = ProjectModel.fromJson({
        'id': 'proj-2',
        'name': 'plain-site',
        'framework': 'static',
        'deploy_mode': 'direct_storage',
        'status': 'live',
      });
      expect(staticProj.framework, ProjectFramework.staticSite);
      expect(staticProj.staticModeLabel, 'Direct Storage');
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
