// import 'package:flutter/material.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:get/get.dart';
// import 'comment_controller.dart';
// import 'package:showit/core/widgets/app_image.dart';
// import 'package:showit/core/widgets/circle_back_arrow.dart';
//
// class CommentView extends GetView<CommentController> {
//   CommentView({super.key});
//   final TextEditingController _controller = TextEditingController();
//
//   void sendComment() {
//     if (_controller.text.trim().isEmpty) return;
//     print("Comment: ${_controller.text}");
//     _controller.clear();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//
//     return Scaffold(
//       backgroundColor: theme.colorScheme.background,
//       body: SafeArea(
//         child: Padding(
//           padding: const EdgeInsets.all(12.0).copyWith(top: 0),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               CircleBackArrow(
//                 icon: Icons.keyboard_backspace,
//                 color: theme.colorScheme.primary,
//                 callback: Get.back,
//               ),
//
//               const SizedBox(height: 10),
//
//               Center(
//                 child: Text(
//                   "Lil Kribilar",
//                   style: theme.textTheme.titleLarge,
//                 ),
//               ),
//
//               const SizedBox(height: 10),
//
//               Container(
//                 height: MediaQuery.of(context).size.height * .25,
//                 width: double.infinity,
//                 decoration: BoxDecoration(
//                   image: DecorationImage(
//                     image: AppImage.provider("assets/images/post3.png"),
//                     fit: BoxFit.cover,
//                   ),
//                   borderRadius: BorderRadius.circular(12),
//                   boxShadow: [
//                     BoxShadow(
//                       color: theme.shadowColor.withOpacity(0.1),
//                       spreadRadius: 0,
//                       blurRadius: 16,
//                       offset: const Offset(4, 10),
//                     ),
//                   ],
//                 ),
//               ),
//
//               const SizedBox(height: 20),
//
//               /// LIKE / SHARE / DOWNLOAD ROW
//               Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 20.0),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Row(
//                       children: [
//                         Icon(Icons.favorite,
//                             color: theme.colorScheme.primary, size: 25),
//                         const SizedBox(width: 20),
//                         SvgPicture.asset(
//                           "assets/images/share.svg",
//                           width: 20,
//                           height: 20,
//                           color: theme.iconTheme.color,
//                         ),
//                       ],
//                     ),
//                     CircleAvatar(
//                       radius: 12,
//                       child: Icon(Icons.file_download_outlined,
//                           size: 15, color: theme.iconTheme.color),
//                     ),
//                   ],
//                 ),
//               ),
//
//               const SizedBox(height: 10),
//
//               /// POST DESCRIPTION
//               Center(
//                 child: SizedBox(
//                   width: MediaQuery.of(context).size.width * .8,
//                   child: Text(
//                     "Drake New album is out now. Download now and don't forget to rate the album.",
//                     style: theme.textTheme.bodySmall,
//                     textAlign: TextAlign.start,
//                   ),
//                 ),
//               ),
//
//               const SizedBox(height: 10),
//
//               /// COMMENTS HEADER
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Text(
//                     "Comments ",
//                     style: theme.textTheme.bodySmall
//                         ?.copyWith(color: theme.colorScheme.primary),
//                   ),
//                   Text(
//                     "(3.5k)",
//                     style: theme.textTheme.bodySmall,
//                   ),
//                 ],
//               ),
//
//               const SizedBox(height: 10),
//
//               /// COMMENT LIST
//               Expanded(
//                 child: ListView.builder(
//                   itemCount: 5,
//                   itemBuilder: (context, index) {
//                     return Padding(
//                       padding: const EdgeInsets.only(bottom: 15.0),
//                       child: Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Expanded(
//                             child: Row(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 CircleAvatar(
//                                   radius: 20,
//                                   backgroundImage:
//                                   AppImage.provider("assets/images/profile.png"),
//                                 ),
//                                 const SizedBox(width: 10),
//                                 Expanded(
//                                   child: Column(
//                                     crossAxisAlignment: CrossAxisAlignment.start,
//                                     children: [
//                                       Text(
//                                         "Raza Khan",
//                                         style: theme.textTheme.bodySmall
//                                             ?.copyWith(color: theme.colorScheme.primary),
//                                       ),
//                                       Text(
//                                         "Awesome songs. Really loved it!",
//                                         style: theme.textTheme.bodyMedium,
//                                       ),
//                                       GestureDetector(
//                                         onTap: () {
//                                           controller.toggleMethod(index);
//                                         },
//                                         child: Container(
//                                           padding: const EdgeInsets.all(5),
//                                           decoration: BoxDecoration(
//                                             borderRadius: BorderRadius.circular(12),
//                                             color: theme.colorScheme.surface,
//                                             boxShadow: [
//                                               BoxShadow(
//                                                 color: theme.shadowColor.withOpacity(0.1),
//                                                 blurRadius: 2,
//                                                 offset: const Offset(0, 1),
//                                               )
//                                             ],
//                                           ),
//                                           child: Obx(() => Text(
//                                             controller.replyToggles[index].value
//                                                 ? "hide replies"
//                                                 : "view replies",
//                                             style: theme.textTheme.bodySmall,
//                                           )),
//                                         ),
//                                       ),
//
//                                       /// REPLIES
//                                       Obx(
//                                             () => controller.replyToggles[index].value
//                                             ? ListView.builder(
//                                           itemCount: 1,
//                                           shrinkWrap: true,
//                                           physics: const NeverScrollableScrollPhysics(),
//                                           itemBuilder: (context, replyIndex) {
//                                             return Padding(
//                                               padding: const EdgeInsets.only(left: 8.0),
//                                               child: Text(
//                                                 "That's great",
//                                                 style: theme.textTheme.bodyMedium,
//                                               ),
//                                             );
//                                           },
//                                         )
//                                             : const SizedBox(),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//
//                           /// RIGHT SIDE LIKE & COMMENT ICONS
//                           Row(
//                             children: [
//                               Text(
//                                 "10",
//                                 style: theme.textTheme.bodySmall
//                                     ?.copyWith(color: theme.colorScheme.primary),
//                               ),
//                               const SizedBox(width: 5),
//                               Icon(Icons.favorite, color: Colors.grey, size: 20),
//                               const SizedBox(width: 5),
//                               SvgPicture.asset(
//                                 "assets/images/Comment.svg",
//                                 height: 15,
//                                 width: 15,
//                                 color: theme.iconTheme.color,
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                     );
//                   },
//                 ),
//               ),
//
//               /// COMMENT INPUT FIELD
//               Container(
//                 margin: const EdgeInsets.all(12),
//                 padding: const EdgeInsets.symmetric(horizontal: 10),
//                 decoration: BoxDecoration(
//                   color: theme.colorScheme.surface,
//                   borderRadius: BorderRadius.circular(30),
//                   boxShadow: [
//                     BoxShadow(
//                       color: theme.shadowColor.withOpacity(0.1),
//                       offset: const Offset(0, 1),
//                       blurRadius: 1,
//                     )
//                   ],
//                 ),
//                 child: Row(
//                   children: [
//                     Expanded(
//                       child: TextField(
//                         controller: _controller,
//                         maxLines: null,
//
//                         style: theme.textTheme.bodyMedium,
//                         decoration: InputDecoration(
//                           hintText: "Write a comment...",
//
//                           hintStyle: theme.textTheme.bodySmall
//                               ?.copyWith(color: theme.textTheme.bodySmall?.color?.withOpacity(0.5)),
//                           border: OutlineInputBorder(
//                             borderRadius: BorderRadius.circular(30), // <-- Here’s the radius
//                             borderSide: BorderSide.none, // no visible border
//                           ),
//
//                         ),
//                       ),
//                     ),
//
//                     /// Emoji
//                     GestureDetector(
//                       onTap: () {},
//                       child: Icon(
//                         Icons.emoji_emotions_outlined,
//                         color: theme.iconTheme.color?.withOpacity(0.5),
//                       ),
//                     ),
//                     const SizedBox(width: 10),
//
//                     /// Send
//                     GestureDetector(
//                       onTap: sendComment,
//                       child: Icon(
//                         Icons.send_rounded,
//                         color: theme.colorScheme.primary,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:showit/core/widgets/network_user_avatar.dart';
import 'package:showit/presentation/modules/comment/widgets/comment_shimmer.dart';
import '../home/widget/media_widget.dart';
import 'comment_controller.dart';
import 'package:showit/core/widgets/circle_back_arrow.dart';

