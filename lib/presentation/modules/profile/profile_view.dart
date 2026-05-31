import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showit/core/widgets/network_user_avatar.dart';
import 'package:showit/core/widgets/circle_back_arrow.dart';
import 'package:showit/presentation/modules/chat/chat_controller.dart';
import 'package:showit/presentation/modules/profile/widgets/gradient_btn.dart';
import 'package:showit/presentation/modules/profile/widgets/outlined_btn.dart';
import 'package:showit/presentation/routes/app_routes.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import '../home/widget/media_widget.dart';
import '../comment/comment_controller.dart';
import 'profile_controller.dart';

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surfaceVariant,

      body: Obx(() {
        /// loading
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final user = controller.profile.value.data?.user;
        final stats = controller.profile.value.data?.statistics;

        return Column(
          children: [
            /// TOP WHITE CONTAINER
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ).copyWith(top: 30),

              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                boxShadow: [
                  BoxShadow(
                    color: theme.shadowColor.withOpacity(0.1),
                    blurRadius: 5,
                    spreadRadius: 2,
                  ),
                ],
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(30),
                ),
              ),
              child: ClipRect(
                child: Column(
                  children: [
                    /// TOP BAR
                    const SizedBox(height: 5),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        CircleBackArrow(
                          icon: Icons.arrow_back_rounded,
                          color: theme.colorScheme.primary,
                          callback: () {
                            //Get.offNamed( AppRoutes.comment,);//as no need refresh data
                            Get.back();
                          },
                        ),
                      ],
                    ),

                    /// PROFILE IMAGE STACK
                    Stack(
                      alignment: Alignment.center,
                      clipBehavior: Clip.none,
                      children: [
                        NetworkUserAvatar(
                          imageUrl: user?.profilePhoto,
                          displayName: user?.name,
                          radius: 55,
                          useLargeCache: true,
                        ),

                        /// Offline Status
                        Positioned(
                          right: -30,
                          top: 43,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              // color: theme.colorScheme.surface,
                              color: Colors.transparent,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: const Color(0xff30D7EB),
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.circle,
                                  size: 5,
                                  color: Colors.pink, // Matching screenshot
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  "Offline",
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: Colors.pink,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 5),

                    /// ✅ USER NAME
                    Text(
                      user?.name ?? "",
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 2),

                    /// ✅ LAST SEEN
                    Text(
                      "User profile",
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.grey,
                      ),
                    ),

                    const SizedBox(height: 12),

                    /// BUTTONS (unchanged)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Obx(
                          () => GestureDetector(
                            onTap: controller.isTogglingFollow.value
                                ? null
                                : controller.toggleFollow,
                            child: controller.isFollowing.value
                                ? const OutlinedBtn(
                                    "Unfollow",
                                  ) // Usually Unfollow is outlined
                                : const GradientBtn("Follow"),
                          ),
                        ),
                        const SizedBox(width: 12),
                        GestureDetector(
                          onTap: () {
                            final user = controller.profile.value.data?.user;
                            if (user?.id != null) {
                              final chatController =
                                  Get.isRegistered<ChatController>()
                                  ? Get.find<ChatController>()
                                  : Get.put(ChatController());
                              chatController.startChatWithUser(
                                otherUserId: user!.id!,
                                otherUserName: user.name ?? '',
                                otherUserAvatar: user.profilePhoto ?? '',
                              );
                            } else {
                              Get.snackbar(
                                'Chat unavailable',
                                'Could not open chat for this profile.',
                              );
                            }
                          },
                          child: const OutlinedBtn("Message"),
                        ),
                      ],
                    ),

                    /// COLLAPSIBLE PART
                    AnimatedSize(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      child: controller.isExpanded.value
                          ? Column(
                              children: [
                                const SizedBox(height: 15),

                                /// ✅ STATS FROM API
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Center(
                                            child: Text(
                                              "${controller.profile.value.data?.followingCount ?? 0}",
                                              style: theme.textTheme.bodyMedium
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: Center(
                                            child: Text(
                                              "0", // TODO: Add followers count to API
                                              style: theme.textTheme.bodyMedium
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: Center(
                                            child: Text(
                                              '${stats?.totalPushes ?? 0}',
                                              style: theme.textTheme.bodyMedium
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: Center(
                                            child: Text(
                                              "${stats?.totalWorks ?? 0}",
                                              style: theme.textTheme.bodyMedium
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Center(
                                            child: Text(
                                              "Following",
                                              style: theme.textTheme.bodySmall
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.grey,
                                                  ),
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: Center(
                                            child: Text(
                                              "Followers",
                                              style: theme.textTheme.bodySmall
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.grey,
                                                  ),
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: Center(
                                            child: Text(
                                              "Pushes",
                                              style: theme.textTheme.bodySmall
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.grey,
                                                  ),
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: Center(
                                            child: Text(
                                              "Post",
                                              style: theme.textTheme.bodySmall
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.grey,
                                                  ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 12),

                                /// ✅ BIO
                                if ((user?.bio ?? '').trim().isNotEmpty) ...[
                                  Text(
                                    (user?.bio ?? '').trim().length > 70
                                        ? '${(user?.bio ?? '').trim().substring(0, 70)}...'
                                        : (user?.bio ?? '').trim(),
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey,
                                    ),
                                  ),

                                  const SizedBox(height: 12),
                                ],
                                const SizedBox(height: 10),

                                /// ICON ROW
                                Row(
                                  children: [
                                    Expanded(
                                      child: _buildFilterButton(
                                        icon:
                                            Icons.center_focus_strong_outlined,
                                        // label: 'All Posts',
                                        index: 0,
                                        theme: theme,
                                      ),
                                    ),
                                    Expanded(
                                      child: _buildFilterButton(
                                        icon: Icons.camera_alt_rounded,
                                        // label: 'Images Only',
                                        index: 1,
                                        theme: theme,
                                      ),
                                    ),
                                    Expanded(
                                      child: _buildFilterButton(
                                        icon: Icons.grid_view_rounded,
                                        // label: 'Engagement',
                                        index: 2,
                                        theme: theme,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            )
                          : const SizedBox(),
                    ),

                    // const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Icon(
                        Icons.menu_rounded,
                        color: Colors.grey.shade400,
                        size: 28,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            /// POSTS GRID
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: MasonryGridView.count(
                  padding: const EdgeInsets.all(5),
                  crossAxisCount: 3,
                  itemCount: controller.filteredWorks.length,
                  crossAxisSpacing: 6,
                  mainAxisSpacing: 6,
                  itemBuilder: (context, index) {
                    final post = controller.filteredWorks[index];
                    return GestureDetector(
                      onTap: () {
                        Get.delete<CommentController>();
                        Get.offNamed(
                          AppRoutes.comment,
                          arguments: post.id,
                          preventDuplicates: true,
                        );
                      },
                      child: Container(
                        height: 150,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          color: Colors.grey.shade200,
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child:
                              (post.fileUrl != null && post.fileUrl!.isNotEmpty)
                              ? MediaWidget(
                                  fileUrl: post.fileUrl,
                                  mediaType: post.workType,
                                  thumbnailUrl: post.thumbnail,
                                  showThumbnailOnly: true,
                                  forGrid: true,
                                  compactNetworkCache: true,
                                )
                              : Container(
                                  color: Colors.grey.shade300,
                                  child: const Center(
                                    child: Icon(
                                      Icons.broken_image_outlined,
                                      size: 32,
                                      color: Colors.white70,
                                    ),
                                  ),
                                ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildFilterButton({
    required IconData icon,
    // required String label,
    required int index,
    required ThemeData theme,
  }) {
    final isSelected = controller.selectedMediaTab.value == index;
    return GestureDetector(
      onTap: () => controller.selectMediaTab(index),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isSelected
                  ? theme.colorScheme.primary.withOpacity(0.15)
                  : Colors.transparent,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 24,
              color: isSelected
                  ? theme.colorScheme.primary
                  : theme.iconTheme.color?.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 4),
          // Text(
          //   label,
          //   style: theme.textTheme.labelSmall?.copyWith(
          //     color: isSelected
          //         ? theme.colorScheme.primary
          //         : theme.textTheme.bodySmall?.color,
          //   ),
          // ),
        ],
      ),
    );
  }
}
