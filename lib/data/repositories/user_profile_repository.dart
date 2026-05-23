import 'dart:developer';

import 'package:dio/dio.dart' as dio;
import 'package:showit/data/models/user_profile_model.dart';
import 'package:showit/data/models/my_works_model.dart';
import '../services/user_profile_service.dart';

class UserProfileRepository {
  final UserProfileService userProfileService;

  UserProfileRepository(this.userProfileService);

  /// GET PROFILE
  Future<UserProfileModel> getProfile() async {
    final response = await userProfileService.getProfile();
    log("prof data....${response['data']}");

    if (response is Map) {
      return UserProfileModel.fromJson(Map<String, dynamic>.from(response));
    }

    throw Exception('Unexpected profile response format');
  }

  /// UPDATE PROFILE
  Future<dynamic> updateProfile({
    required String name,
    required String email,
    required String bio,
    String? imagePath,
    List<String>? interests,
  }) async {
    dio.FormData formData = dio.FormData.fromMap({
      "name": name,
      "email": email,
      "bio": bio,
      if (interests != null) "interests[]": interests,
      if (imagePath != null)
        "profile_photo": await dio.MultipartFile.fromFile(
          imagePath,
          filename: imagePath.split('/').last,
        ),
    });

    final response = await userProfileService.updateProfile(formData);
    return response;
  }

  /// GET MY WORKS
  Future<MyWorksModel> getMyWorks({int page = 1}) async {
    final response = await userProfileService.getMyWorks(page: page);
    if (response is Map) {
      return MyWorksModel.fromJson(Map<String, dynamic>.from(response));
    }

    throw Exception('Unexpected my-works response format');
  }
}
