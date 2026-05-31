// import 'dart:developer';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import '../../../data/models/community_post_model.dart';
// import '../../../data/models/follow_talents_model.dart';
// import '../../../data/repositories/home_repository.dart';
//
// class HomeController extends GetxController {
//   final HomeRepository repository;
//
//   HomeController(this.repository);
//
//   RxList<CommunityPostModel> posts = <CommunityPostModel>[].obs;
//
//   RxBool isLoading = false.obs;
//   RxBool isLoadingMore = false.obs;
//   RxList<Users> talents = <Users>[].obs;
//   RxBool isTalentsLoading = false.obs;
//   int page = 1;
//
//   final ScrollController scrollController = ScrollController();
//
//   @override
//   void onInit() {
//     super.onInit();
//
//     fetchPosts();
//     fetchTalents();   // ⭐ ADD THIS
//
//     scrollController.addListener(() {
//       if (scrollController.position.pixels >
//           scrollController.position.maxScrollExtent - 500) {
//         fetchMorePosts();
//       }
//     });
//   }
//
//   Future<void> fetchPosts() async {
//     try {
//       isLoading.value = true;
//
//       final response = await repository.getCommunityPosts(page: page);
//       List works = response["data"]["works"];
//
//       final filtered = works
//           .map((e) => CommunityPostModel.fromJson(e))
//           .where((post) =>
//       post.fileUrl != null &&
//           post.fileUrl!.trim().isNotEmpty)
//           .toList();
//
//       posts.value = filtered;
//     } catch (e) {
//       log("Feed error: $e");
//     } finally {
//       isLoading.value = false;
//     }
//   }
//
//   Future<void> fetchMorePosts() async {
//     if (isLoadingMore.value) return;
//
//     try {
//       isLoadingMore.value = true;
//       page++;
//
//       final response = await repository.getCommunityPosts(page: page);
//       List works = response["data"]["works"];
//
//       final filtered = works
//           .map((e) => CommunityPostModel.fromJson(e))
//           .where((post) =>
//       post.fileUrl != null &&
//           post.fileUrl!.trim().isNotEmpty)
//           .toList();
//
//       posts.addAll(filtered);
//     } catch (e) {
//       log("Pagination error: $e");
//     } finally {
//       isLoadingMore.value = false;
//     }
//   }
//
//   Future<void> toggleLike(int index) async {
//     final post = posts[index];
//
//     final previousLiked = post.isLiked ?? false;
//     final previousCount = post.likesCount ?? 0;
//
//     post.isLiked = !previousLiked;
//
//     if (post.isLiked == true) {
//       post.likesCount = previousCount + 1;
//     } else {
//       post.likesCount = previousCount - 1;
//     }
//
//     posts[index] = post;
//     posts.refresh();
//
//     try {
//       await repository.likePost(post.id!);
//     } catch (e) {
//       post.isLiked = previousLiked;
//       post.likesCount = previousCount;
//
//       posts[index] = post;
//       posts.refresh();
//
//       log("Like error $e");
//     }
//   }
//   Future<void> fetchTalents() async {
//     try {
//       isTalentsLoading.value = true;
//
//       final response = await repository.getFollowTalents();
//
//       final model = FollowTalentsModel.fromJson(response);
//
//       talents.value = model.data?.users ?? [];
//     } catch (e) {
//       log("Talents error: $e");
//     } finally {
//       isTalentsLoading.value = false;
//     }
//   }
//
//   Future<void> toggleFollow(int index) async {
//     final user = talents[index];
//
//     final previousStatus = user.isFollowing ?? false;
//     final previousFollowers = user.followersCount ?? 0;
//
//     /// OPTIMISTIC UPDATE
//     user.isFollowing = !previousStatus;
//
//     if (user.isFollowing == true) {
//       user.followersCount = previousFollowers + 1;
//     } else {
//       user.followersCount = previousFollowers - 1;
//     }
//
//     talents[index] = user;
//     talents.refresh();
//
//     try {
//       if (previousStatus == false) {
//         /// FOLLOW
//         await repository.followUser(user.id!);
//       } else {
//         /// UNFOLLOW
//         await repository.unfollowUser(user.id!);
//       }
//     } catch (e) {
//       /// REVERT IF FAILED
//       user.isFollowing = previousStatus;
//       user.followersCount = previousFollowers;
//
//       talents[index] = user;
//       talents.refresh();
//
//       log("Follow toggle error: $e");
//     }
//   }
//   Future<void> togglePush(int index) async {
//     final post = posts[index];
//
//     try {
//       if (post.isPushed == true) {
//         // UNPUSH
//         final res = await repository.unpushPost(post.id!);
//         if (res != null && res['success'] == true) {
//           post.isPushed = false;
//           post.pushesCount = (post.pushesCount ?? 1) - 1;
//         }
//       } else {
//         // PUSH
//         final res = await repository.pushPost(post.id!);
//         if (res != null && res['success'] == true) {
//           post.isPushed = true;
//           post.pushesCount = (post.pushesCount ?? 0) + 1;
//         }
//       }
//
//       posts.refresh(); // 🔥 Refresh only the UI
//     } catch (e) {
//       //Get.snackbar("": "Push action failed");
//     }
//   }
//
//   @override
//   void onClose() {
//     scrollController.dispose();
//     super.onClose();
//   }
// }
//

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showit/core/services/push_purchase_service.dart';
import 'package:showit/core/services/user_session_service.dart';
import '../../../data/models/community_post_model.dart';
import '../../../data/models/follow_talents_model.dart';
import '../../../data/repositories/home_repository.dart';
import '../drawer/drawer_controller.dart';

