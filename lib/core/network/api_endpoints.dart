/// All API endpoint paths — single source of truth
abstract class ApiEndpoints {
  // Auth
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';
  static const String refreshToken = '/auth/refresh';
  static const String logout = '/auth/logout';
  static const String verifyEmail = '/auth/verify-email';

  // Users
  static const String me = '/users/me';
  static const String updateProfile = '/users/me';
  static const String uploadProfilePicture = '/users/me/picture';
  static String userById(String id) => '/users/$id';
  static String followUser(String id) => '/users/$id/follow';
  static String unfollowUser(String id) => '/users/$id/unfollow';
  static String userFollowers(String id) => '/users/$id/followers';
  static String userFollowing(String id) => '/users/$id/following';

  // Teams
  static const String teams = '/teams';
  static const String createTeam = '/teams';
  static String teamById(String id) => '/teams/$id';
  static String teamPlayers(String id) => '/teams/$id/players';
  static String addPlayer(String id) => '/teams/$id/players';
  static String removePlayer(String teamId, String userId) =>
      '/teams/$teamId/players/$userId';

  // Matches
  static const String matches = '/matches';
  static const String createMatch = '/matches';
  static String matchById(String id) => '/matches/$id';
  static String matchScorecard(String id) => '/matches/$id/scorecard';
  static String matchInnings(String id) => '/matches/$id/innings';
  static String recordBall(String id) => '/matches/$id/ball';
  static String undoBall(String id) => '/matches/$id/ball/undo';
  static String endInnings(String id) => '/matches/$id/innings/end';
  static String declareResult(String id) => '/matches/$id/result';

  // Tournaments
  static const String tournaments = '/tournaments';
  static const String createTournament = '/tournaments';
  static String tournamentById(String id) => '/tournaments/$id';
  static String tournamentFixtures(String id) => '/tournaments/$id/fixtures';
  static String tournamentPoints(String id) => '/tournaments/$id/points';
  static String tournamentStats(String id) => '/tournaments/$id/stats';
  static String joinTournament(String id) => '/tournaments/$id/join';

  // Posts (Social Feed)
  static const String feed = '/posts/feed';
  static const String posts = '/posts';
  static const String createPost = '/posts';
  static String postById(String id) => '/posts/$id';
  static String likePost(String id) => '/posts/$id/like';
  static String unlikePost(String id) => '/posts/$id/unlike';
  static String postComments(String id) => '/posts/$id/comments';
  static String addComment(String id) => '/posts/$id/comments';

  // Stats
  static const String globalStats = '/stats';
  static String playerStats(String userId) => '/stats/player/$userId';
  static String playerCareer(String userId) => '/stats/player/$userId/career';
  static const String leaderboard = '/stats/leaderboard';
  static String tournamentLeaderboard(String id) =>
      '/tournaments/$id/leaderboard';

  // Notifications
  static const String notifications = '/notifications';
  static String markRead(String id) => '/notifications/$id/read';
  static const String markAllRead = '/notifications/read-all';

  // Achievements
  static const String achievements = '/achievements';
  static String userAchievements(String userId) =>
      '/achievements/user/$userId';

  // Upload
  static const String uploadImage = '/upload/image';
}
