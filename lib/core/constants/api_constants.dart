class ApiConstants {
  static const String baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: 'http://10.28.45.235:27800/api/v1',
  );

  // Auth endpoints
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String me = '/auth/me';

  // Profile endpoints
  static const String myProfile = '/profiles/me';
  static const String mySocials = '/profiles/me/socials';
  static String publicProfile(String username) => '/profiles/$username';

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
}
