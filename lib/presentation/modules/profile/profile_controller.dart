// profile_controller.dart
import 'dart:developer';

import 'package:get/get.dart';
import '../../../data/models/profile_model.dart';
import '../../../data/repositories/profile_repository.dart';

class ProfileController extends GetxController {
  final ProfileRepository repository;

  ProfileController(this.repository);

  var isLoading = false.obs;
  var profile = ProfileModel().obs;

  int? userId;

  /// controls expand / collapse of top white section
  final isExpanded = true.obs;

  /// 0 = all posts, 1 = images only, 2 = engagement activity
  final selectedMediaTab = 0.obs;

  @override
  void onInit() {
    super.onInit();

    // Convert Get.arguments safely to int
    userId = int.tryParse(Get.arguments.toString());
    log("userid.....${userId}");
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
    if (selectedMediaTab.value == 1) {
      return works.where(_isImageWork).toList();
    }
    if (selectedMediaTab.value == 2) {
      final sorted = [...works];
      sorted.sort((a, b) => _engagementScore(b).compareTo(_engagementScore(a)));
      return sorted;
    }
    return works;
  }

  int _engagementScore(Work work) {
    return (work.likesCount ?? 0) + (work.commentsCount ?? 0);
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

  Future<void> fetchProfile() async {
    isLoading.value = true;

    try {
      final response = await repository.getOtherUserProfile(userId!);

      profile.value = response;
      log(" fetching profile: ${profile.value}");
    } catch (e) {
      log("Error fetching profile: $e");
    }

    isLoading.value = false;
  }
}
