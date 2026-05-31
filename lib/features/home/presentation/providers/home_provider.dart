import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/post.dart';
import '../../data/sources/home_remote_source.dart';

part 'home_provider.g.dart';

@riverpod
class FeedNotifier extends _$FeedNotifier {
  int _page = 1;
  bool _hasMore = true;

  @override
  Future<List<Post>> build() async {
    _page = 1;
    _hasMore = true;
    return _fetchPage(1);
  }

  Future<List<Post>> _fetchPage(int page) async {
    final source = ref.read(homeRemoteSourceProvider);
    return source.getFeed(page: page);
  }

  Future<void> loadMore() async {
    if (!_hasMore || state.isLoading) return;
    final current = state.valueOrNull ?? [];
    _page++;
    final next = await _fetchPage(_page);
    if (next.isEmpty) _hasMore = false;
    state = AsyncData([...current, ...next]);
  }

  Future<void> refresh() async {
    _page = 1;
    _hasMore = true;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetchPage(1));
  }

  void toggleLike(String postId) {
    final posts = state.valueOrNull;
    if (posts == null) return;

    final source = ref.read(homeRemoteSourceProvider);
    final index = posts.indexWhere((p) => p.id == postId);
    if (index == -1) return;

    final post = posts[index];
    final nowLiked = !post.isLiked;

    // Optimistic update
    final updated = posts.toList();
    updated[index] = post.copyWith(
      isLiked: nowLiked,
      likesCount: nowLiked ? post.likesCount + 1 : post.likesCount - 1,
    );
    state = AsyncData(updated);

    // Fire and forget — revert on failure
    if (nowLiked) {
      source.likePost(postId).catchError((_) {
        final current = state.valueOrNull?.toList();
        if (current != null && current.length > index) {
          current[index] = post; // revert
          state = AsyncData(current);
        }
      });
    } else {
      source.unlikePost(postId).catchError((_) {
        final current = state.valueOrNull?.toList();
        if (current != null && current.length > index) {
          current[index] = post;
          state = AsyncData(current);
        }
      });
    }
  }

  void addPost(Post post) {
    final current = state.valueOrNull ?? [];
    state = AsyncData([post, ...current]);
  }
}

@riverpod
Future<QuickStats> myQuickStats(MyQuickStatsRef ref) async {
  final source = ref.watch(homeRemoteSourceProvider);
  return source.getMyStats();
}
