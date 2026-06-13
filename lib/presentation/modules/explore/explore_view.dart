import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:showit/core/widgets/network_user_avatar.dart';
import '../../../data/models/user_search_model.dart';
import 'package:showit/core/utils/media_source_validator.dart';
import 'package:showit/presentation/modules/home/widget/media_widget.dart';
import '../../../core/constants/app_colors.dart';
import '../../routes/app_routes.dart';
import '../main/main_controller.dart';
import 'explore_controller.dart';

class ExploreView extends GetView<ExploreController> {
  const ExploreView({super.key});

  @override
  Widget build(BuildContext context) {
    controller.scheduleInitialLoadForNextFrame();

    final theme = Theme.of(context);
    final mainController = Get.find<MainController>();

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragEnd: (details) {
          final velocity = details.primaryVelocity ?? 0;
          if (velocity < -300) {
            Get.toNamed(AppRoutes.reels);
          } else if (velocity > 300) {
            mainController.changeTab(3);
          }
        },
        child: SafeArea(
          child: Column(
            children: [
              Obx(() {
                final isSearching =
                    controller.hasActiveUserSearch ||
                    controller.isSearchingUsers.value ||
                    controller.userSearchError.value != null;

                if (isSearching) {
                  return Container(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    alignment: Alignment.centerLeft,
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Search results for "${controller.activeSearchQuery.value ?? ''}"',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: controller.clearUserSearch,
                          child: const Text('Clear'),
                        ),
                      ],
                    ),
                  );
                }

                return Container(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 12),

                      /// SORT FILTER TABS
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: List.generate(
                            controller.filters.length,
                            (index) => GestureDetector(
                              onTap: () => controller.changeFilter(index),
                              child: Container(
                                margin: const EdgeInsets.only(right: 10),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color:
                                        controller.selectedFilter.value == index
                                        ? AppColors.primary
                                        : theme.dividerColor,
                                  ),
                                ),
                                child: Text(
                                  controller.filters[index]
                                      .replaceAll("_", " ")
                                      .toUpperCase(),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontSize: 12,
                                    color:
                                        controller.selectedFilter.value == index
                                        ? AppColors.primary
                                        : AppColors.lightTextSecondary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),

              Expanded(
                child: Obx(() {
                  if (controller.hasActiveUserSearch ||
                      controller.isSearchingUsers.value ||
                      controller.userSearchError.value != null) {
                    return _buildUserSearchResults(context, theme, controller);
                  }

                  if (controller.isLoading.value && controller.posts.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (!controller.isLoading.value &&
                      controller.posts.isEmpty &&
                      controller.exploreLoadError.value != null) {
                    return RefreshIndicator(
                      onRefresh: controller.refreshPosts,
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
                                      controller.exploreLoadError.value!,
                                      textAlign: TextAlign.center,
                                      style: theme.textTheme.bodyLarge,
                                    ),
                                    const SizedBox(height: 16),
                                    FilledButton(
                                      onPressed: controller.refreshPosts,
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

                  return RefreshIndicator(
                    onRefresh: controller.refreshPosts,
                    color: theme.colorScheme.primary,
                    child: MasonryGridView.count(
                      controller: controller.scrollController,
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      itemCount: controller.posts.length,
                      itemBuilder: (context, index) {
                        final post = controller.posts[index];
                        return _ExploreMediaTile(post: post);
                      },
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _buildUserSearchResults(
  BuildContext context,
  ThemeData theme,
  ExploreController controller,
) {
  if (controller.isSearchingUsers.value && controller.searchedUsers.isEmpty) {
    return const Center(child: CircularProgressIndicator());
  }

  if (controller.userSearchError.value != null &&
      controller.searchedUsers.isEmpty) {
    return RefreshIndicator(
      onRefresh: () => controller.searchUsers(
        controller.activeSearchQuery.value ?? controller.searchController.text,
      ),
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
                      controller.userSearchError.value!,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => controller.searchUsers(
                        controller.activeSearchQuery.value ??
                            controller.searchController.text,
                      ),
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

  if (controller.searchedUsers.isEmpty) {
    return RefreshIndicator(
      onRefresh: () => controller.searchUsers(
        controller.activeSearchQuery.value ?? controller.searchController.text,
      ),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.5,
            child: Center(
              child: Text(
                'No profiles found.',
                style: theme.textTheme.bodyLarge,
              ),
            ),
          ),
        ],
      ),
    );
  }

  return RefreshIndicator(
    onRefresh: () => controller.searchUsers(
      controller.activeSearchQuery.value ?? controller.searchController.text,
    ),
    child: LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 700;

        if (isWide) {
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            physics: const AlwaysScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 2.8,
            ),
            itemCount: controller.searchedUsers.length,
            itemBuilder: (context, index) {
              return _SearchUserCard(user: controller.searchedUsers[index]);
            },
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: controller.searchedUsers.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            return _SearchUserCard(user: controller.searchedUsers[index]);
          },
        );
      },
    ),
  );
}

class _SearchUserCard extends StatelessWidget {
  const _SearchUserCard({required this.user});

  final SearchUser user;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () {
        if (user.id != null) {
          Get.toNamed(AppRoutes.profile, arguments: user.id);
        }
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: theme.dividerColor.withValues(alpha: 0.35)),
        ),
        child: Row(
          children: [
            NetworkUserAvatar(
              imageUrl: user.profilePhoto,
              displayName: user.displayName,
              radius: 26,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'User ID: ${user.id ?? '-'}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user.displayName.isNotEmpty
                        ? user.displayName
                        : (user.email ?? user.studentId ?? ''),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.textTheme.bodySmall?.color?.withValues(
                        alpha: 0.72,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.chevron_right,
              color: theme.iconTheme.color?.withValues(alpha: 0.55),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExploreMediaTile extends StatefulWidget {
  const _ExploreMediaTile({required this.post});

  final dynamic post;

  @override
  State<_ExploreMediaTile> createState() => _ExploreMediaTileState();
}

class _ExploreMediaTileState extends State<_ExploreMediaTile> {
  ImageProvider? _provider;
  double? _aspectRatio;
  ImageStream? _stream;
  ImageStreamListener? _listener;

  bool get _isVideo =>
      isLikelyVideoUrl(widget.post.fileUrl) ||
      (widget.post.mediaType ?? '').toLowerCase().contains('video');

  String? get _sourceUrl {
    if (_isVideo) {
      return widget.post.thumbnailUrl;
    }
    return widget.post.fileUrl ?? widget.post.thumbnailUrl;
  }

  double get _fallbackAspectRatio => _isVideo ? 0.82 : 0.78;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadAspectRatio();
  }

  @override
  void didUpdateWidget(covariant _ExploreMediaTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.post.fileUrl != widget.post.fileUrl ||
        oldWidget.post.thumbnailUrl != widget.post.thumbnailUrl ||
        oldWidget.post.mediaType != widget.post.mediaType) {
      _detach();
      _provider = null;
      _aspectRatio = null;
      _loadAspectRatio();
    }
  }

  @override
  void dispose() {
    _detach();
    super.dispose();
  }

  void _loadAspectRatio() {
    if (_provider != null || _listener != null) return;

    final url = _sourceUrl;
    if (url == null || url.trim().isEmpty) {
      _aspectRatio = _fallbackAspectRatio;
      return;
    }

    // Use CachedNetworkImageProvider to avoid downloading the image twice
    // (once for aspect-ratio probe, once to display). Both operations now
    // share the same disk-cache entry.
    final provider = CachedNetworkImageProvider(url);
    final stream = provider.resolve(createLocalImageConfiguration(context));
    _provider = provider;
    _stream = stream;
    _listener = ImageStreamListener(
      (imageInfo, _) {
        if (!mounted) return;
        setState(() {
          _aspectRatio = imageInfo.image.width / imageInfo.image.height;
        });
      },
      onError: (_, __) {
        if (!mounted) return;
        setState(() {
          _aspectRatio = _fallbackAspectRatio;
        });
      },
    );
    stream.addListener(_listener!);
  }

  void _detach() {
    if (_stream != null && _listener != null) {
      _stream!.removeListener(_listener!);
    }
    _stream = null;
    _listener = null;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        final aspectRatio = (_aspectRatio ?? _fallbackAspectRatio).clamp(
          0.55,
          1.35,
        );
        final calculatedHeight = width / aspectRatio;
        final minimumHeight = width * 1.18;
        final height = math.max(calculatedHeight, minimumHeight);

        return GestureDetector(
          onTap: () {
            Get.toNamed(AppRoutes.pinterestDetail, arguments: widget.post);
          },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              height: height,
              width: double.infinity,
              child: Hero(
                tag: 'post_${widget.post.id}',
                child: MediaWidget(
                  fileUrl: widget.post.fileUrl,
                  mediaType: widget.post.mediaType,
                  thumbnailUrl: widget.post.thumbnailUrl,
                  previewImageUrl: widget.post.thumbnailUrl,
                  showThumbnailOnly: _isVideo,
                  compactNetworkCache: true,
                  useImageCoverFit: true,
                  useVideoCoverFit: true,
                  fixedMediaHeight: height,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
