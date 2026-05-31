import 'package:freezed_annotation/freezed_annotation.dart';

part 'post.freezed.dart';
part 'post.g.dart';

enum PostType { achievement, matchResult, photo, tournamentWin, update }

@freezed
class Post with _$Post {
  const factory Post({
    required String id,
    required String authorId,
    required String authorUsername,
    String? authorProfilePicture,
    required String content,
    @Default(PostType.update) PostType type,
    List<String>? imageUrls,
    String? matchId,
    String? tournamentId,
    String? achievementId,
    @Default(0) int likesCount,
    @Default(0) int commentsCount,
    @Default(false) bool isLiked,
    DateTime? createdAt,
  }) = _Post;

  factory Post.fromJson(Map<String, dynamic> json) => _$PostFromJson(json);
}

@freezed
class Comment with _$Comment {
  const factory Comment({
    required String id,
    required String authorId,
    required String authorUsername,
    String? authorProfilePicture,
    required String content,
    DateTime? createdAt,
  }) = _Comment;

  factory Comment.fromJson(Map<String, dynamic> json) => _$CommentFromJson(json);
}

@freezed
class QuickStats with _$QuickStats {
  const factory QuickStats({
    @Default(0) int matchesPlayed,
    @Default(0) int totalRuns,
    @Default(0) int wickets,
    @Default(0.0) double strikeRate,
    @Default(0.0) double battingAverage,
    @Default(0) int highestScore,
    @Default('0/0') String bestBowling,
  }) = _QuickStats;

  factory QuickStats.fromJson(Map<String, dynamic> json) =>
      _$QuickStatsFromJson(json);
}
