import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../core/constants/network_image_cache.dart';
import '../../../../core/utils/helpers.dart';
import '../../../../core/widgets/network_user_avatar.dart';
import '../../../../data/services/download_service.dart';
import '../../../routes/app_routes.dart';
import '../home_controller.dart';
import '../widget/media_widget.dart';

class NormalFeedScreen extends GetView<HomeController> {
  const NormalFeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value && controller.posts.isEmpty) {
            return ListView.builder(
              itemCount: 5,
              itemBuilder: (_, __) => const PostShimmer(),
            );
          }

          if (!controller.isLoading.value &&
              controller.posts.isEmpty &&
              controller.feedLoadError.value != null) {
            return RefreshIndicator(
              onRefresh: () => controller.refreshPosts(),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height: MediaQuery.sizeOf(context).height * 0.5,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              controller.feedLoadError.value!,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyLarge,
                            ),
                            const SizedBox(height: 16),
                            FilledButton(
                              onPressed: () => controller.refreshPosts(),
                              child: const Text('Try again'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          if (!controller.isLoading.value && controller.posts.isEmpty) {
            return RefreshIndicator(
              onRefresh: () => controller.refreshPosts(),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height: MediaQuery.sizeOf(context).height * 0.35,
                    child: Center(
                      child: Text(
                        'No posts yet. Pull down to refresh.',
                        style: theme.textTheme.bodyLarge,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => controller.refreshPosts(),
            child: ListView.builder(
              controller: controller.normalFeedScrollController,
              itemCount: controller.posts.length + 1,
              itemBuilder: (context, index) {
                final postsCount = controller.posts.length;
                final insertIndex = postsCount > 2 ? 2 : postsCount;

                if (index == insertIndex) return _followTalentsSection(context);

                final postIndex = index > insertIndex ? index - 1 : index;
                final post = controller.posts[postIndex];

                return _postItem(context, theme, post, controller);
              },
            ),
          );
        }),
      ),
    );
  }
}

Widget _postItem(
  BuildContext context,
  ThemeData theme,
  post,
  HomeController controller,
) {
  return Card(
    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(14).copyWith(right: 0),
          child: Row(
            children: [
              NetworkUserAvatar(
                imageUrl: post.user?.profilePhoto,
                displayName: post.user?.name,
                radius: 20,
                onTap: () {
                  final userId = post.user?.id;
                  if (userId != null) {
                    Get.toNamed(AppRoutes.profile, arguments: userId);
                  }
                },
              ),
              const SizedBox(width: 10),
              Text(post.user?.name ?? "", style: theme.textTheme.titleMedium),
              const Icon(Icons.star, color: Colors.orange, size: 15),
              const Spacer(),
              PopupMenuButton(
                icon: const Icon(Icons.more_vert),
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'download',
                    onTap: () {
                      DownloadService.downloadMedia(
                        context: context,
                        url: post.fileUrl,
                      );
                    },
                    child: const Text("Download"),
                  ),
                ],
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: () => Get.toNamed(AppRoutes.pinterestDetail, arguments: post),
          child: Hero(
            tag: 'post_${post.id}',
            child: MediaWidget(
              fileUrl: post.fileUrl,
              mediaType: post.mediaType,
              compactNetworkCache: true,
              useVideoCoverFit: true,
              useImageCoverFit: true,
              fixedMediaHeight: 400,
            ),
          ),
        ),
        Obx(() {
          final index = controller.posts.indexOf(post);
          final updatedPost = controller.posts[index];

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () async => await controller.toggleLike(index),
                  child: Row(
                    children: [
                      Icon(
                        updatedPost.isLiked == true
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: updatedPost.isLiked == true
                            ? Colors.red
                            : Colors.grey,
                      ),
                      const SizedBox(width: 4),
                      Text("${updatedPost.likesCount ?? 0}"),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                GestureDetector(
                  onTap: () =>
                      Get.toNamed(AppRoutes.comment, arguments: post.id),
                  child: SvgPicture.asset(
                    "assets/images/Comment.svg",
                    height: 18,
                  ),
                ),
                const SizedBox(width: 4),
                Text("${post.commentsCount ?? 0}"),
                const SizedBox(width: 16),
                GestureDetector(
                  onTap: () {
                    final postWebUrl =
                        "https://www.cmionline.net/works/${post.id}";
                    SharePlus.instance.share(
                      ShareParams(
                        text:
                            "Take a look at this amazing post here! 👇\n$postWebUrl",
                      ),
                    );
                  },
                  child: SvgPicture.asset(
                    "assets/images/share.svg",
                    height: 18,
                  ),
                ),
                const SizedBox(width: 4),
                Text("${post.viewsCount ?? 0}"),
                const Spacer(),
                GestureDetector(
                  onTap: () => controller.togglePush(index),
                  child: Row(
                    children: [
                      Text(
                        post.isPushed == true ? "Pushed" : "Push",
                        style: TextStyle(
                          color: post.isPushed == true
                              ? theme.colorScheme.primary
                              : Colors.grey,
                        ),
                      ),
                      Icon(
                        Icons.rocket_launch,
                        color: post.isPushed == true
                            ? theme.colorScheme.primary
                            : Colors.grey,
                        size: 18,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Text("${post.pushesCount ?? 0}"),
              ],
            ),
          );
        }),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            formattedDate(post.createdAt ?? ""),
            style: theme.textTheme.bodySmall,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            post.description ?? "",
            style: theme.textTheme.bodySmall!.copyWith(
              color: const Color(0xff707070),
            ),
          ),
        ),
        GestureDetector(
          onTap: () => Get.toNamed(AppRoutes.comment, arguments: post.id),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              "View All ${post.commentsCount ?? 0} comments",
              style: theme.textTheme.bodySmall,
            ),
          ),
        ),
        const SizedBox(height: 20),
      ],
    ),
  );
}

