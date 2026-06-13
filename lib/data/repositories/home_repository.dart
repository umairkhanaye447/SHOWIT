import 'abstract/i_home_repository.dart';
import '../services/home_service.dart';

/// Concrete implementation of [IHomeRepository].
/// Controllers depend on [IHomeRepository], never on this class directly.
class HomeRepository implements IHomeRepository {
  final HomeService service;

  HomeRepository(this.service);

  @override
  Future<dynamic> getCommunityPosts({
    required int page,
    int perPage = 15,
    String? search,
    String? tag,
    int? userId,
    String? sort,
  }) async {
    return service.getCommunityPosts(
      page: page,
      perPage: perPage,
      search: search,
      tag: tag,
      userId: userId,
      sort: sort,
    );
  }

  @override
  Future<dynamic> likePost(int id) => service.likePost(id);

  @override
  Future<dynamic> getFollowTalents({int limit = 10}) =>
      service.getFollowTalents(limit: limit);

  @override
  Future<dynamic> searchUsers({required String query, int perPage = 15}) =>
      service.searchUsers(query: query, perPage: perPage);

  @override
  Future<dynamic> followUser(int userId) => service.followUser(userId);

  @override
  Future<dynamic> unfollowUser(int userId) => service.unfollowUser(userId);

  @override
  Future<dynamic> pushPost(int id) => service.pushPost(id);

  @override
  Future<dynamic> unpushPost(int id) => service.unpushPost(id);
}
