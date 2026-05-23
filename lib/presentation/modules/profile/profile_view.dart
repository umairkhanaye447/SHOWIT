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
              height: controller.isExpanded.value ? 460 : 330,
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
                      children: [
                        Container(
                          height: 100,
                          width: 140,
                          margin: const EdgeInsets.only(left: 30),
                        ),

                        /// ✅ PROFILE IMAGE (same URL rules as feed avatars)
                        Padding(
                          padding: const EdgeInsets.only(left: 30),
                          child: NetworkUserAvatar(
                            imageUrl: user?.profilePhoto,
                            displayName: user?.name,
                            radius: 55,
                            useLargeCache: true,
                          ),
                        ),

                        Positioned(
                          right: 0,
                          bottom: 45,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: const Color(0xff30D7EB),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.circle,
                                  size: 8,
                                  color: theme.colorScheme.primary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  "Offline",
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.primary,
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
                        const GradientBtn("Follow"),
                        const SizedBox(width: 12),
                        GestureDetector(
                          onTap: () {
                            final user = controller.profile.value.data?.user;
                            if (user?.id != null) {
                              final chatController = Get.isRegistered<ChatController>()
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

                                /// ✅ STATS FROM API (counts + dividers top-aligned; labels row below)
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IntrinsicHeight(
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          Expanded(
                                            child: Center(
                                              child: Text(
                                                "${stats?.totalLikes ?? 0}",
                                                style: theme
                                                    .textTheme
                                                    .bodyMedium
                                                    ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                              ),
                                            ),
                                          ),
                                          VerticalDivider(
                                            width: 1,
                                            thickness: 1,
                                            indent: 0,
                                            endIndent: 0,
                                            color: theme.colorScheme.onSurface
                                                .withOpacity(0.28),
                                          ),
                                          Expanded(
                                            child: Center(
                                              child: Text(
                                                "${stats?.totalComments ?? 0}",
                                                style: theme
                                                    .textTheme
                                                    .bodyMedium
                                                    ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                              ),
                                            ),
                                          ),
                                          VerticalDivider(
                                            width: 1,
                                            thickness: 1,
                                            indent: 0,
                                            endIndent: 0,
                                            color: theme.colorScheme.onSurface
                                                .withOpacity(0.28),
                                          ),
                                          Expanded(
                                            child: Center(
                                              child: Text(
                                                '${stats?.totalPushes ?? 0} / ${stats?.totalLikes ?? 0}',
                                                style: theme
                                                    .textTheme
                                                    .bodyMedium
                                                    ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                              ),
                                            ),
                                          ),
                                          VerticalDivider(
                                            width: 1,
                                            thickness: 1,
                                            indent: 0,
                                            endIndent: 0,
                                            color: theme.colorScheme.onSurface
                                                .withOpacity(0.28),
                                          ),
                                          Expanded(
                                            child: Center(
                                              child: Text(
                                                "${stats?.totalWorks ?? 0}",
                                                style: theme
                                                    .textTheme
                                                    .bodyMedium
                                                    ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Center(
                                            child: Text(
                                              "Likes",
                                              style: theme.textTheme.bodySmall
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.grey,
                                                  ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 1),
                                        Expanded(
                                          child: Center(
                                            child: Text(
                                              "Comments",
                                              style: theme.textTheme.bodySmall
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.grey,
                                                  ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 1),
                                        Expanded(
                                          child: Center(
                                            child: Text(
                                              "Pushes / Likes",
                                              style: theme.textTheme.bodySmall
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.grey,
                                                  ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 1),
                                        Expanded(
                                          child: Center(
                                            child: Text(
                                              "Works",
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

                                /// ICON ROW (unchanged)
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceAround,
                                  children: [
                                    _buildFilterButton(
                                      icon: Icons.grid_view,
                                      label: 'All Posts',
                                      index: 0,
                                      theme: theme,
                                    ),
                                    _buildFilterButton(
                                      icon: Icons.image_outlined,
                                      label: 'Images Only',
                                      index: 1,
                                      theme: theme,
                                    ),
                                    _buildFilterButton(
                                      icon: Icons.trending_up,
                                      label: 'Engagement',
                                      index: 2,
                                      theme: theme,
                                    ),
                                  ],
                                ),
                              ],
                            )
                          : const SizedBox(),
                    ),

                    const SizedBox(height: 10),

                    GestureDetector(
                      onTap: controller.toggleExpand,
                      child: const Icon(Icons.menu, color: Colors.grey),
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
    required String label,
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
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: isSelected
                  ? theme.colorScheme.primary
                  : theme.textTheme.bodySmall?.color,
            ),
          ),
        ],
      ),
    );
  }
}
