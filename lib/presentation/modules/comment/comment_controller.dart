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
  }) {
    if (fixedPostId != null && fixedPostId! > 0) {
      postId = fixedPostId!;
    }
  }

  RxBool isLoading = false.obs;
  RxBool isPostingComment = false.obs;
  RxBool isPostingReply = false.obs;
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
      final response = await homerepository.likePost(postId);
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
      /// rollback on failure
      isLiked.value = previousLiked;
      likesCount.value = previousCount;

      debugPrint("Like error: $e");
    }
  }

  /// 🔽 TOGGLE REPLIES
  void toggleReplies(int index) {
    if (index < replyToggles.length) {
      replyToggles[index].value = !replyToggles[index].value;
    }
  }

  final FocusNode commentFocusNode = FocusNode();
  RxnInt replyingToCommentId = RxnInt(null);
  RxnString replyingToName = RxnString(null);

  void setReplyTo(int commentId, String userName) {
    replyingToCommentId.value = commentId;
    replyingToName.value = userName;
    commentFocusNode.requestFocus();
  }

  void cancelReply() {
    replyingToCommentId.value = null;
    replyingToName.value = null;
  }

  /// 💬 POST COMMENT OR REPLY (OPTIMISTIC UI)
  Future<void> submitInput() async {
    if (replyingToCommentId.value != null) {
      await sendReply(
        commentId: replyingToCommentId.value!,
        replyText: commentController.text,
      );
      commentController.clear();
      cancelReply();
    } else {
      await sendComment();
    }
  }

  Future<void> sendComment() async {
    final rawText = commentController.text.trim();
    final text = rawText.length > 200 ? rawText.substring(0, 200) : rawText;
    if (text.isEmpty) return;

    try {
      isPostingComment.value = true;

      final response = await repository.postComment(postId, text);
      final created = response.data?.comment;

      /// Optimistic UI with real response data from server
      final newComment = Comments(
        id: created?.id,
        comment: created?.comment ?? text,
        user: created?.user,
        createdAt: created?.createdAt,
        replies: [],
      );

      work.value?.comments ??= <Comments>[];
      work.value?.comments?.insert(0, newComment);
      work.value?.commentsCount = (work.value?.commentsCount ?? 0) + 1;
      work.refresh();

      /// keep toggles in sync
      replyToggles.insert(0, false.obs);
      commentController.clear();

      onCommentsCountChanged?.call(work.value?.commentsCount ?? 0);
    } catch (e) {
      debugPrint("Post comment error: $e");
    } finally {
      isPostingComment.value = false;
    }
  }

  Future<void> sendReply({
    required int commentId,
    required String replyText,
  }) async {
    final text = replyText.trim();
    if (text.isEmpty || postId <= 0) return;

    try {
      isPostingReply.value = true;

      final response = await repository.postReply(commentId, text);
      
      // Check if response is successful
      if (response.success != true) {
        if (kDebugMode) {
          debugPrint("Reply failed: ${response.message}");
        }
        Get.snackbar(
          'Reply Failed',
          response.message ?? 'Could not post reply. Please try again.',
          backgroundColor: Colors.red.shade400,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
        return;
      }

      final created = response.data;
      if (created == null) {
        if (kDebugMode) {
          debugPrint("Reply response data is null");
        }
        Get.snackbar(
          'Error',
          'Could not process reply. Please try again.',
          backgroundColor: Colors.red.shade400,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
        return;
      }

      // Create reply from response data
      final reply = Replies(
        id: created.replyId,
        comment: created.reply ?? text,
        createdAt: created.createdAt,
        user: created.user ?? User(name: "You"),
      );

      // Find and update the comment with the new reply
      final comments = work.value?.comments;
      if (comments == null) {
        if (kDebugMode) {
          debugPrint("No comments found");
        }
        Get.snackbar(
          'Error',
          'Could not find comment to add reply.',
          backgroundColor: Colors.red.shade400,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
        return;
      }

      final index = comments.indexWhere((c) => c.id == commentId);
      if (index < 0) {
        if (kDebugMode) {
          debugPrint("Comment with id $commentId not found");
        }
        Get.snackbar(
          'Error',
          'Could not find comment to add reply.',
          backgroundColor: Colors.red.shade400,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
        return;
      }

      // Add reply to the comment
      comments[index].replies ??= <Replies>[];
      comments[index].replies!.add(reply);
      work.refresh();

      // Show success feedback
      Get.snackbar(
        'Success',
        'Reply posted successfully',
        backgroundColor: Colors.green.shade400,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint("Reply error: $e");
      }

      String errorMessage = 'Could not post reply. Please try again.';
      if (e is DioException) {
        if (e.type == DioExceptionType.connectionError) {
          errorMessage = 'Connection error. Please check your internet.';
        } else if (e.response?.data is Map && e.response?.data['message'] != null) {
          errorMessage = e.response?.data['message'];
        } else if (e.message != null) {
          errorMessage = e.message ?? errorMessage;
        }
      }

      Get.snackbar(
        'Error',
        errorMessage,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    } finally {
      isPostingReply.value = false;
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
