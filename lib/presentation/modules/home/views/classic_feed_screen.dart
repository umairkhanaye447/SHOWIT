import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../core/widgets/network_user_avatar.dart';
import '../../../../data/models/community_post_model.dart';
import '../../../routes/app_routes.dart';
import '../home_controller.dart';
import '../widget/media_widget.dart';

class ClassicFeedScreen extends GetView<HomeController> {
  const ClassicFeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final background = Colors.white;

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        top: false,
        bottom: false,
        child: Obx(() {
          if (controller.isLoading.value && controller.posts.isEmpty) {
            return const _ListLoadingState();
          }

          if (!controller.isLoading.value &&
              controller.posts.isEmpty &&
              controller.feedLoadError.value != null) {
            return RefreshIndicator(
              onRefresh: () => controller.refreshPosts(),
              color: theme.colorScheme.primary,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  SizedBox(
                    height: MediaQuery.sizeOf(context).height * 0.55,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              controller.feedLoadError.value!,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: Colors.black87,
                              ),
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
              color: theme.colorScheme.primary,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height: MediaQuery.sizeOf(context).height * 0.45,
                    child: Center(
                      child: Text(
                        'No posts yet. Pull down to refresh.',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: Colors.black87,
                        ),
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
            color: theme.colorScheme.primary,
            child: ListView.builder(
              controller: controller.scrollController,
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: const EdgeInsets.fromLTRB(16, 64, 16, 84),
              itemCount:
                  controller.posts.length + (controller.hasMoreFeed ? 1 : 0),
              itemBuilder: (context, index) {
                if (index >= controller.posts.length) {
                  return const _LoadMoreTile();
                }

                final post = controller.posts[index];
                return _ClassicFeedPostCard(
                  post: post,
                  index: index,
                  theme: theme,
                  controller: controller,
                );
              },
            ),
          );
        }),
      ),
    );
  }
}

class _ClassicFeedPostCard extends StatelessWidget {
  const _ClassicFeedPostCard({
    required this.post,
    required this.index,
    required this.theme,
    required this.controller,
  });

  final CommunityPostModel post;
  final int index;
  final ThemeData theme;
  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 4,
      shadowColor: Colors.black.withValues(alpha: 0.16),
      margin: const EdgeInsets.only(bottom: 20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: Colors.grey.shade100, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Header
          Padding(
            padding: const EdgeInsets.all(12.0),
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
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              post.user?.name ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: Colors.black87,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.star,
                            color: Colors.orange,
                            size: 15,
                          ),
                        ],
                      ),
                      if (post.title != null && post.title!.trim().isNotEmpty)
                        Text(
                          post.title!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.black54,
                          ),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.more_horiz, color: Colors.black54),
                  onPressed: () {},
                ),
              ],
            ),
          ),

          /// Post Media
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              color: Colors.grey.shade50,
              child: MediaWidget(
                fileUrl: post.fileUrl,
                mediaType: post.mediaType,
                thumbnailUrl: post.thumbnailUrl,
                showThumbnailOnly: false,
                playbackEnabled: true,
                useVideoContainFit: true,
                useNaturalVideoHeight: true,
                useNaturalImageHeight: true,
                fixedMediaHeight: 340,
              ),
            ),
          ),

          /// Actions
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                /// Like
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => controller.toggleLike(index),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          post.isLiked == true
                              ? Icons.favorite
                              : Icons.favorite_border,
                          color: post.isLiked == true
                              ? Colors.redAccent
                              : Colors.black87,
                          size: 24,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${post.likesCount ?? 0}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.black87,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 24),

                /// Comment
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    Get.toNamed(AppRoutes.comment, arguments: post.id);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SvgPicture.asset(
                          'assets/images/Comment.svg',
                          height: 20,
                          width: 20,
                          colorFilter: const ColorFilter.mode(
                            Colors.black87,
                            BlendMode.srcIn,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${post.commentsCount ?? 0}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.black87,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 24),

                /// Push
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => controller.togglePush(index),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          post.isPushed == true
                              ? Icons.rocket_launch
                              : Icons.rocket_launch_outlined,
                          color: post.isPushed == true
                              ? Colors.amberAccent
                              : Colors.black87,
                          size: 22,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${post.pushesCount ?? 0}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.black87,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),

                /// Share
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: SvgPicture.asset(
                    'assets/images/share.svg',
                    height: 20,
                    width: 20,
                    colorFilter: const ColorFilter.mode(
                      Colors.black87,
                      BlendMode.srcIn,
                    ),
                  ),
                  onPressed: () {
                    final postWebUrl =
                        'https://www.cmionline.net/works/${post.id}';
                    Share.share(
                      'Check out this post on Showit! 👇\n$postWebUrl',
                    );
                  },
                ),
              ],
            ),
          ),

          /// Description Caption
          if (post.description != null && post.description!.trim().isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
              child: RichText(
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                text: TextSpan(
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.black87,
                    height: 1.3,
                  ),
                  children: [
                    TextSpan(
                      text: '${post.user?.name ?? ""}  ',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: Colors.black,
                      ),
                    ),
                    TextSpan(
                      text: post.description!,
                      style: TextStyle(
                        color: Colors.black.withValues(alpha: 0.76),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ListLoadingState extends StatelessWidget {
  const _ListLoadingState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 64, 16, 24),
      child: ListView.builder(
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 3,
        itemBuilder: (_, index) => const _FeedListCardShimmer(),
      ),
    );
  }
}

class _FeedListCardShimmer extends StatelessWidget {
  const _FeedListCardShimmer();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade200,
      highlightColor: Colors.grey.shade100,
      child: Card(
        color: Colors.white,
        margin: const EdgeInsets.only(bottom: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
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
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 12,
                          width: 120,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          height: 8,
                          width: 80,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(height: 320, color: Colors.white),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                height: 12,
                width: 200,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadMoreTile extends StatelessWidget {
  const _LoadMoreTile();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 84,
      child: Center(child: CircularProgressIndicator()),
    );
  }
}