class HomeController extends GetxController {
  final HomeRepository repository;

  HomeController(this.repository);

  RxList<CommunityPostModel> posts = <CommunityPostModel>[].obs;
  RxBool isLoading = false.obs;
  RxBool isLoadingMore = false.obs;

  /// First-page fetch failed (empty feed with spinner gone looks "broken" without this).
  final Rx<String?> feedLoadError = Rx<String?>(null);

  RxList<Users> talents = <Users>[].obs;
  RxBool isTalentsLoading = false.obs;
  DateTime? _lastFeedFetchAt;
  DateTime? _lastTalentsFetchAt;
  int page = 1;
  bool _hasMore = true;

  int get currentFeedPage => page;
  bool get hasMoreFeed => _hasMore;

  final ScrollController scrollController = ScrollController();
  final ScrollController normalFeedScrollController = ScrollController();
  Timer? _scrollDebounce;
  Timer? _normalScrollDebounce;

  @override
  void onInit() {
    super.onInit();

    _initialLoad();

    scrollController.addListener(_onScrollDebounced);
    normalFeedScrollController.addListener(_onNormalScrollDebounced);
  }

  void _onScrollDebounced() {
    if (!scrollController.hasClients) return;
    final pos = scrollController.position;
    if (pos.maxScrollExtent <= 0) return;
    if (pos.pixels < pos.maxScrollExtent - 500) return;
    _scrollDebounce?.cancel();
    _scrollDebounce = Timer(const Duration(milliseconds: 240), () {
      fetchMorePosts();
    });
  }

  void _onNormalScrollDebounced() {
    if (!normalFeedScrollController.hasClients) return;
    final pos = normalFeedScrollController.position;
    if (pos.maxScrollExtent <= 0) return;
    if (pos.pixels < pos.maxScrollExtent - 500) return;
    _normalScrollDebounce?.cancel();
    _normalScrollDebounce = Timer(const Duration(milliseconds: 240), () {
      fetchMorePosts();
    });
  }

  Future<void> _initialLoad() async {
    /// Load FEED first (MOST IMPORTANT)
    await fetchPosts();

    /// Load talents only if feed call completed without an explicit load error.
    if (feedLoadError.value == null) {
      fetchTalents();
    }
  }

