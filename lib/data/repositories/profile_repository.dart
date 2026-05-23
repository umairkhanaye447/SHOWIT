import 'dart:developer';

import 'package:showit/data/models/profile_model.dart';
import '../services/profile_service.dart';

class ProfileRepository {
  final ProfileService service;

  ProfileRepository(this.service);

  Future<ProfileModel> getOtherUserProfile(int userId) async {
    final data = await service.getOtherUserProfile(userId);
    log("profile_repo...$data");
    return ProfileModel.fromJson(data);
  }
}