Widget _followTalentsSection(BuildContext context) {
  String? safeImage(String? url) {
    if (url == null || url.isEmpty) return null;
    if (url.contains('ui-avatars.com') && !url.contains('format=png')) {
      return "$url&format=png";
    }
    if (url.toLowerCase().endsWith('.svg')) {
      return null;
    }
    return url;
  }

  final HomeController controller = Get.find();
  final theme = Theme.of(context);

  return Obx(() {
    if (controller.isTalentsLoading.value) {
      return const SizedBox(
        height: 180,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (controller.talents.isEmpty) {
      return const SizedBox();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text("Follow Talents", style: theme.textTheme.titleLarge),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 180,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(left: 16),
            itemCount: controller.talents.length,
            itemBuilder: (context, index) {
              final talent = controller.talents[index];
              final image = safeImage(talent.profilePhoto);

              return Container(
                width: 140,
                margin: const EdgeInsets.only(right: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      offset: const Offset(0, 1),
                      blurRadius: 0,
                      spreadRadius: 1,
                      color: Colors.grey.shade200,
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: image == null
                          ? Container(
                              width: 140,
                              height: 180,
                              color: Colors.grey.shade300,
                              alignment: Alignment.center,
                              child: const Icon(Icons.person),
                            )
                          : CachedNetworkImage(
                              imageUrl: image,
                              width: 140,
                              height: 180,
                              fit: BoxFit.cover,
                              memCacheWidth: NetworkImageCache.talentMemW,
                              memCacheHeight: NetworkImageCache.talentMemH,
                              maxWidthDiskCache: NetworkImageCache.talentDiskW,
                              maxHeightDiskCache: NetworkImageCache.talentDiskH,
                              placeholder: (_, __) =>
                                  Container(color: Colors.grey.shade300),
                              errorWidget: (_, __, ___) =>
                                  const Icon(Icons.person),
                            ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: const LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [Colors.black87, Colors.transparent],
                        ),
                      ),
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          talent.name ?? "",
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            controller.toggleFollow(index);
                          },
                          child: Container(
                            height: 26,
                            margin: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: theme.colorScheme.primary,
                              ),
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: Center(
                              child: Text(
                                talent.isFollowing == true
                                    ? "Following"
                                    : "Follow",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 30),
      ],
    );
  });
}

class PostShimmer extends StatelessWidget {
  const PostShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Shimmer.fromColors(
        baseColor: Colors.grey.shade300,
        highlightColor: Colors.grey.shade100,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Container(width: 120, height: 15, color: Colors.white),
              ],
            ),
            const SizedBox(height: 16),
            Container(height: 200, width: double.infinity, color: Colors.white),
            const SizedBox(height: 16),
            Container(height: 15, width: 200, color: Colors.white),
            const SizedBox(height: 8),
            Container(height: 15, width: 150, color: Colors.white),
          ],
        ),
      ),
    );
  }
}
