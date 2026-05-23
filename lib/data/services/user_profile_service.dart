import 'dart:developer';

import 'package:showit/core/network/api_client.dart';
import 'package:dio/dio.dart';

class UserProfileService {
  final ApiClient apiClient;

  UserProfileService(this.apiClient);

  // GET PROFILE
  Future<dynamic> getProfile() async {
    final response = await apiClient.get("/profile");
    log("prof api.... ${response.data}");

    return response.data;
  }

  // UPDATE PROFILE
  Future<dynamic> updateProfile(FormData data) async {
    final response = await apiClient.post("/profile/update", data: data);
    return response.data;
  }

  // GET MY WORKS
  Future<dynamic> getMyWorks({int page = 1}) async {
    final response = await apiClient.get(
      "/my-works",
      query: {"page": page},
    );
    return response.data;
  }
}
