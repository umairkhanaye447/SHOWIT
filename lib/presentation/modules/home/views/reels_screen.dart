import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/utils/media_source_validator.dart';
import '../../../../data/models/community_post_model.dart';
import '../home_controller.dart';
import '../widget/media_widget.dart';

class ReelsScreen extends GetView<HomeController> {
  const ReelsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final height = MediaQuery.sizeOf(context).height;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        bottom: false,
        child: Obx(() {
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
            itemCount: videoPosts.length,
            itemBuilder: (context, index) {
              final post = videoPosts[index];
              return Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(
                    color: Colors.black,
                    child: MediaWidget(
                      fileUrl: post.fileUrl,
                      mediaType: post.mediaType,
                      playbackEnabled: true,
                      useVideoCoverFit: true,
                      useNaturalVideoHeight: false,
                      fixedMediaHeight: height,
                    ),
                  ),
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 24,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          post.user?.name ?? '',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          post.description ?? '',
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          );
        }),
      ),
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
