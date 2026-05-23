import 'package:flutter/material.dart';
import 'package:showit/core/widgets/network_user_avatar.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';
import 'package:showit/presentation/modules/userprofile/user_profile_controller.dart';
import 'package:showit/presentation/routes/app_routes.dart';
import '../home/widget/media_widget.dart';
import '../comment/comment_controller.dart';

class UserProfileView extends GetView<UserProfileController> {
  const UserProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: Obx(() {
        // Show shimmer for profile
        if (controller.isProfileLoading.value) {
          return _buildShimmer(theme);
        }

        if (!controller.isProfileLoading.value &&
            !controller.hasProfileData.value &&
            controller.profileLoadError.value != null) {
          return RefreshIndicator(
            onRefresh: controller.refreshAll,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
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
                            controller.profileLoadError.value!,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyLarge,
                          ),
                          const SizedBox(height: 16),
                          FilledButton(
                            onPressed: controller.refreshAll,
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

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 15),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  NetworkUserAvatar(
                    imageUrl: controller.profilePhoto.value,
                    displayName: controller.name.value,
                    radius: 30,
                    useLargeCache: true,
                  ),

                  const SizedBox(width: 16),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        buildStat(
                          theme,
                          controller.posts.value.toString(),
                          "Posts",
                        ),
                        buildStat(
                          theme,
                          controller.followers.value.toString(),
                          "Followers",
                        ),
                        buildStat(
                          theme,
                          controller.following.value.toString(),
                          "Following",
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Obx(
                    () => Text(
                      controller.name.value,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Obx(() {
                    final bio = controller.bio.value.trim();
                    if (bio.isEmpty) return const SizedBox.shrink();
                    final displayBio = bio.length > 70
                        ? '${bio.substring(0, 70)}...'
                        : bio;
                    return Text(
                      displayBio,
                      style: theme.textTheme.bodyMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 15),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    Get.toNamed(AppRoutes.editProfile);
                  },
                  child: const Text("Edit Profile"),
                ),
              ),
            ),
            const SizedBox(height: 15),
            Expanded(
              child: Obx(() {
                // Shimmer for works
                if (controller.isWorksLoading.value) {
                  return _buildGridShimmer();
                }

                if (controller.worksList.isEmpty) {
                  if (controller.worksLoadError.value != null) {
                    return RefreshIndicator(
                      onRefresh: controller.fetchWorks,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          SizedBox(
                            height: MediaQuery.sizeOf(context).height * 0.28,
                            child: Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      controller.worksLoadError.value!,
                                      textAlign: TextAlign.center,
                                      style: theme.textTheme.bodyMedium,
                                    ),
                                    const SizedBox(height: 12),
                                    FilledButton(
                                      onPressed: controller.fetchWorks,
                                      child: const Text("Try again"),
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
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.grid_on_outlined,
                          size: 60,
                          color: theme.colorScheme.onSurface.withOpacity(0.4),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          "No Posts Yet",
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: controller.worksList.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 6,
                    mainAxisSpacing: 6,
                  ),
                  itemBuilder: (context, index) {
                    final work = controller.worksList[index];

                    return GestureDetector(
                      onTap: () {
                        Get.delete<CommentController>();
                        Get.toNamed(
                          AppRoutes.comment,
                          arguments: {
                            'postId': work.id,
                            'initialWork': work.toJson(),
                          },
                          preventDuplicates: true,
                        );
                      },
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child:
                            (work.fileUrl != null && work.fileUrl!.isNotEmpty)
                            ? MediaWidget(
                                fileUrl: work.fileUrl,
                                mediaType: work.mediaType,
                                thumbnailUrl: work.thumbnailUrl,
                                showThumbnailOnly: true,
                                compactNetworkCache: true,
                              )
                            : Container(color: Colors.grey.shade300),
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        );
      }),
    );
  }

  // ---------------- Shimmer Widgets ----------------

  Widget _buildShimmer(ThemeData theme) {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Column(
        children: [
          const SizedBox(height: 20),
          Row(
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: List.generate(
                    3,
                    (index) =>
                        Container(height: 20, width: 60, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(height: 20, width: 150, color: Colors.white),
                const SizedBox(height: 8),
                Container(
                  height: 14,
                  width: double.infinity,
                  color: Colors.white,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGridShimmer() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: GridView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: 9,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 6,
          mainAxisSpacing: 6,
        ),
        itemBuilder: (context, index) {
          return Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
          );
        },
      ),
    );
  }

  Widget buildStat(ThemeData theme, String count, String label) {
    return Column(
      children: [
        Text(
          count,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(label),
      ],
    );
  }
}
