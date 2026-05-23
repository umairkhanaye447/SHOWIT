// import 'package:get/get.dart';
//
// class CommentController extends GetxController
// {
//   //RxBool togglevalue=false.obs;
//   toggleMethod(index)
//   {
//     replyToggles[index].value=!replyToggles[index].value;
//   }
//
//  List<RxBool> replyToggles=List.generate(5, (index)=>false.obs);
//
// }

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import '../../../data/models/comment_model.dart';
import '../../../data/repositories/comment_repository.dart';
import '../../../data/repositories/home_repository.dart';
import '../../routes/app_routes.dart';

class CommentController extends GetxController {
  final CommentRepository repository;
  final HomeRepository homerepository;

  /// When set (e.g. reel comments sheet), [postId] comes from here instead of [Get.arguments].
  final int? fixedPostId;

  /// Fired when [work] is loaded/refreshed so reel UI can sync comment count without opening full screen.
  final void Function(int commentsCount)? onCommentsCountChanged;

  CommentController(
    this.repository, {
    required this.homerepository,
    this.fixedPostId,
    this.onCommentsCountChanged,
  });

  RxBool isLoading = false.obs;
  RxBool isPostingComment = false.obs;
  bool _isFetchingDetail = false;
  DateTime? _lastFetchAttemptAt;
  DateTime? _nextDetailRetryAllowedAt;

  Rx<Work?> work = Rx<Work?>(null);

  /// Set when the API fails or [work] is missing after a successful parse — avoids showing generic "No Data" for network errors.
  final Rx<String?> loadError = Rx<String?>(null);

  final TextEditingController commentController = TextEditingController();

  RxList<RxBool> replyToggles = <RxBool>[].obs;

  int postId = 0;

  ///
  RxBool isLiked = false.obs;
  RxInt likesCount = 0.obs;

  /// When `false`, [MediaWidget] / [VideoWidget] pauses (e.g. profile opened on top).
  final RxBool isMediaPlaybackEnabled = true.obs;

  void setMediaPlaybackEnabled(bool enabled) {
    isMediaPlaybackEnabled.value = enabled;
  }

  Future<void> openProfile(int? userId) async {
    if (userId == null) return;
    isMediaPlaybackEnabled.value = false;
    await Get.toNamed(AppRoutes.profile, arguments: userId);
    if (!isClosed) {
      isMediaPlaybackEnabled.value = true;
    }
  }

  ///

  @override
  void onInit() {
    super.onInit();
    if (fixedPostId != null && fixedPostId! > 0) {
      postId = fixedPostId!;
    } else {
      final args = Get.arguments;
      if (args is Map) {
        postId = args['postId'] as int? ?? 0;
        if (args['initialWork'] != null) {
          try {
            work.value = Work.fromJson(Map<String, dynamic>.from(args['initialWork']));
            isLiked.value = work.value?.isLiked ?? false;
            likesCount.value = work.value?.likesCount ?? 0;
          } catch (e) {
            debugPrint("Failed to parse initial work: $e");
          }
        }
      } else {
        postId = args is int ? args : int.tryParse(args?.toString() ?? '') ?? 0;
      }
    }

    if (postId <= 0) {
      loadError.value = 'Invalid post. Go back and try again.';
      return;
    }

    fetchPostDetail(showLoader: work.value == null);
  }

  /// 🔄 FETCH POST + COMMENTS
  Future<void> fetchPostDetail({
    bool showLoader = false,
    bool forceRefresh = false,
  }) async {
    if (postId <= 0) return;
    if (_isFetchingDetail) return;

    final now = DateTime.now();
    final retryAfter = _nextDetailRetryAllowedAt;
    if (retryAfter != null && now.isBefore(retryAfter)) {
      loadError.value =
          'Connection is unstable. Please wait a few seconds, then retry.';
      return;
    }

    final last = _lastFetchAttemptAt;
    if (!forceRefresh &&
        last != null &&
        now.difference(last) < const Duration(milliseconds: 1200)) {
      return;
    }
    _lastFetchAttemptAt = now;
    _isFetchingDetail = true;

    try {
      if (showLoader) {
        isLoading.value = true;
      }
      loadError.value = null;

      final response = await repository.getPostDetail(postId);

      final w = response.data?.work;

      if (w == null) {
        if (showLoader) {
          work.value = null;
          loadError.value =
              'This post could not be loaded. It may have been removed.';
          replyToggles.clear();
        }
        return;
      }

      work.value = w;

      isLiked.value = w.isLiked ?? false;
      likesCount.value = w.likesCount ?? 0;

      final commentsLength = w.comments?.length ?? 0;
      replyToggles.value = List.generate(commentsLength, (_) => false.obs);

      onCommentsCountChanged?.call(w.commentsCount ?? 0);
    } catch (e) {
      if (e is DioException) {
        if (e.type == DioExceptionType.connectionError) {
          _nextDetailRetryAllowedAt = DateTime.now().add(
            const Duration(seconds: 5),
          );
          loadError.value =
              'Could not load post. Check your connection and try again.';
        } else if (e.response?.data is Map && e.response?.data['message'] != null) {
          loadError.value = e.response?.data['message'];
        } else {
          loadError.value =
              'Could not load post. Check your connection and try again.';
        }
      } else {
        loadError.value =
            'Could not load post. Check your connection and try again.';
      }
      if (kDebugMode) {
        debugPrint('Comment detail fetch error: $e');
      }
    } finally {
      if (showLoader) {
        isLoading.value = false;
      }
      _isFetchingDetail = false;
    }
  }

  Future<void> toggleLike() async {
    final previousLiked = isLiked.value;
    final previousCount = likesCount.value;

    /// optimistic update
    isLiked.value = !previousLiked;

    if (isLiked.value) {
      likesCount.value++;
    } else {
      likesCount.value--;
    }

    try {
      await homerepository.likePost(postId);
    } catch (e) {
      /// rollback on failure
      isLiked.value = previousLiked;
      likesCount.value = previousCount;

      print("Like error: $e");
    }
  }

  /// 🔽 TOGGLE REPLIES
  void toggleReplies(int index) {
    if (index < replyToggles.length) {
      replyToggles[index].value = !replyToggles[index].value;
    }
  }

  /// 💬 POST COMMENT (OPTIMISTIC UI)
  Future<void> sendComment() async {
    final rawText = commentController.text.trim();
    final text = rawText.length > 200 ? rawText.substring(0, 200) : rawText;
    if (text.isEmpty) return;

    /// 🔥 Optimistic add
    final newComment = Comments(
      comment: text,
      user: User(name: "You"),
      replies: [],
    );

    work.value?.comments?.insert(0, newComment);
    work.refresh();

    /// keep toggles in sync
    replyToggles.insert(0, false.obs);

    commentController.clear();

    try {
      isPostingComment.value = true;

      await repository.postComment(postId, text);

      /// silent refresh (no loader); bypass throttle so list updates after post
      await fetchPostDetail(forceRefresh: true);
      onCommentsCountChanged?.call(work.value?.commentsCount ?? 0);
    } catch (e) {
      print("Post comment error: $e");
    } finally {
      isPostingComment.value = false;
    }
  }

  ///like
  ///

  @override
  void onClose() {
    commentController.dispose();
    super.onClose();
  }
}
