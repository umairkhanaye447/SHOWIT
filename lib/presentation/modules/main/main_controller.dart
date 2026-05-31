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

  /// `false` = Pinterest-style feed, `true` = normal list feed.
  final showNormalFeed = false.obs;

  /// 0 = Feed, 1 = Reels
  final currentHomeSubTab = 0.obs;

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

    // Ensure Explore tab is visible so user sees results
    if (currentIndex.value != 2) {
      changeTab(2);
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

    searchController.addListener(_onSearchChanged);
    focusNode.addListener(_onFocusChanged);

    // Listen to home sub-tab changes (Feed vs Reels) and pause/resume videos accordingly
    currentHomeSubTab.listen((tab) {
      if (currentIndex.value == 0) {
        if (tab == 1 && !showNormalFeed.value) {
          // Switched to Reels tab and normal feed not shown
          if (Get.isRegistered<HomeController>()) {
            Get.find<HomeController>().resumeReelsVideos();
          }
        } else if (tab == 0) {
          // Switched to normal Feed tab
          if (Get.isRegistered<HomeController>()) {
            Get.find<HomeController>().pauseReelsVideos();
          }
        }
      }
    });

    // Listen to showNormalFeed changes and pause/resume videos
    showNormalFeed.listen((isShown) {
      if (currentIndex.value == 0 && currentHomeSubTab.value == 1) {
        if (isShown) {
          // Normal feed overlay shown, pause reels
          if (Get.isRegistered<HomeController>()) {
            Get.find<HomeController>().pauseReelsVideos();
          }
        } else {
          // Normal feed overlay hidden, resume reels
          if (Get.isRegistered<HomeController>()) {
            Get.find<HomeController>().resumeReelsVideos();
          }
        }
      }
    });
  }

  void toggleNormalFeedOverlay() {
    isFabExpanded.value = false;
    if (currentIndex.value != 0) {
      _applyChangeTab(0, clearNormalFeed: false);
      showNormalFeed.value = true;
      return;
    }

    // Pause or resume reels based on overlay state
    final homeController = Get.find<HomeController>();
    if (!showNormalFeed.value) {
      // About to show normal feed, pause reels videos
      homeController.pauseReelsVideos();
    } else {
      // About to hide normal feed, resume reels videos
      homeController.resumeReelsVideos();
    }
    showNormalFeed.value = !showNormalFeed.value;
  }

  /// Center logo (same on main and overlays e.g. video feed detail).
  void onCenterLogoTap() {
    if (Get.currentRoute == AppRoutes.videoFeedDetail) {
      Get.back();
    }
    isFabExpanded.value = false;
    showNormalFeed.value = false;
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
    currentIndex.value = index;
    if (clearNormalFeed) {
      showNormalFeed.value = false;
    }

    // Pause reels videos when leaving home tab or leaving reels sub-tab
    if (index != 0) {
      if (Get.isRegistered<HomeController>()) {
        Get.find<HomeController>().pauseReelsVideos();
      }
    } else if (currentHomeSubTab.value == 1) {
      // On home tab but on reels sub-tab
      if (Get.isRegistered<HomeController>()) {
        Get.find<HomeController>().resumeReelsVideos();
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
    // Clear listeners before disposing
    searchController.removeListener(_onSearchChanged);
    focusNode.removeListener(_onFocusChanged);

    // Now dispose the controllers
    searchController.dispose();
    focusNode.dispose();
    pageController.dispose();
    super.onClose();
  }

  void _onSearchChanged() {
    if (searchController.text.isNotEmpty || searchController.text.isEmpty) {
      searchText.value = searchController.text;
      if (Get.isRegistered<ExploreController>()) {
        final explore = _explore;
        explore.searchController.text = searchController.text;
        if (searchController.text.trim().isEmpty) {
          explore.clearUserSearch();
        }
      }
    }
  }

  void _onFocusChanged() {
    isFocused.value = focusNode.hasFocus;
  }
}
