/// Abstract interface for the home / feed data source.
///
/// All controllers (HomeController, ExploreController, PinterestDetailController)
/// depend on THIS interface — never on the concrete HomeRepository.
/// This satisfies the Dependency-Inversion Principle (SOLID – D).
abstract interface class IHomeRepository {
  /// Fetch paginated community posts.
  Future<dynamic> getCommunityPosts({
    required int page,
    int perPage = 15,
    String? search,
    String? tag,
    int? userId,
    String? sort,
  });

  /// Toggle like on a post.
  Future<dynamic> likePost(int id);

  /// Fetch suggested talents to follow.
  Future<dynamic> getFollowTalents({int limit = 10});

  /// Search users by query string.
  Future<dynamic> searchUsers({required String query, int perPage = 15});

  /// Follow a user.
  Future<dynamic> followUser(int userId);

  /// Unfollow a user.
  Future<dynamic> unfollowUser(int userId);

  /// Push a post to boost its visibility.
  Future<dynamic> pushPost(int id);

  /// Remove a push from a post.
  Future<dynamic> unpushPost(int id);
}