class CommentView extends GetView<CommentController> {
  CommentView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: theme.colorScheme.background,

      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const CommentShimmer();
          }

          final work = controller.work.value;
          final err = controller.loadError.value;

          if (work == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      err ?? 'No post to show.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge,
                    ),
                    if (err != null && controller.postId > 0) ...[
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: () =>
                            controller.fetchPostDetail(showLoader: true),
                        child: const Text('Retry'),
                      ),
                    ],
                  ],
                ),
              ),
            );
          }

          return Column(
            children: [
              /// 🔝 CONTENT
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(12).copyWith(top: 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleBackArrow(
                        icon: Icons.keyboard_backspace,
                        color: theme.colorScheme.primary,
                        callback: Get.back,
                      ),

                      const SizedBox(height: 10),

                      /// ✅ POST HEADER (FEED STYLE)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,

                            children: [
                              Container(
                                // margin: const EdgeInsets.symmetric(horizontal: 6),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),

                                child: Row(
                                  children: [
                                    /// AVATAR
                                    NetworkUserAvatar(
                                      imageUrl: work.user?.profilePhoto,
                                      displayName: work.user?.name,
                                      radius: 20,
                                      onTap: () =>
                                          controller.openProfile(work.user?.id),
                                    ),

                                    const SizedBox(width: 10),

                                    /// USER INFO
                                    Expanded(
                                      child: GestureDetector(
                                        onTap: () => controller.openProfile(
                                          work.user?.id,
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Text(
                                                  work.user?.name ?? "",
                                                  style: theme
                                                      .textTheme
                                                      .titleMedium,
                                                ),
                                                const SizedBox(width: 4),
                                                const Icon(
                                                  Icons.star,
                                                  color: Colors.orange,
                                                  size: 15,
                                                ),
                                              ],
                                            ),

                                            Text(
                                              work.title ?? "",
                                              style: theme.textTheme.bodySmall,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),

                                    /// MENU BUTTON (same as feed)
                                    PopupMenuButton(
                                      icon: const Icon(Icons.more_vert),
                                      itemBuilder: (context) => const [
                                        PopupMenuItem(
                                          value: 'download',
                                          child: Text("Download"),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 10),

                              /// IMAGE SAFE
                              Obx(
                                () => MediaWidget(
                                  fileUrl: work.fileUrl,
                                  mediaType: work.mediaType,
                                  playbackEnabled:
                                      controller.isMediaPlaybackEnabled.value,
                                  useVideoContainFit: true,
                                  useNaturalVideoHeight: true,
                                  useNaturalImageHeight: true,
                                  fixedMediaHeight: 360,
                                ),
                              ),

                              const SizedBox(height: 20),
                              Obx(
                                () => Padding(
                                  padding: const EdgeInsets.only(left: 8.0),
                                  child: GestureDetector(
                                    onTap: controller.toggleLike,
                                    child: Row(
                                      children: [
                                        Icon(
                                          controller.isLiked.value
                                              ? Icons.favorite
                                              : Icons.favorite_border,
                                          color: controller.isLiked.value
                                              ? Colors.red
                                              : Colors.grey,
                                          size: 25,
                                        ),

                                        const SizedBox(width: 5),

                                        Text("${controller.likesCount.value}"),
                                        const SizedBox(width: 14),

                                        GestureDetector(
                                          onTap: () {
                                            final postWebUrl =
                                                "https://www.cmionline.net/works/${work.id}";
                                            Share.share(
                                              "Take a look at this amazing post here! 👇\n$postWebUrl",
                                            );
                                          },
                                          child: SvgPicture.asset(
                                            "assets/images/share.svg",
                                            width: 20,
                                            height: 20,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 10),

                              Padding(
                                padding: const EdgeInsets.only(left: 8.0),
                                child: SizedBox(
                                  width: MediaQuery.of(context).size.width * .8,
                                  child: Text(
                                    work.description ?? "",
                                    textAlign: TextAlign.start,
                                    style: theme.textTheme.bodySmall!.copyWith(
                                      color: const Color(0xff707070),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      /// COMMENTS TITLE
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Comments ",
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          Text(
                            "(${work.commentsCount ?? 0})",
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      /// COMMENTS LIST
                      ListView.builder(
                        itemCount: work.comments?.length ?? 0,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemBuilder: (context, index) {
                          final comment = work.comments![index];

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 15.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                /// AVATAR SAFE
                                NetworkUserAvatar(
                                  imageUrl: comment.user?.profilePhoto,
                                  displayName: comment.user?.name,
                                  radius: 20,
                                  onTap: () =>
                                      controller.openProfile(comment.user?.id),
                                ),

                                const SizedBox(width: 10),

                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      GestureDetector(
                                        onTap: () => controller.openProfile(
                                          comment.user?.id,
                                        ),
                                        child: Text(
                                          comment.user?.name ?? "",
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                                color:
                                                    theme.colorScheme.primary,
                                              ),
                                        ),
                                      ),

                                      Text(
                                        comment.comment ?? "",
                                        style: theme.textTheme.bodyMedium,
                                      ),

                                      const SizedBox(height: 5),

                                      // /// VIEW / HIDE REPLIES
                                      // if (hasToggle)
                                      //   Obx(() => GestureDetector(
                                      //     onTap: () =>
                                      //         controller.toggleReplies(index),
                                      //     child: Text(
                                      //       controller.replyToggles[index].value
                                      //           ? "hide replies"
                                      //           : "view replies",
                                      //     ),
                                      //   )),
                                      //
                                      // /// REPLIES LIST
                                      // if (hasToggle)
                                      //   Obx(() => controller
                                      //       .replyToggles[index].value
                                      //       ? ListView.builder(
                                      //     shrinkWrap: true,
                                      //     physics:
                                      //     const NeverScrollableScrollPhysics(),
                                      //     itemCount:
                                      //     comment.replies?.length ?? 0,
                                      //     itemBuilder: (context, i) {
                                      //
                                      //       final reply =
                                      //       comment.replies![i];
                                      //
                                      //       return Padding(
                                      //         padding:
                                      //         const EdgeInsets.only(left: 10),
                                      //         child: Text(
                                      //           "${reply.user?.name}: ${reply.comment}",
                                      //         ),
                                      //       );
                                      //     },
                                      //   )
                                      //       : const SizedBox(),
                                      //   ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),

              /// 🔻 INPUT BAR
              Container(
                margin: const EdgeInsets.all(12),
                padding: EdgeInsets.only(
                  left: 12,
                  right: 12,
                  bottom: 8,
                  // bottom: MediaQuery.of(context).viewInsets.bottom + 8,
                  top: 8,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: theme.shadowColor.withOpacity(0.1),
                      offset: const Offset(0, 1),
                      blurRadius: 1,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    /// COMMENT INPUT
                    Expanded(
                      child: TextField(
                        controller: controller.commentController,
                        maxLines: null,
                        maxLength: 200,
                        style: theme.textTheme.bodyMedium,
                        decoration: InputDecoration(
                          hintText: "Write a comment...",
                          hintStyle: theme.textTheme.bodySmall?.copyWith(
                            color: theme.textTheme.bodySmall?.color
                                ?.withOpacity(0.5),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 10),

                    /// EMOJI BUTTON
                    GestureDetector(
                      onTap: () {
                        // You can later add emoji picker here if needed
                      },
                      child: Icon(
                        Icons.emoji_emotions_outlined,
                        color: theme.iconTheme.color?.withOpacity(0.5),
                      ),
                    ),

                    const SizedBox(width: 10),

                    /// SEND BUTTON WITH LOADER
                    Obx(
                      () => GestureDetector(
                        onTap: controller.isPostingComment.value
                            ? null
                            : controller.sendComment,
                        child: controller.isPostingComment.value
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Icon(
                                Icons.send_rounded,
                                color: theme.colorScheme.primary,
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
