class ApiConstants {
  static const String baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: 'http://10.0.12.221:27800/api/v1',
  );

  // Auth endpoints
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String me = '/auth/me';

  // Profile endpoints
  static const String myProfile = '/profiles/me';
  static const String myAvatar = '/profiles/me/avatar';
  static const String myBanner = '/profiles/me/banner';
  static const String mySocials = '/profiles/me/socials';
  static String mySocialLink(String platform) => '/profiles/me/socials/$platform';
  static String publicProfile(String username) => '/profiles/$username';
  static String profileFollow(String username) => '/profiles/$username/follow';
  static String profileFollowers(String username) => '/profiles/$username/followers';
  static String profileFollowing(String username) => '/profiles/$username/following';
  static String profileConnect(String username) => '/profiles/$username/connect';

  // Connections endpoints (LinkedIn-style mutual connections)
  static const String connections = '/connections';
  static const String connectionRequests = '/connections/requests';
  static String connectionAccept(String id) => '/connections/$id/accept';
  static String connectionReject(String id) => '/connections/$id/reject';
  static String connectionById(String id) => '/connections/$id';

  // User endpoints
  static const String userSearch = '/users/search';

  // Contest endpoints
  static const String contests = '/contests';
  static String contestById(String id) => '/contests/$id';
  static const String contestsSync = '/contests/sync';
  static String contestRemind(String id) => '/contests/$id/remind';
  static const String contestReminders = '/contests/reminders';
  static String ackContestReminder(String id) => '/contests/reminders/$id/ack';

  // AI Bot endpoints
  static const String aiChat = '/ai/chat';
  static const String aiConversations = '/ai/conversations';
  static String aiConversationById(String id) => '/ai/conversations/$id';

  // Posts & Media endpoints
  static const String posts = '/posts';
  static const String savedPosts = '/posts/saved';
  static const String postMedia = '/posts/media';
  static String postById(String id) => '/posts/$id';
  static String postLike(String id) => '/posts/$id/like';
  static String postSave(String id) => '/posts/$id/save';
  static String postShare(String id) => '/posts/$id/share';
  static String postReshare(String id) => '/posts/$id/reshare';
  static String postComments(String id) => '/posts/$id/comments';
  static String postCommentById(String postId, String commentId) =>
      '/posts/$postId/comments/$commentId';
  static String postCommentReplies(String postId, String commentId) =>
      '/posts/$postId/comments/$commentId/replies';

  /// Base server origin without trailing `/api/v1` (used for `/uploads/...`).
  static String get serverOrigin {
    final trimmed = baseUrl.replaceAll(RegExp(r'/+$'), '');
    if (trimmed.endsWith('/api/v1')) {
      return trimmed.substring(0, trimmed.length - '/api/v1'.length);
    }
    return trimmed;
  }

  /// Resolves relative media paths like `/uploads/abc.png` against server origin.
  static String resolveMediaUrl(String? rawUrl) {
    final url = (rawUrl ?? '').trim();
    if (url.isEmpty) return '';
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return url;
    }
    if (url.startsWith('/')) {
      return '$serverOrigin$url';
    }
    return '$serverOrigin/$url';
  }

  // Cloud / Deployment provider endpoint
  static const String cloudProvider = '/cloud/provider';

  // GitHub connection endpoints
  static const String githubAuthUrl = '/github/auth-url';
  static const String githubCallback = '/github/callback';
  static const String githubConnect = '/github/connect';
  static const String githubStatus = '/github/status';
  static const String githubRepos = '/github/repos';
  static const String githubDisconnect = '/github';

  // Projects & Deployments endpoints
  static const String projects = '/projects';
  static String projectById(String id) => '/projects/$id';
  static String projectDeploy(String id) => '/projects/$id/deploy';
  static String projectDeployments(String id) => '/projects/$id/deployments';
  static String deploymentById(String id) => '/deployments/$id';
  static String deploymentCancel(String id) => '/deployments/$id/cancel';
}
