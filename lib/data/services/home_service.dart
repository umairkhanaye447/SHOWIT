


import 'package:showit/core/network/api_client.dart';
import 'package:showit/core/network/api_endpoints.dart';

class HomeService {
  final ApiClient apiClient;

  HomeService(this.apiClient);

  Future<dynamic> getCommunityPosts({
    required int page,
    int perPage = 15,
    String? search,
    String? tag,
    int? userId,
    String? sort,
  }) async {
    final Map<String, dynamic> query = {
      "page": page,
      "per_page": perPage,
    };

    /// Optional filters
    if (search != null && search.isNotEmpty) {
      query["search"] = search;
    }

    if (tag != null && tag.isNotEmpty) {
      query["tag"] = tag;
    }

    if (userId != null) {
      query["user_id"] = userId;
    }

    if (sort != null && sort.isNotEmpty) {
      query["sort"] = sort;
    }

    final response = await apiClient.get(
      "/community/works",
      query: query,
    );

    return response.data;
  }

  Future<dynamic> likePost(int id) async {
    final response = await apiClient.post(
      "/works/$id/like",
    );

    return response.data;
  }
  Future<dynamic> getFollowTalents({
    int limit = 10,
  }) async {
    final response = await apiClient.get(
      "/users/recommended",
      query: {
        "limit": limit,
      },
    );

    return response.data;
  }

  Future<dynamic> searchUsers({
    required String query,
    int perPage = 15,
  }) async {
    final response = await apiClient.get(
      ApiEndpoints.searchUsers,
      query: {
        "query": query,
        "per_page": perPage,
      },
    );

    return response.data;
  }

  /// FOLLOW USER
  Future<dynamic> followUser(int userId) async {
    final response = await apiClient.post(
      "/users/$userId/follow",
    );

    return response.data;
  }

  /// UNFOLLOW USER
  Future<dynamic> unfollowUser(int userId) async {
    final response = await apiClient.delete(
      "/users/$userId/follow",
    );

    return response.data;
  }

  /// PUSH POST
  Future<dynamic> pushPost(int id) async {
    final response = await apiClient.post("/works/$id/push");
    return response.data;
  }

  /// UNPUSH POST
  Future<dynamic> unpushPost(int id) async {
    final response = await apiClient.delete("/works/$id/push");
    return response.data;
  }



}
