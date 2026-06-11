// profile_controller.dart
import 'dart:developer';

import 'package:get/get.dart';
import '../../../data/models/profile_model.dart';
import '../../../data/repositories/profile_repository.dart';
import '../../../data/repositories/home_repository.dart' as showit_home_repo;

class ProfileController extends GetxController {
  final ProfileRepository repository;

  ProfileController(this.repository);

  var isLoading = false.obs;
  var profile = ProfileModel().obs;

  int? userId;

  /// controls expand / collapse of top white section
  final isExpanded = true.obs;

  /// 0 = images, 1 = videos, 2 = liked media
  final selectedMediaTab = 0.obs;

  @override
  void onInit() {
    super.onInit();

    // Convert Get.arguments safely to int
    userId = int.tryParse(Get.arguments.toString());
    log("userid.....$userId");
    if (userId != null) {
      fetchProfile();
    }
  }

  void toggleExpand() {
    isExpanded.value = !isExpanded.value;
  }

  void selectMediaTab(int index) {
    selectedMediaTab.value = index;
  }

  List<Work> get filteredWorks {
    final works = profile.value.data?.works ?? <Work>[];
    final likedWorks = profile.value.data?.likedWorks ?? <Work>[];

    if (selectedMediaTab.value == 1) {
      return works.where(_isVideoWork).toList();
    }
    if (selectedMediaTab.value == 2) {
      return likedWorks;
    }
    return works.where(_isImageWork).toList();
  }

  bool _isImageWork(Work w) {
    final t = (w.workType ?? '').toLowerCase().trim();
    final file = (w.fileUrl ?? '').toLowerCase().trim();

    if (t.contains('video')) return false;
    if (t.contains('image') || t.contains('photo') || t.contains('pic')) {
      return true;
    }

    // Fallback by file extension when work_type is inconsistent/null.
    if (file.endsWith('.mp4') ||
        file.endsWith('.mov') ||
        file.endsWith('.m4v') ||
        file.endsWith('.webm') ||
        file.endsWith('.mkv') ||
        file.endsWith('.avi')) {
      return false;
    }
    if (file.endsWith('.jpg') ||
        file.endsWith('.jpeg') ||
        file.endsWith('.png') ||
        file.endsWith('.webp') ||
        file.endsWith('.heic') ||
        file.endsWith('.heif')) {
      return true;
    }

    // Prefer showing item when type is unknown rather than hiding everything.
    return true;
  }

  bool _isVideoWork(Work w) {
    final t = (w.workType ?? '').toLowerCase().trim();
    final file = (w.fileUrl ?? '').toLowerCase().trim();

    if (t.contains('image') || t.contains('photo') || t.contains('pic')) {
      return false;
    }
    if (t.contains('video')) return true;

    return file.endsWith('.mp4') ||
        file.endsWith('.mov') ||
        file.endsWith('.m4v') ||
        file.endsWith('.webm') ||
        file.endsWith('.mkv') ||
        file.endsWith('.avi');
  }

  Future<void> fetchProfile() async {
    isLoading.value = true;

    try {
      final response = await repository.getOtherUserProfile(userId!);

      profile.value = response;
      
      // Update follow status from response
      // It might be in data.isFollowing or we default to false if not provided
      isFollowing.value = response.data?.isFollowing ?? false;
      
      log(" fetching profile: ${profile.value}");
    } catch (e) {
      log("Error fetching profile: $e");
    }

    isLoading.value = false;
  }
  
  var isFollowing = false.obs;
  var isTogglingFollow = false.obs;

  Future<void> toggleFollow() async {
    if (userId == null || isTogglingFollow.value) return;

    isTogglingFollow.value = true;
    final previousState = isFollowing.value;
    isFollowing.value = !previousState;

    try {
      dynamic response;
      final homeRepo = Get.find<showit_home_repo.HomeRepository>();
      
      if (previousState) {
        response = await homeRepo.unfollowUser(userId!);
      } else {
        response = await homeRepo.followUser(userId!);
      }
      
      // Update with exact response if available
      if (response != null && response['data'] != null) {
        if (response['data']['is_following'] != null) {
           isFollowing.value = response['data']['is_following'];
        }
      }
    } catch (e) {
      isFollowing.value = previousState; // Revert on error
      Get.snackbar('Error', 'Failed to update follow status');
      log("Error toggling follow: $e");
    } finally {
      isTogglingFollow.value = false;
    }
  }
}
