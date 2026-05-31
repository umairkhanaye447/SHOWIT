import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showit/core/services/push_purchase_service.dart';
import 'package:showit/core/services/user_session_service.dart';
import 'package:showit/presentation/modules/drawer/drawer_controller.dart';
import '../../../../data/models/comment_model.dart';
import '../../../../data/models/community_post_model.dart' as community;
import '../../../../data/repositories/comment_repository.dart';
import '../../../../data/repositories/home_repository.dart';
import '../../../routes/app_routes.dart';

class PinterestDetailController extends GetxController {
  final CommentRepository commentRepository;
  final HomeRepository homeRepository;

  PinterestDetailController({
    required this.commentRepository,
    required this.homeRepository,
  });

  RxBool isLoading = false.obs;
  RxBool isMoreExploringLoading = false.obs;
  Rx<Work?> work = Rx<Work?>(null);
  RxList<community.CommunityPostModel> morePosts =
      <community.CommunityPostModel>[].obs;

  final Rx<String?> loadError = Rx<String?>(null);
  int postId = 0;

  RxBool isLiked = false.obs;
  RxInt likesCount = 0.obs;
  RxBool isPushed = false.obs;
  RxInt pushesCount = 0.obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;

    final initialWork = _extractInitialWork(args);
    if (initialWork != null) {
      work.value = initialWork;
      postId = initialWork.id ?? 0;
      isLiked.value = initialWork.isLiked ?? false;
      likesCount.value = initialWork.likesCount ?? 0;
      isPushed.value = initialWork.isPushed ?? false;
      pushesCount.value = initialWork.pushesCount ?? 0;
    }

    if (postId <= 0) {
      if (args is int) {
        postId = args;
      } else if (args is Map) {
        postId = args['postId'] ?? 0;
      } else if (args is community.CommunityPostModel) {
        postId = args.id ?? 0;
      } else {
        postId = int.tryParse(args?.toString() ?? '0') ?? 0;
      }
    }

