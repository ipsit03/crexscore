/// App-wide constants
abstract class AppConstants {
  // App info
  static const String appName = 'CrexScore';
  static const String appVersion = '1.0.0';

  // API
  static const String baseUrl = 'http://localhost:3000/api/v1';
  static const String socketUrl = 'http://localhost:3000';
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // Auth
  static const String tokenKey = 'crex_access_token';
  static const String refreshTokenKey = 'crex_refresh_token';
  static const String userKey = 'crex_user';
  static const int tokenExpiryDays = 7;

  // Hive boxes
  static const String userBox = 'users';
  static const String matchBox = 'matches';
  static const String teamBox = 'teams';
  static const String tournamentBox = 'tournaments';
  static const String postBox = 'posts';
  static const String pendingSyncBox = 'pending_sync';
  static const String cachedScorecardBox = 'scorecards';

  // Pagination
  static const int defaultPageSize = 20;
  static const int feedPageSize = 10;

  // Match defaults
  static const int defaultT10Overs = 10;
  static const int defaultT20Overs = 20;
  static const int defaultODIOvers = 50;
  static const int maxPlayersPerTeam = 11;
  static const int minPlayersToStart = 7;

  // Image
  static const double maxImageSizeMB = 5.0;
  static const double profileImageSize = 400.0;
  static const String cloudinaryCloudName = 'crexscore';
  static const String cloudinaryUploadPreset = 'crexscore_unsigned';

  // UI
  static const double cardRadius = 16.0;
  static const double buttonRadius = 12.0;
  static const double inputRadius = 12.0;
  static const double chipRadius = 20.0;
  static const double bottomNavHeight = 72.0;
  static const double scoringButtonSize = 72.0;

  // Animations
  static const Duration fastAnimation = Duration(milliseconds: 150);
  static const Duration normalAnimation = Duration(milliseconds: 300);
  static const Duration slowAnimation = Duration(milliseconds: 600);
  static const Duration pageTransition = Duration(milliseconds: 400);

  // Scoring
  static const List<int> standardRunValues = [0, 1, 2, 3, 4, 6];
  static const List<String> dismissalTypes = [
    'Bowled',
    'Caught',
    'LBW',
    'Run Out',
    'Stumped',
    'Hit Wicket',
    'Retired Hurt',
    'Obstructing the field',
  ];

  // Match types
  static const String matchTypeT10 = 'T10';
  static const String matchTypeT20 = 'T20';
  static const String matchTypeODI = 'ODI';
  static const String matchTypeCustom = 'Custom';

  // Player roles
  static const List<String> playerRoles = [
    'Batsman',
    'Bowler',
    'All-Rounder',
    'Wicket-Keeper',
    'Wicket-Keeper Batsman',
  ];

  // Achievement IDs
  static const String achievementCentury = 'century';
  static const String achievementHalfCentury = 'half_century';
  static const String achievementFiveWickets = 'five_wickets';
  static const String achievementMVP = 'mvp';
  static const String achievementOrangeCap = 'orange_cap';
  static const String achievementPurpleCap = 'purple_cap';
  static const String achievementWinningCaptain = 'winning_captain';
  static const String achievementHattrick = 'hattrick';
}
