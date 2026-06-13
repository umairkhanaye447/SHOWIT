import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/utils/media_source_validator.dart';
import '../../../../core/widgets/network_user_avatar.dart';
import '../../comment/comment_controller.dart';
import '../../../../data/repositories/comment_repository.dart';
import '../../../../data/repositories/home_repository.dart';
import '../../../../data/models/community_post_model.dart';
import '../../../../data/services/download_service.dart';
import '../../../../data/services/comment_service.dart';
import '../../../routes/app_routes.dart';
import '../home_controller.dart';
import '../widget/media_widget.dart';

class ReelsScreen extends GetView<HomeController> {
  const ReelsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.sizeOf(context);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.requestReelsFeedPrefetch();
    });

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Obx(() {
            final videoPosts = _videoPosts(controller.posts);

            if (controller.isLoading.value && controller.posts.isEmpty) {
              return const Center(
                child: CircularProgressIndicator(color: Colors.white),
              );
            }

            if (!controller.isLoading.value && videoPosts.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'No reels available yet.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: controller.refreshPosts,
                        child: const Text('Try again'),
                      ),
                    ],
                  ),
                ),
              );
            }

            return PageView.builder(
              scrollDirection: Axis.vertical,
              allowImplicitScrolling: true,
              itemCount: videoPosts.length,
              onPageChanged: (index) {
                unawaited(controller.warmReelWindow(videoPosts, index));

                if (index >= videoPosts.length - 3) {
                  unawaited(controller.prefetchNextFeedPage());
                }
              },
              itemBuilder: (context, index) {
                final post = videoPosts[index];
                final videoUrl = post.fileUrl;
                if (videoUrl == null || videoUrl.trim().isEmpty) {
                  return const SizedBox.shrink();
                }
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    /// --- VIDEO PLAYER ---
                    ColoredBox(
                      color: Colors.black,
                      child: Obx(
                        () => MediaWidget(
                          fileUrl: videoUrl,
                          mediaType: post.mediaType,
                          thumbnailUrl: post.thumbnailUrl,
                          previewImageUrl: post.thumbnailUrl,
                          playbackEnabled: controller.reelsVisible.value,
                          useVideoCoverFit: true,
                          useNaturalVideoHeight: false,
                          fixedMediaHeight: size.height,
                        ),
                      ),
                    ),

                    /// --- RIGHT SIDE ACTIONS ---
                    Positioned(
                      right: 16,
                      bottom: 90,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(30),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 16,
                              horizontal: 16,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.12),
                              ),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _actionItem(
                                  icon: post.isLiked == true
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                  iconColor: post.isLiked == true
                                      ? Colors.red
                                      : Colors.white,
                                  label: "${post.likesCount ?? 0}",
                                  onTap: () async {
                                    final originalIndex = controller.posts
                                        .indexOf(post);
                                    if (originalIndex != -1) {
                                      await controller.toggleLike(
                                        originalIndex,
                                      );
                                    }
                                  },
                                ),
                                const SizedBox(height: 20),
                                _actionItem(
                                  icon: Icons.chat_bubble_outline,
                                  isSvg: true,
                                  svgPath: "assets/images/Comment.svg",
                                  label: "${post.commentsCount ?? 0}",
                                  onTap: () => _showCommentPopup(context, post),
                                ),
                                const SizedBox(height: 20),
                                _actionItem(
                                  icon: Icons.share_outlined,
                                  isSvg: true,
                                  svgPath: "assets/images/share.svg",
                                  label: "${post.viewsCount ?? 0}",
                                  onTap: () {
                                    final postWebUrl =
                                        "https://www.cmionline.net/works/${post.id}";
                                    SharePlus.instance.share(
                                      ShareParams(
                                        text:
                                            "Check out this reel! 👇\n$postWebUrl",
                                      ),
                                    );
                                  },
                                ),
                                const SizedBox(height: 20),
                                _actionItem(
                                  icon: Icons.more_horiz,
                                  onTap: () => _showMoreOptions(context, post),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    /// --- BOTTOM LEFT INFO ---
                    Positioned(
                      left: 16,
                      bottom: 40,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(30),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                          child: Container(
                            width: size.width * 0.72,
                            padding: const EdgeInsets.symmetric(
                              vertical: 8,
                              horizontal: 12,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.12),
                              ),
                            ),
                            child: Row(
                              children: [
                                NetworkUserAvatar(
                                  imageUrl: post.user?.profilePhoto,
                                  displayName: post.user?.name,
                                  radius: 20,
                                  onTap: () {
                                    final userId = post.user?.id;
                                    if (userId != null) {
                                      Get.toNamed(
                                        AppRoutes.profile,
                                        arguments: userId,
                                      );
                                    }
                                  },
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        post.user?.name ?? "",
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 16,
                                        ),
                                      ),
                                      if (post.description != null &&
                                          post.description!.isNotEmpty) ...[
                                        const SizedBox(height: 4),
                                        Text(
                                          post.description!,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 14,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          }),
        ],
      ),
    );
  }

  Future<void> _showCommentPopup(
    BuildContext context,
    CommunityPostModel post,
  ) async {
    if (post.id == null) return;
    final commentRepository = CommentRepository(
      CommentService(Get.find<ApiClient>()),
    );
    final commentController = CommentController(
      commentRepository,
      homerepository: Get.find<HomeRepository>(),
      fixedPostId: post.id,
      onCommentsCountChanged: (newCount) {
        // Use id-based lookup to avoid indexOf returning -1 on stale reference.
        final originalIndex = controller.posts.indexWhere(
          (p) => p.id == post.id,
        );
        if (originalIndex != -1) {
          final p = controller.posts[originalIndex];
          p.commentsCount = newCount;
          controller.posts[originalIndex] = p;
          controller.posts.refresh();
        }
      },
    );

    // Manually call onInit since we are not using Get.put.
    commentController.onInit();

    // Always call onClose() when the sheet is dismissed to release
    // timers, streams, and TextEditingControllers (prevents leaks).
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (context, scrollController) {
            return Material(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
              child: SafeArea(
                top: false,
                child: Obx(() {
                  final work = commentController.work.value;

                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 12, 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Center(
                                child: Container(
                                  width: 44,
                                  height: 4,
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade400,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () => Navigator.pop(sheetContext),
                              icon: const Icon(Icons.close),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: commentController.isLoading.value && work == null
                            ? const Center(child: CircularProgressIndicator())
                            : ListView(
                                controller: scrollController,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ).copyWith(bottom: 12),
                                children: [
                                  if (work != null) ...[
                                    Row(
                                      children: [
                                        NetworkUserAvatar(
                                          imageUrl: work.user?.profilePhoto,
                                          displayName: work.user?.name,
                                          radius: 18,
                                          onTap: () {},
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            work.user?.name ?? '',
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          '${work.commentsCount ?? 0} comments',
                                          style: TextStyle(
                                            color: Colors.grey.shade600,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 16),
                                    if (work.description?.isNotEmpty == true)
                                      Text(
                                        work.description!,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(height: 1.4),
                                      ),
                                    const SizedBox(height: 20),
                                  ],
                                  if ((work?.comments ?? const []).isEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 80),
                                      child: Center(
                                        child: Text(
                                          'No comments yet.',
                                          style: TextStyle(
                                            color: Colors.grey.shade600,
                                          ),
                                        ),
                                      ),
                                    )
                                  else
                                    ...work!.comments!.map((comment) {
                                      return Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 16,
                                        ),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            NetworkUserAvatar(
                                              imageUrl:
                                                  comment.user?.profilePhoto,
                                              displayName: comment.user?.name,
                                              radius: 18,
                                              onTap: () {},
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    comment.user?.name ?? '',
                                                    style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: Theme.of(
                                                        context,
                                                      ).colorScheme.primary,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    comment.comment ?? '',
                                                    style: Theme.of(
                                                      context,
                                                    ).textTheme.bodyMedium,
                                                  ),
                                                  const SizedBox(height: 6),
                                                  GestureDetector(
                                                    onTap: comment.id == null
                                                        ? null
                                                        : () => _showReplySheet(
                                                            context,
                                                            commentController,
                                                            comment.id!,
                                                          ),
                                                    child: Text(
                                                      'Reply',
                                                      style: TextStyle(
                                                        color: Theme.of(
                                                          context,
                                                        ).colorScheme.primary,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                    ),
                                                  ),
                                                  if ((comment.replies ??
                                                          const [])
                                                      .isNotEmpty) ...[
                                                    const SizedBox(height: 10),
                                                    ...comment.replies!.map(
                                                      (reply) => Padding(
                                                        padding:
                                                            const EdgeInsets.only(
                                                              top: 8,
                                                            ),
                                                        child: Row(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            const SizedBox(
                                                              width: 8,
                                                            ),
                                                            CircleAvatar(
                                                              radius: 12,
                                                              backgroundColor:
                                                                  Colors
                                                                      .grey
                                                                      .shade300,
                                                              backgroundImage:
                                                                  reply
                                                                          .user
                                                                          ?.profilePhoto !=
                                                                      null
                                                                  ? NetworkImage(
                                                                      reply
                                                                          .user!
                                                                          .profilePhoto!,
                                                                    )
                                                                  : null,
                                                              child:
                                                                  reply
                                                                          .user
                                                                          ?.profilePhoto ==
                                                                      null
                                                                  ? const Icon(
                                                                      Icons
                                                                          .person,
                                                                      size: 14,
                                                                    )
                                                                  : null,
                                                            ),
                                                            const SizedBox(
                                                              width: 8,
                                                            ),
                                                            Expanded(
                                                              child: Column(
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .start,
                                                                children: [
                                                                  Text(
                                                                    reply
                                                                            .user
                                                                            ?.name ??
                                                                        '',
                                                                    style: TextStyle(
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w600,
                                                                      fontSize:
                                                                          12,
                                                                      color: Theme.of(
                                                                        context,
                                                                      ).colorScheme.primary,
                                                                    ),
                                                                  ),
                                                                  Text(
                                                                    reply.comment ??
                                                                        '',
                                                                    style: Theme.of(context)
                                                                        .textTheme
                                                                        .bodyMedium
                                                                        ?.copyWith(
                                                                          fontSize:
                                                                              12,
                                                                        ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }),
                                ],
                              ),
                      ),
                      _CommentComposer(
                        controller: commentController,
                        onSend: commentController.isPostingComment.value
                            ? null
                            : commentController.sendComment,
                      ),
                    ],
                  );
                }),
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      // Release all resources held by the manually-created CommentController:
      // TextEditingControllers, timers, streams, etc.
      commentController.onClose();
    });
  }

  Future<void> _showReplySheet(
    BuildContext context,
    CommentController commentController,
    int commentId,
  ) async {
    final replyController = TextEditingController();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
          ),
          child: Material(
            color: Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Obx(
                  () => Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 44,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade400,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: replyController,
                        enabled: !commentController.isPostingReply.value,
                        maxLines: 3,
                        decoration: InputDecoration(
                          hintText: 'Write a reply...',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          disabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(
                              color: Colors.grey,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: commentController.isPostingReply.value
                              ? null
                              : () async {
                                  final replyText = replyController.text.trim();
                                  if (replyText.isEmpty) {
                                    Get.snackbar(
                                      'Empty Reply',
                                      'Please write something before replying.',
                                      backgroundColor: Colors.orange.shade400,
                                      colorText: Colors.white,
                                      duration: const Duration(seconds: 2),
                                    );
                                    return;
                                  }

                                  await commentController.sendReply(
                                    commentId: commentId,
                                    replyText: replyText,
                                  );

                                  // Check if reply was successful by checking if isPostingReply is false
                                  // and the sheet context still exists
                                  if (sheetContext.mounted) {
                                    // Add a small delay to let the snackbar show
                                    await Future.delayed(
                                      const Duration(milliseconds: 500),
                                    );
                                    if (sheetContext.mounted) {
                                      Navigator.pop(sheetContext);
                                    }
                                  }
                                },
                          child: commentController.isPostingReply.value
                              ? SizedBox(
                                  height: 18,
                                  width: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.blue.shade600,
                                    ),
                                  ),
                                )
                              : const Text('Post Reply'),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );

    replyController.dispose();
  }

  Widget _actionItem({
    required IconData icon,
    bool isSvg = false,
    String? svgPath,
    Color iconColor = Colors.white,
    String? label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          isSvg && svgPath != null
              ? SvgPicture.asset(
                  svgPath,
                  colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
                  height: 28,
                  width: 28,
                )
              : Icon(icon, color: iconColor, size: 30),
          if (label != null) ...[
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showMoreOptions(BuildContext context, CommunityPostModel post) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.download),
                title: const Text("Download"),
                onTap: () {
                  Navigator.pop(context);
                  final fileUrl = post.fileUrl;
                  if (fileUrl == null || fileUrl.trim().isEmpty) return;
                  DownloadService.downloadMedia(context: context, url: fileUrl);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  List<CommunityPostModel> _videoPosts(List<CommunityPostModel> posts) {
    return posts
        .where(
          (post) =>
              isLikelyVideoUrl(post.fileUrl) ||
              (post.mediaType ?? '').toLowerCase().contains('video'),
        )
        .toList();
  }
}

class _CommentComposer extends StatelessWidget {
  const _CommentComposer({required this.controller, required this.onSend});

  final CommentController controller;
  final Future<void> Function()? onSend;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.only(
        left: 12,
        right: 12,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 12,
        top: 12,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller.commentController,
              maxLines: null,
              maxLength: 200,
              decoration: InputDecoration(
                hintText: 'Write a comment...',
                filled: true,
                fillColor: Colors.grey.shade100,
                counterText: '',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Obx(
            () => GestureDetector(
              onTap: controller.isPostingComment.value
                  ? null
                  : () {
                      final send = onSend;
                      if (send != null) {
                        send();
                      }
                    },
              child: CircleAvatar(
                radius: 22,
                backgroundColor: theme.colorScheme.primary,
                child: controller.isPostingComment.value
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.send_rounded, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