  /// Fetch initial posts
  Future<void> fetchPosts({bool force = false}) async {
    if (isLoading.value) return;
    final now = DateTime.now();
    final last = _lastFeedFetchAt;
    if (!force &&
        last != null &&
        now.difference(last) < const Duration(seconds: 6)) {
      return;
    }
    _lastFeedFetchAt = now;

    try {
      isLoading.value = true;
      feedLoadError.value = null;

      final response = await repository.getCommunityPosts(page: page);

      if (response == null) {
        feedLoadError.value = 'Could not load feed. Pull down to retry.';
        return;
      }

      List works = response["data"]["works"] ?? [];

      final filtered = works
          .map((e) => CommunityPostModel.fromJson(e))
          .where(
            (post) => post.fileUrl != null && post.fileUrl!.trim().isNotEmpty,
          )
          .toList();

      posts.value = filtered;
      _hasMore = works.isNotEmpty;
    } catch (e) {
      feedLoadError.value =
          'Could not load feed. Check connection and pull to refresh.';
      if (kDebugMode) debugPrint('Home feed error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Fetch more posts (pagination)
  Future<void> fetchMorePosts() async {
    if (isLoadingMore.value || !_hasMore) return;

    isLoadingMore.value = true;
    final nextPage = page + 1;

    try {
      final response = await repository.getCommunityPosts(page: nextPage);
      if (response == null) return;

      List works = response["data"]["works"] ?? [];

      if (works.isEmpty) {
        _hasMore = false;
        return;
      }

      final filtered = works
          .map((e) => CommunityPostModel.fromJson(e))
          .where(
            (post) => post.fileUrl != null && post.fileUrl!.trim().isNotEmpty,
          )
          .toList();

      page = nextPage;
      posts.addAll(filtered);

      if (works.length < 15) _hasMore = false;

      if (posts.length > 100) posts.removeRange(0, posts.length - 100);
    } catch (e) {
      if (kDebugMode) debugPrint('Home load more failed: $e');
    } finally {
      isLoadingMore.value = false;
    }
  }

  /// Pull-to-refresh
  Future<void> refreshPosts() async {
    page = 1;
    _hasMore = true;
    feedLoadError.value = null;
    await fetchPosts(force: true);
  }

  /// Toggle Like
  Future<void> toggleLike(int index) async {
    final post = posts[index];
    final previousLiked = post.isLiked ?? false;
    final previousCount = post.likesCount ?? 0;

    post.isLiked = !previousLiked;
    post.likesCount = post.isLiked! ? previousCount + 1 : previousCount - 1;

    posts[index] = post;
    posts.refresh();

    try {
      final response = await repository.likePost(post.id!);
      if (response != null && response['success'] == true) {
        final data = response['data'];
        if (data != null) {
          post.isLiked = data['liked'] ?? post.isLiked;
          post.likesCount = data['likes_count'] ?? post.likesCount;
          posts[index] = post;
          posts.refresh();
        }
      }
    } catch (e) {
      post.isLiked = previousLiked;
      post.likesCount = previousCount;
      posts[index] = post;
      posts.refresh();
      if (kDebugMode) debugPrint('Home like error: $e');
    }
  }

  /// Fetch Talents
  Future<void> fetchTalents({bool force = false}) async {
    if (isTalentsLoading.value) return;
    final now = DateTime.now();
    final last = _lastTalentsFetchAt;
    if (!force &&
        last != null &&
        now.difference(last) < const Duration(seconds: 20)) {
      return;
    }
    _lastTalentsFetchAt = now;

    try {
      isTalentsLoading.value = true;
      final response = await repository.getFollowTalents();
      if (response == null) return;
      final model = FollowTalentsModel.fromJson(response);
      talents.value = model.data?.users ?? [];
    } catch (e) {
      if (kDebugMode) debugPrint('Home talents error: $e');
    } finally {
      isTalentsLoading.value = false;
    }
  }

  /// Toggle Follow
  Future<void> toggleFollow(int index) async {
    final user = talents[index];
    final previousStatus = user.isFollowing ?? false;
    final previousFollowers = user.followersCount ?? 0;

    user.isFollowing = !previousStatus;
    user.followersCount = user.isFollowing!
        ? previousFollowers + 1
        : previousFollowers - 1;

    talents[index] = user;
    talents.refresh();

    try {
      if (!previousStatus) {
        await repository.followUser(user.id!);
      } else {
        await repository.unfollowUser(user.id!);
      }
    } catch (e) {
      user.isFollowing = previousStatus;
      user.followersCount = previousFollowers;
      talents[index] = user;
      talents.refresh();
      if (kDebugMode) debugPrint('Home follow error: $e');
    }
  }

  /// Toggle Push
  Future<void> togglePush(int index) async {
    final post = posts[index];

    try {
      if (post.isPushed == true) {
        final res = await repository.unpushPost(post.id!);
        if (res != null && res['success'] == true) {
          post.isPushed = false;
          post.pushesCount = (post.pushesCount ?? 1) - 1;
          await UserSessionService.adjustCurrentUserPushesCount(1);
          if (Get.isRegistered<AppDrawerController>()) {
            await Get.find<AppDrawerController>().refreshStoredPushesCount();
          }
        }
      } else {
        final remainingPushes =
            Get.isRegistered<AppDrawerController>()
                ? Get.find<AppDrawerController>().pushesCount.value
                : await UserSessionService.readCurrentUserPushesCount();

        if (remainingPushes <= 0) {
          await _showOutOfPushesDialog();
          return;
        }

        final res = await repository.pushPost(post.id!);
        if (res != null && res['success'] == true) {
          post.isPushed = true;
          post.pushesCount = (post.pushesCount ?? 0) + 1;
          await UserSessionService.adjustCurrentUserPushesCount(-1);
          if (Get.isRegistered<AppDrawerController>()) {
            await Get.find<AppDrawerController>().refreshStoredPushesCount();
          }
        }
      }
      posts.refresh();
    } catch (e) {
      if (kDebugMode) debugPrint('Home push error: $e');
    }
  }

  Future<void> _showOutOfPushesDialog() async {
    final context = Get.context;
    if (context == null) return;

    final theme = Theme.of(context);

    await Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              colors: [
                theme.colorScheme.surface,
                theme.colorScheme.surfaceContainerHighest,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.local_activity_outlined,
                size: 42,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 14),
              Text(
                'You are out of pushes',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Buy more pushes to push posts or videos.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.textTheme.bodyMedium?.color?.withValues(
                    alpha: 0.75,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () async {
                    Get.back();
                    final token = await UserSessionService.readCurrentUserToken();
                    if (token == null || token.isEmpty) {
                      Get.snackbar(
                        'Missing token',
                        'Could not open the purchase page because the user token is unavailable.',
                      );
                      return;
                    }
                    final opened = await PushPurchaseService.openPurchasePage(
                      token,
                    );
                    if (!opened) {
                      Get.snackbar(
                        'Unable to open page',
                        'Please try again from your browser.',
                      );
                    }
                  },
                  child: const Text(
                    'Buy pushes',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: Get.back,
                  child: const Text('Not now'),
                ),
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: true,
    );
  }

  /// ================= VIDEO LIFECYCLE MANAGEMENT =================
  /// Track if reels are currently visible
  final reelsVisible = true.obs;

  /// Pause all reel videos (when navigating away from reels tab)
  void pauseReelsVideos() {
    reelsVisible.value = false;
  }

  /// Resume reel videos (when returning to reels tab)
  void resumeReelsVideos() {
    reelsVisible.value = true;
  }

  @override
  void onClose() {
    _scrollDebounce?.cancel();
    _normalScrollDebounce?.cancel();
    scrollController.dispose();
    normalFeedScrollController.dispose();
    
    // Clean up resources when leaving home screen
    pauseReelsVideos();
    
    super.onClose();
  }

  // @override
  // void onClose() {
  //   scrollController.dispose();
  //   super.onClose();
  // }
}
