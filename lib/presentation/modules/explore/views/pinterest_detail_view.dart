import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:showit/core/utils/media_source_validator.dart';
import 'package:share_plus/share_plus.dart';
import 'package:showit/core/network/api_client.dart';
import 'package:showit/core/utils/helpers.dart';
import 'package:showit/core/widgets/network_user_avatar.dart';
import 'package:showit/data/models/community_post_model.dart' as community;
import 'package:showit/data/models/profile_model.dart';
import 'package:showit/data/repositories/comment_repository.dart';
import 'package:showit/data/repositories/home_repository.dart';
import 'package:showit/data/services/comment_service.dart';
import 'package:showit/data/services/download_service.dart';
import 'package:showit/presentation/modules/comment/comment_controller.dart';
import 'package:showit/presentation/modules/home/widget/media_widget.dart';
import '../../../routes/app_routes.dart';
import '../controllers/pinterest_detail_controller.dart';

class PinterestDetailView extends GetView<PinterestDetailController> {
  const PinterestDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mediaQuery = MediaQuery.of(context);
    // Hero reaches just below screen center (matches reference layout).
    final heroHeight = mediaQuery.size.height * 0.63;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Obx(() {
          final post = controller.work.value;
          final loadError = controller.loadError.value;

          if (post == null && loadError != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  loadError,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            );
          }

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// --- TOP MEDIA CARD ---
                Stack(
                  children: [
                    Container(
                      margin: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: post == null
                            ? Container(
                                height: heroHeight,
                                width: double.infinity,
                                color: Colors.grey.withValues(alpha: 0.1),
                              )
                            : Hero(
                                tag: 'post_${post.id}',
                                child: SizedBox(
                                  width: double.infinity,
                                  height: heroHeight,
                                  child: MediaWidget(
                                    fileUrl: post.fileUrl,
                                    mediaType: post.mediaType,
                                    useVideoCoverFit: true,
                                    useImageCoverFit: true,
                                    fixedMediaHeight: heroHeight,
                                  ),
                                ),
                              ),
                      ),
                    ),
                    Positioned(
                      top: 24,
                      left: 24,
                      child: GestureDetector(
                        onTap: () => Get.back(),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.4),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.arrow_back,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                /// --- ACTION BUTTONS & STATS ---
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      _actionIcon(
                        icon: controller.isLiked.value
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: controller.isLiked.value
                            ? Colors.red
                            : (theme.iconTheme.color ?? Colors.black),
                        label: "${controller.likesCount.value}",
                        onTap: post == null ? () {} : controller.toggleLike,
                      ),
                      const SizedBox(width: 16),
                      _actionIcon(
                        icon: Icons.chat_bubble_outline,
                        isSvg: true,
                        svgPath: "assets/images/Comment.svg",
                        color: theme.iconTheme.color ?? Colors.black,
                        label: "${post?.commentsCount ?? 0}",
                        onTap: () {
                          if (controller.postId > 0) {
                            _showCommentPopup(context, controller.postId);
                          }
                        },
                      ),
                      const SizedBox(width: 16),
                      _actionIcon(
                        icon: Icons.share_outlined,
                        isSvg: true,
                        svgPath: "assets/images/share.svg",
                        color: theme.iconTheme.color ?? Colors.black,
                        label: "${post?.viewsCount ?? 0}",
                        onTap: () {
                          final postWebUrl =
                              "https://www.cmionline.net/works/${post?.id}";
                          SharePlus.instance.share(
                            ShareParams(
                              text:
                                  "Take a look at this amazing post! 👇\n$postWebUrl",
                            ),
                          );
                        },
                      ),
                      const SizedBox(width: 16),
                      _actionIcon(
                        icon: Icons.file_download_outlined,
                        color: theme.iconTheme.color ?? Colors.black,
                        onTap: () {
                          final fileUrl = post?.fileUrl;
                          if (fileUrl != null && fileUrl.trim().isNotEmpty) {
                            DownloadService.downloadMedia(
                              context: context,
                              url: fileUrl,
                            );
                          }
                        },
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: controller.togglePush,
                        child: Text(
                          "Push 🚀 ${post?.pushesCount ?? 0}",
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: controller.isPushed.value
                                ? theme.colorScheme.primary
                                : theme.textTheme.bodyMedium?.color?.withValues(
                                    alpha: 0.7,
                                  ),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                /// --- USER INFO ---
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      NetworkUserAvatar(
                        imageUrl: post?.user?.profilePhoto,
                        displayName: post?.user?.name,
                        radius: 22,
                        onTap: () => controller.openProfile(post?.user?.id),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  post?.user?.name ?? "Unknown",
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.star,
                                  color: Colors.orange,
                                  size: 16,
                                ),
                              ],
                            ),
                            Text(
                              formattedDate(post?.createdAt ?? ""),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.textTheme.bodySmall?.color
                                    ?.withValues(alpha: 0.7),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                /// --- DESCRIPTION ---
                if (post?.description != null && post!.description!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Text(
                      post.description!,
                      style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
                    ),
                  ),

                const SizedBox(height: 12),

                /// --- MORE TO EXPLORE ---
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    "More to explore",
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _buildMoreToExplore(context),
                const SizedBox(height: 40),
              ],
            ),
          );
        }),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: Container(
          width: 56,
          height: 56,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
            ),
          ),
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
    );
  }

  Widget _actionIcon({
    required IconData icon,
    bool isSvg = false,
    String? svgPath,
    required Color color,
    String? label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          isSvg && svgPath != null
              ? SvgPicture.asset(
                  svgPath,
                  colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
                  height: 24,
                  width: 24,
                )
              : Icon(icon, color: color, size: 28),
          if (label != null) ...[
            const SizedBox(width: 6),
            Text(label, style: TextStyle(color: color, fontSize: 16)),
          ],
        ],
      ),
    );
  }

  Widget _buildMoreToExplore(BuildContext context) {
    final theme = Theme.of(context);

    return Obx(() {
      if (controller.morePosts.isEmpty) {
        return const SizedBox.shrink();
      }

      return MasonryGridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(5, 0, 5, 5),
        crossAxisCount: 2,
        crossAxisSpacing: 5,
        mainAxisSpacing: 10,
        itemCount: controller.morePosts.length,
        itemBuilder: (context, index) {
          final post = controller.morePosts[index];
          return _MoreToExploreTile(post: post, index: index, theme: theme);
        },
      );
    });
  }

  Future<void> _showCommentPopup(
    BuildContext context,
    dynamic originalPost, // Can be Work or CommunityPostModel
  ) async {
    final int? postId = originalPost is int
        ? originalPost
        : (originalPost is Work
              ? originalPost.id
              : (originalPost is community.CommunityPostModel
                    ? originalPost.id
                    : null));
    if (postId == null) return;

    final commentRepository = CommentRepository(
      CommentService(Get.find<ApiClient>()),
    );
    final commentController = CommentController(
      commentRepository,
      homerepository: Get.find<HomeRepository>(),
      fixedPostId: postId,
      onCommentsCountChanged: (newCount) {
        if (controller.work.value != null &&
            controller.work.value!.id == postId) {
          final w = controller.work.value!;
          w.commentsCount = newCount;
          controller.work.value = w;
          controller.work.refresh();
        }
      },
    );

    // Manually call onInit since we are not using Get.put
    commentController.onInit();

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
    );
  }
}

