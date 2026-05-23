import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../routes/app_routes.dart';
import '../drawer/drawer_controller.dart';
import '../explore/explore_controller.dart';
import '../home/home_controller.dart';
import '../userprofile/user_profile_controller.dart';
import 'package:showit/core/enums/fab_option.dart';

class MainController extends GetxController {
  /// ----------------- TAB & PAGE -----------------
  final currentIndex = 0.obs; // default tab
  final PageController pageController = PageController();

  final showNormalFeed = true.obs;

  /// ----------------- FAB -----------------
  var isFabExpanded = false.obs;
  void toggleFab() => isFabExpanded.value = !isFabExpanded.value;

  void onFabOptionTap(FabOption option) {
    switch (option) {
      case FabOption.writePost:
        Get.toNamed(AppRoutes.createwritePost)?.then((postCreated) async {
          if (postCreated == true) {
            final homeController = Get.find<HomeController>();
            await homeController.refreshPosts();
          }
        });
        break;
      case FabOption.camera:
        openCamera();
        break;
      case FabOption.gallery:
        openGallery();
        break;
      case FabOption.video:
        Get.toNamed(AppRoutes.reels);
        break;
    }
    toggleFab(); // close FAB after selection
  }

  final ImagePicker picker = ImagePicker();

  Future<void> openCamera() async {
    final XFile? photo = await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 80,
    );
    if (photo != null) {
      Get.toNamed(AppRoutes.createPost, arguments: photo.path);
    }
  }

  Future<void> openGallery() async {
    final XFile? photo = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (photo != null) {
      Get.toNamed(AppRoutes.createPost, arguments: photo.path);
    }
  }

  /// ----------------- SEARCH -----------------
  final TextEditingController searchController = TextEditingController();
  final FocusNode focusNode = FocusNode();
  var isFocused = false.obs;
  var searchText = "".obs;

  /// Creates [ExploreController] only when needed (lazy `Get.find`).
  ExploreController get _explore => Get.find<ExploreController>();

  void performSearch() {
    final query = searchController.text.trim();
    if (query.isEmpty) {
      if (Get.isRegistered<ExploreController>()) {
        _explore.clearUserSearch();
      }
      return;
    }

    final explore = _explore;
    explore.searchController.text = query;
    isFocused.value = true;
    explore.searchUsers(query);
  }

  /// ----------------- DRAWER -----------------
  RxBool isDrawerOpen = false.obs;
  bool _drawerProfileBootstrapped = false;

  void onDrawerChanged(bool isOpened) {
    isDrawerOpen.value = isOpened;
    if (!isOpened) return;

    // Delay user-profile API calls until drawer is actually opened by user.
    if (Get.isRegistered<UserProfileController>() &&
        !_drawerProfileBootstrapped) {
      Get.find<UserProfileController>();
      _drawerProfileBootstrapped = true;
    }
    if (Get.isRegistered<AppDrawerController>()) {
      Get.find<AppDrawerController>().refreshStoredPushesCount();
    }
  }

  /// ----------------- INIT -----------------
  @override
  void onInit() {
    super.onInit();

    searchController.addListener(() {
      searchText.value = searchController.text;
      if (Get.isRegistered<ExploreController>()) {
        final explore = _explore;
        explore.searchController.text = searchController.text;
        if (searchController.text.trim().isEmpty) {
          explore.clearUserSearch();
        }
      }
    });

    focusNode.addListener(() {
      isFocused.value = focusNode.hasFocus;
    });
  }

  void toggleNormalFeedOverlay() {
    isFabExpanded.value = false;
    if (currentIndex.value != 0) {
      _applyChangeTab(0, clearNormalFeed: false);
      showNormalFeed.value = false;
      return;
    }
    showNormalFeed.value = !showNormalFeed.value;
  }

  /// Center logo (same on main and overlays e.g. video feed detail).
  void onCenterLogoTap() {
    if (Get.currentRoute == AppRoutes.videoFeedDetail) {
      Get.back();
    }
    isFabExpanded.value = false;
    changeTab(0);
  }

  void onCenterLogoDoubleTap() {
    if (Get.currentRoute == AppRoutes.videoFeedDetail) {
      Get.back();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        toggleNormalFeedOverlay();
      });
      return;
    }
    toggleNormalFeedOverlay();
  }

  /// ----------------- TAB SWITCH -----------------
  void changeTab(int index) {
    _applyChangeTab(index, clearNormalFeed: true);
  }

  /// Bottom bar from a pushed route (e.g. video feed detail): pop overlay first.
  void bottomBarTapFromOverlay(int index) {
    if (Get.currentRoute == AppRoutes.videoFeedDetail) {
      Get.back();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        changeTab(index);
      });
      return;
    }
    changeTab(index);
  }

  void _applyChangeTab(int index, {required bool clearNormalFeed}) {
    final previous = currentIndex.value;
    currentIndex.value = index;
    if (clearNormalFeed) {
      if (index != 0) {
        showNormalFeed.value = false;
      } else if (previous != 0) {
        showNormalFeed.value = true;
      }
    }

    if (pageController.hasClients) {
      pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
      );
    }

    // Reset search focus when leaving Explore tab
    if (index != 2) {
      focusNode.unfocus();
      searchController.clear();
      if (Get.isRegistered<ExploreController>()) {
        final explore = _explore;
        explore.searchController.clear();
        explore.clearUserSearch();
      }
    }
  }

  /// ----------------- CLOSE -----------------
  @override
  void onClose() {
    searchController.dispose();
    focusNode.dispose();
    pageController.dispose();
    super.onClose();
  }
}
