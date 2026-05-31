import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../core/utils/media_source_validator.dart';
import '../../../../core/widgets/network_user_avatar.dart';
import '../../../../data/models/community_post_model.dart';
import '../../../routes/app_routes.dart';
import '../home_controller.dart';
import '../widget/media_widget.dart';

class VideoFeedScreen extends GetView<HomeController> {
  const VideoFeedScreen({super.key});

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
            return const _GridLoadingState();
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
            child: MasonryGridView.count(
              controller: controller.scrollController,
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              itemCount:
                  controller.posts.length + (controller.hasMoreFeed ? 1 : 0),
              itemBuilder: (context, index) {
                if (index >= controller.posts.length) {
                  return const _LoadMoreTile();
                }

                final post = controller.posts[index];
                return _FeedPostTile(post: post, index: index, theme: theme);
              },
            ),
          );
        }),
      ),
    );
  }
}

class _FeedPostTile extends StatelessWidget {
  const _FeedPostTile({
    required this.post,
    required this.index,
    required this.theme,
  });

  final CommunityPostModel post;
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
        Get.toNamed(AppRoutes.pinterestDetail, arguments: post);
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
                      color: Colors.black87,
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

class _GridLoadingState extends StatelessWidget {
  const _GridLoadingState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
      child: MasonryGridView.count(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        itemCount: 6,
        itemBuilder: (_, index) => _FeedTileShimmer(index: index),
      ),
    );
  }
}

class _FeedTileShimmer extends StatelessWidget {
  const _FeedTileShimmer({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    final tileHeight = switch (index % 4) {
      0 => 320.0,
      1 => 250.0,
      2 => 360.0,
      _ => 290.0,
    };

    return Shimmer.fromColors(
      baseColor: Colors.grey.shade200,
      highlightColor: Colors.grey.shade100,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: tileHeight,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  height: 12,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
        ],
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
