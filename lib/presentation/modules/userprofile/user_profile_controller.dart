import 'dart:developer';

import 'package:get/get.dart';
import '../../../data/models/my_works_model.dart';
import '../../../data/repositories/user_profile_repository.dart';

class UserProfileController extends GetxController {
  final UserProfileRepository userProfileRepository;

  UserProfileController(this.userProfileRepository);

  // Separate loading states
  RxBool isProfileLoading = false.obs;
  RxBool isWorksLoading = false.obs;
  final Rx<String?> profileLoadError = Rx<String?>(null);
  final Rx<String?> worksLoadError = Rx<String?>(null);
  final RxBool hasProfileData = false.obs;

  RxString name = "Fiona Wuada".obs;
  RxString bio = "Fashion Designer | Artist".obs;
  RxString profilePhoto = "".obs;
  RxString email = "".obs;

  RxInt posts = 0.obs;
  RxInt followers = 0.obs;
  RxInt following = 0.obs;

  RxList<Works> worksList = <Works>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchProfile();
    fetchWorks();
  }

  Future<void> fetchProfile() async {
    try {
      isProfileLoading.value = true;
      profileLoadError.value = null;

      final userProfileModel = await userProfileRepository.getProfile();

      final user = userProfileModel.data?.user;
      final stats = userProfileModel.data?.workStatistics;

      name.value = user?.name ?? name.value;
      email.value = user?.email ?? email.value;
      profilePhoto.value = user?.profilePhoto ?? profilePhoto.value;
      bio.value = user?.bio ?? bio.value;

      posts.value = stats?.totalWorks ?? posts.value;
      followers.value = user?.followersCount ?? followers.value;
      following.value = user?.followingCount ?? following.value;
      hasProfileData.value = true;
    } catch (e) {
      log("Profile load failed");
      profileLoadError.value = 'Could not load profile. Pull to retry.';
    } finally {
      isProfileLoading.value = false;
    }
  }

  Future<void> fetchWorks() async {
    try {
      isWorksLoading.value = true;
      worksLoadError.value = null;

      final response = await userProfileRepository.getMyWorks();

      if (response.success == true) {
        // Accept empty works list as a valid successful response
        final fetchedWorks = response.data?.works ?? <Works>[];
        worksList.value = fetchedWorks;
      } else {
        worksLoadError.value = 'Could not load works. Pull to retry.';
      }
    } catch (e) {
      log("Works load failed");
      worksLoadError.value = 'Could not load works. Pull to retry.';
    } finally {
      isWorksLoading.value = false;
    }
  }

  Future<void> refreshAll() async {
    await Future.wait([fetchProfile(), fetchWorks()]);
  }
}
