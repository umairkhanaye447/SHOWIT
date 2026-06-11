

import '../services/home_service.dart';

class HomeRepository {
  final HomeService service;

  HomeRepository(this.service);

  Future<dynamic> getCommunityPosts({
    required int page,
    int perPage = 15,
    String? search,
    String? tag,
    int? userId,
    String? sort,
  }) async {
    final response = await service.getCommunityPosts(
      page: page,
      perPage: perPage,
      search: search,
      tag: tag,
      userId: userId,
      sort: sort,
    );

    return response;
  }

  Future likePost(int id) async {
    final response = await service.likePost(id);
    return response;
  }
  Future getFollowTalents({
    int limit = 10,
  }) async {
    return await service.getFollowTalents(
      limit: limit,
    );
  }
  Future searchUsers({
    required String query,
    int perPage = 15,
  }) async {
    return await service.searchUsers(
      query: query,
      perPage: perPage,
    );
  }
  Future followUser(int userId) async {
    return await service.followUser(userId);
  }

  Future unfollowUser(int userId) async {
    return await service.unfollowUser(userId);
  }
  Future pushPost(int id) async {
    return await service.pushPost(id);
  }

  Future unpushPost(int id) async {
    return await service.unpushPost(id);
  }

}