class _MoreToExploreTile extends StatelessWidget {
  const _MoreToExploreTile({
    required this.post,
    required this.index,
    required this.theme,
  });

  final community.CommunityPostModel post;
  final int index;
  final ThemeData theme;

  double _tileHeight() {
    final isVideo =
        isLikelyVideoUrl(post.fileUrl) ||
        (post.mediaType ?? '').toLowerCase().contains('video');

    if (isVideo) {
      return index.isEven ? 320 : 260;
    }

    switch (index % 4) {
      case 0:
        return 320;
      case 1:
        return 250;
      case 2:
        return 360;
      default:
        return 290;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isVideo =
        isLikelyVideoUrl(post.fileUrl) ||
        (post.mediaType ?? '').toLowerCase().contains('video');
    final tileHeight = _tileHeight();

    return GestureDetector(
      onTap: () {
        Get.offNamed(
          AppRoutes.pinterestDetail,
          arguments: post,
          preventDuplicates: false,
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: SizedBox(
              height: tileHeight,
              width: double.infinity,
              child: Hero(
                tag: 'post_${post.id}',
                child: isVideo
                    ? MediaWidget(
                        fileUrl: post.fileUrl,
                        mediaType: post.mediaType,
                        thumbnailUrl: post.thumbnailUrl,
                        previewImageUrl: post.thumbnailUrl,
                        compactNetworkCache: true,
                        playbackEnabled: true,
                        useVideoCoverFit: true,
                        fixedMediaHeight: tileHeight,
                      )
                    : MediaWidget(
                        fileUrl: post.fileUrl,
                        mediaType: post.mediaType,
                        thumbnailUrl: post.thumbnailUrl,
                        compactNetworkCache: true,
                        forGrid: true,
                      ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Row(
              children: [
                NetworkUserAvatar(
                  imageUrl: post.user?.profilePhoto,
                  displayName: post.user?.name,
                  radius: 15,
                  onTap: () {
                    final userId = post.user?.id;
                    if (userId != null) {
                      Get.toNamed(AppRoutes.profile, arguments: userId);
                    }
                  },
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    post.user?.name ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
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
