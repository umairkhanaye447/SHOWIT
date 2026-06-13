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
              color: theme.colorScheme.primary,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height: MediaQuery.sizeOf(context).height * 0.45,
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
            color: theme.colorScheme.primary,
            child: MasonryGridView.count(
              controller: controller.scrollController,
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: const EdgeInsets.fromLTRB(4, 10, 4, 20),
              crossAxisCount: 2,
              crossAxisSpacing: 8,
              mainAxisSpacing: 4,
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

class _FeedPostTile extends StatefulWidget {
  const _FeedPostTile({
    required this.post,
    required this.index,
    required this.theme,
  });

  final CommunityPostModel post;
  final int index;
  final ThemeData theme;

  @override
  State<_FeedPostTile> createState() => _FeedPostTileState();
}

class _FeedPostTileState extends State<_FeedPostTile>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  static const double _heightScale = 1.15;

  double _tileHeight() {
    final isVideo =
        isLikelyVideoUrl(widget.post.fileUrl) ||
        (widget.post.mediaType ?? '').toLowerCase().contains('video');

    if (isVideo) {
      return (widget.index.isEven ? 360 : 320) * _heightScale;
    }

    switch (widget.index % 4) {
      case 0:
        return 360 * _heightScale;
      case 1:
        return 320 * _heightScale;
      case 2:
        return 400 * _heightScale;
      default:
        return 340 * _heightScale;
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final isVideo =
        isLikelyVideoUrl(widget.post.fileUrl) ||
        (widget.post.mediaType ?? '').toLowerCase().contains('video');
    final tileHeight = _tileHeight();

    return GestureDetector(
      onTap: () {
        Get.toNamed(AppRoutes.pinterestDetail, arguments: widget.post);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Hero(
              tag: 'post_${widget.post.id}',
              placeholderBuilder: (context, size, child) => child,
              flightShuttleBuilder:
                  (
                    flightContext,
                    animation,
                    flightDirection,
                    fromHeroContext,
                    toHeroContext,
                  ) {
                    final heroChild =
                        flightDirection == HeroFlightDirection.push
                        ? (fromHeroContext.widget as Hero).child
                        : (toHeroContext.widget as Hero).child;
                    return FadeTransition(
                      opacity: animation.drive(
                        Tween<double>(
                          begin: 0.0,
                          end: 1.0,
                        ).chain(CurveTween(curve: Curves.easeInOut)),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: heroChild,
                      ),
                    );
                  },
              child: isVideo
                  ? SizedBox(
                      height: tileHeight,
                      width: double.infinity,
                      child: MediaWidget(
                        fileUrl: widget.post.fileUrl,
                        mediaType: widget.post.mediaType,
                        thumbnailUrl: widget.post.thumbnailUrl,
                        previewImageUrl: widget.post.thumbnailUrl,
                        compactNetworkCache: true,
                        // Grid tiles show thumbnail only — full playback only
                        // in the detail view. This prevents OOM from too many
                        // simultaneous ExoPlayer instances.
                        showThumbnailOnly: true,
                        playbackEnabled: false,
                        useVideoCoverFit: true,
                        fixedMediaHeight: tileHeight,
                        onMediaTap: () {
                          Get.toNamed(
                            AppRoutes.pinterestDetail,
                            arguments: widget.post,
                          );
                        },
                      ),
                    )
                  : MediaWidget(
                      fileUrl: widget.post.fileUrl,
                      mediaType: widget.post.mediaType,
                      thumbnailUrl: widget.post.thumbnailUrl,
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
                  imageUrl: widget.post.user?.profilePhoto,
                  displayName: widget.post.user?.name,
                  radius: 15,
                  onTap: () {
                    final userId = widget.post.user?.id;
                    if (userId != null) {
                      Get.toNamed(AppRoutes.profile, arguments: userId);
                    }
                  },
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.post.user?.name ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: widget.theme.textTheme.labelLarge?.copyWith(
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
      padding: const EdgeInsets.fromLTRB(4, 12, 4, 24),
      child: MasonryGridView.count(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 4,
        itemCount: 6,
        itemBuilder: (_, index) => _FeedTileShimmer(index: index),
      ),
    );
  }
}

class _FeedTileShimmer extends StatelessWidget {
  const _FeedTileShimmer({required this.index});

  final int index;
  static const double _heightScale = 1.20;

  @override
  Widget build(BuildContext context) {
    final tileHeight = switch (index % 4) {
      0 => 340.0 * _heightScale,
      1 => 280.0 * _heightScale,
      2 => 380.0 * _heightScale,
      _ => 310.0 * _heightScale,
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