    if (postId > 0) {
      fetchPostDetail();
      fetchMoreExplore();
    } else {
      loadError.value = "Invalid Post ID";
    }
  }

  Future<void> fetchPostDetail() async {
    try {
      final response = await commentRepository.getPostDetail(postId);
      final w = response.data?.work;
      if (w != null) {
        work.value = w;
        isLiked.value = w.isLiked ?? false;
        likesCount.value = w.likesCount ?? 0;
        isPushed.value = w.isPushed ?? false;
        pushesCount.value = w.pushesCount ?? 0;
      } else {
        loadError.value = "Post not found";
      }
    } catch (e) {
      loadError.value = "Failed to load post";
    }
  }

  Future<void> fetchMoreExplore() async {
    isMoreExploringLoading.value = true;
    try {
      final response = await homeRepository.getCommunityPosts(page: 1, sort: 'popular');
      if (response != null) {
        List works = response["data"]["works"] ?? [];
        morePosts.value = works
            .map((e) => community.CommunityPostModel.fromJson(e))
            .where((p) => p.id != postId)
            .toList();
      }
    } catch (e) {
      debugPrint("Error fetching more explore: $e");
    } finally {
      isMoreExploringLoading.value = false;
    }
  }

  Future<void> toggleLike() async {
    final prevLiked = isLiked.value;
    final prevLikes = likesCount.value;
    
    isLiked.value = !prevLiked;
    likesCount.value = isLiked.value ? prevLikes + 1 : prevLikes - 1;

    try {
      final response = await homeRepository.likePost(postId);
      if (response != null && response['success'] == true) {
        final data = response['data'];
        if (data != null) {
          isLiked.value = data['liked'] ?? isLiked.value;
          likesCount.value = data['likes_count'] ?? likesCount.value;
          
          if (work.value != null) {
            work.value!.isLiked = isLiked.value;
            work.value!.likesCount = likesCount.value;
            work.refresh();
          }
        }
      }
    } catch (e) {
      isLiked.value = prevLiked;
      likesCount.value = prevLikes;
    }
  }

  Future<void> togglePush() async {
    if (postId <= 0) return;

    try {
      if (isPushed.value) {
        // UNPUSH
        final res = await homeRepository.unpushPost(postId);
        if (res != null && res['success'] == true) {
          isPushed.value = false;
          pushesCount.value = (pushesCount.value > 0) ? pushesCount.value - 1 : 0;
          
          await UserSessionService.adjustCurrentUserPushesCount(1);
          if (Get.isRegistered<AppDrawerController>()) {
            await Get.find<AppDrawerController>().refreshStoredPushesCount();
          }

          if (work.value != null) {
            work.value!.isPushed = false;
            work.value!.pushesCount = pushesCount.value;
            work.refresh();
          }
        }
      } else {
        // PUSH
        final remainingPushes =
            Get.isRegistered<AppDrawerController>()
                ? Get.find<AppDrawerController>().pushesCount.value
                : await UserSessionService.readCurrentUserPushesCount();

        if (remainingPushes <= 0) {
          await _showOutOfPushesDialog();
          return;
        }

        final res = await homeRepository.pushPost(postId);
        if (res != null && res['success'] == true) {
          isPushed.value = true;
          pushesCount.value++;
          
          await UserSessionService.adjustCurrentUserPushesCount(-1);
          if (Get.isRegistered<AppDrawerController>()) {
            await Get.find<AppDrawerController>().refreshStoredPushesCount();
          }

          if (work.value != null) {
            work.value!.isPushed = true;
            work.value!.pushesCount = pushesCount.value;
            work.refresh();
          }
        }
      }
    } catch (e) {
      if (kDebugMode) debugPrint('Pinterest detail push error: $e');
    }
  }

  Future<void> _showOutOfPushesDialog() async {
    final context = Get.context;
    if (context == null) return;
    final theme = Theme.of(context);

    await Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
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
              Icon(Icons.local_activity_outlined, size: 42, color: theme.colorScheme.primary),
              const SizedBox(height: 14),
              Text(
                'You are out of pushes',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                'Buy more pushes to push posts or videos.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.75),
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
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: () async {
                    Get.back();
                    final token = await UserSessionService.readCurrentUserToken();
                    if (token != null && token.isNotEmpty) {
                      await PushPurchaseService.openPurchasePage(token);
                    }
                  },
                  child: const Text('Buy pushes', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: Get.back,
                  child: const Text('Not now'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void openProfile(int? userId) {
    if (userId != null) {
      Get.toNamed(AppRoutes.profile, arguments: userId);
    }
  }

  Work? _extractInitialWork(dynamic args) {
    if (args is community.CommunityPostModel) {
      return _workFromCommunityPost(args);
    }

    if (args is Map) {
      final initialPost = args['initialPost'];
      if (initialPost is community.CommunityPostModel) {
        return _workFromCommunityPost(initialPost);
      }

      if (initialPost is Map) {
        try {
          return Work.fromJson(Map<String, dynamic>.from(initialPost));
        } catch (_) {
          return null;
        }
      }

      final initialWork = args['initialWork'];
      if (initialWork is Map) {
        try {
          return Work.fromJson(Map<String, dynamic>.from(initialWork));
        } catch (_) {
          return null;
        }
      }
    }

    return null;
  }

  Work _workFromCommunityPost(community.CommunityPostModel post) {
    return Work(
      id: post.id,
      title: post.title,
      description: post.description,
      mediaType: post.mediaType,
      fileUrl: post.fileUrl,
      thumbnailUrl: post.thumbnailUrl,
      fileSize: post.fileSize,
      duration: _parseDuration(post.duration),
      visibility: post.visibility,
      isFeatured: post.isFeatured,
      viewsCount: post.viewsCount,
      likesCount: post.likesCount,
      commentsCount: post.commentsCount,
      isLiked: post.isLiked,
      isPushed: post.isPushed,
      pushesCount: post.pushesCount,
      createdAt: post.createdAt,
      user: post.user == null
          ? null
          : User(
              id: post.user?.id,
              name: post.user?.name,
              studentId: post.user?.studentId,
              profilePhoto: post.user?.profilePhoto,
            ),
    );
  }

  double? _parseDuration(String? duration) {
    if (duration == null || duration.trim().isEmpty) return null;
    return double.tryParse(duration);
  }
}
