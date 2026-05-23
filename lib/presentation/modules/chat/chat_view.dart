// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'chat_controller.dart';
//
// class ChatView extends GetView<ChatController> {
//   const ChatView({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       body: SafeArea(
//         child: Column(
//           children: [
//
//             /// 🔝 HEADER
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   const Text(
//                     "Messages",
//                     style: TextStyle(
//                         fontSize: 22, fontWeight: FontWeight.bold),
//                   ),
//                 ],
//               ),
//             ),
//
//             /// 🔍 SEARCH
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 16),
//               child: TextField(
//                 onChanged: (v) => controller.search.value = v,
//                 decoration: InputDecoration(
//                   hintText: "Search",
//                   prefixIcon: const Icon(Icons.search),
//                   filled: true,
//                   fillColor: Colors.grey.shade100,
//                   contentPadding:
//                   const EdgeInsets.symmetric(vertical: 0),
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(14),
//                     borderSide: BorderSide.none,
//                   ),
//                 ),
//               ),
//             ),
//
//             const SizedBox(height: 16),
//
//             /// 🟢 ACTIVE USERS
//             SizedBox(
//               height: 95,
//               child: Obx(() => ListView.builder(
//                 scrollDirection: Axis.horizontal,
//                 padding:
//                 const EdgeInsets.symmetric(horizontal: 16),
//                 itemCount: controller.users.length,
//                 itemBuilder: (_, index) {
//                   final user = controller.users[index];
//
//                   return Padding(
//                     padding: const EdgeInsets.only(right: 14),
//                     child: Column(
//                       children: [
//                         Stack(
//                           children: [
//                             Container(
//                               padding: const EdgeInsets.all(2),
//                               decoration: BoxDecoration(
//                                 shape: BoxShape.circle,
//                                 border: user.isSeen
//                                     ? null
//                                     : Border.all(
//                                     width: 2,
//                                     color: Colors.black),
//                               ),
//                               child: CircleAvatar(
//                                 radius: 28,
//                                 backgroundImage:
//                                 NetworkImage(user.imageUrl),
//                               ),
//                             ),
//                             if (user.isOnline)
//                               Positioned(
//                                 bottom: 2,
//                                 right: 2,
//                                 child: Container(
//                                   height: 12,
//                                   width: 12,
//                                   decoration: BoxDecoration(
//                                     color: Colors.green,
//                                     shape: BoxShape.circle,
//                                     border: Border.all(
//                                         color: Colors.white,
//                                         width: 2),
//                                   ),
//                                 ),
//                               ),
//                           ],
//                         ),
//                         const SizedBox(height: 6),
//                         Text(
//                           user.name.split(" ").first,
//                           style:
//                           const TextStyle(fontSize: 12),
//                         )
//                       ],
//                     ),
//                   );
//                 },
//               )),
//             ),
//
//             const SizedBox(height: 10),
//
//             /// 💬 MESSAGE REQUESTS
//             Padding(
//               padding:
//               const EdgeInsets.symmetric(horizontal: 16),
//               child: Row(
//                 mainAxisAlignment:
//                 MainAxisAlignment.spaceBetween,
//                 children: const [
//                   Text(
//                     "Message Requests",
//                     style: TextStyle(
//                         fontWeight: FontWeight.w600),
//                   ),
//                   Text(
//                     "3",
//                     style: TextStyle(
//                         color: Colors.blue,
//                         fontWeight: FontWeight.w600),
//                   )
//                 ],
//               ),
//             ),
//
//             const SizedBox(height: 10),
//
//             /// 💬 CHAT LIST
//             Expanded(
//               child: Obx(() => ListView.separated(
//                 padding: const EdgeInsets.symmetric(
//                     horizontal: 8),
//                 itemCount: controller.filtered.length,
//                 separatorBuilder: (_, __) =>
//                     Divider(color: Colors.grey.shade200),
//                 itemBuilder: (_, index) {
//                   final user =
//                   controller.filtered[index];
//
//                   return ListTile(
//                     contentPadding:
//                     const EdgeInsets.symmetric(
//                         horizontal: 8),
//                     leading: Stack(
//                       children: [
//                         CircleAvatar(
//                           radius: 28,
//                           backgroundImage:
//                           NetworkImage(user.imageUrl),
//                         ),
//                         if (user.isOnline)
//                           Positioned(
//                             bottom: 0,
//                             right: 0,
//                             child: Container(
//                               height: 12,
//                               width: 12,
//                               decoration: BoxDecoration(
//                                 color: Colors.green,
//                                 shape: BoxShape.circle,
//                                 border: Border.all(
//                                     color: Colors.white,
//                                     width: 2),
//                               ),
//                             ),
//                           )
//                       ],
//                     ),
//                     title: Text(
//                       user.name,
//                       style: TextStyle(
//                         fontWeight: user.unread > 0
//                             ? FontWeight.bold
//                             : FontWeight.w500,
//                       ),
//                     ),
//                     subtitle: Text(
//                       user.message,
//                       maxLines: 1,
//                       overflow:
//                       TextOverflow.ellipsis,
//                       style: TextStyle(
//                         fontWeight: user.unread > 0
//                             ? FontWeight.w500
//                             : FontWeight.normal,
//                         color: user.unread > 0
//                             ? Colors.black
//                             : Colors.grey,
//                       ),
//                     ),
//                     trailing: Column(
//                       mainAxisAlignment:
//                       MainAxisAlignment.center,
//                       children: [
//                         Text(
//                           user.time,
//                           style: const TextStyle(
//                               fontSize: 12,
//                               color: Colors.grey),
//                         ),
//                         const SizedBox(height: 6),
//                         if (user.unread > 0)
//                           Container(
//                             padding:
//                             const EdgeInsets.all(6),
//                             decoration:
//                             const BoxDecoration(
//                               shape: BoxShape.circle,
//                               gradient: LinearGradient(
//                                 colors: [
//                                   Colors.purple,
//                                   Colors.blue
//                                 ],
//                               ),
//                             ),
//                             child: Text(
//                               user.unread.toString(),
//                               style:
//                               const TextStyle(
//                                 color: Colors.white,
//                                 fontSize: 11,
//                               ),
//                             ),
//                           )
//                       ],
//                     ),
//                   );
//                 },
//               )),
//             )
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showit/core/widgets/app_image.dart';
import 'chat_controller.dart';

class ChatView extends GetView<ChatController> {
  const ChatView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            /// 🔝 HEADER
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Messages", style: theme.textTheme.headlineLarge),
                ],
              ),
            ),

            /// 🔍 SEARCH
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 1,
                    spreadRadius: 1,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              margin: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                onChanged: (v) => controller.search.value = v,
                decoration: InputDecoration(
                  hintText: "Search",
                  hintStyle: theme.textTheme.bodyMedium,
                  prefixIcon: Icon(
                    Icons.search,
                    color: theme.textTheme.bodyMedium?.color,
                  ),
                  //filled: true,
                  //fillColor: theme.colorScheme.surface,
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                ),
                style: theme.textTheme.bodyMedium,
              ),
            ),

            const SizedBox(height: 16),

            /// 🟢 ACTIVE USERS
            SizedBox(
              height: 95,
              child: Obx(
                () => ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: controller.users.length,
                  itemBuilder: (_, index) {
                    final user = controller.users[index];

                    return Padding(
                      padding: const EdgeInsets.only(right: 14),
                      child: Column(
                        children: [
                          Stack(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: user.isSeen
                                      ? null
                                      : Border.all(
                                          width: 2,
                                          color: theme.colorScheme.primary,
                                        ),
                                ),
                                child: CircleAvatar(
                                  radius: 28,
                                  backgroundImage:
                                      AppImage.safeNetworkProviderOrAsset(
                                        user.imageUrl,
                                      ),
                                ),
                              ),
                              if (user.isOnline)
                                Positioned(
                                  bottom: 2,
                                  right: 2,
                                  child: Container(
                                    height: 12,
                                    width: 12,
                                    decoration: BoxDecoration(
                                      color: Colors.green,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: theme.scaffoldBackgroundColor,
                                        width: 2,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            user.name.split(" ").first,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),

            const SizedBox(height: 10),

            /// 💬 MESSAGE REQUESTS
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Message Requests",
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  // Text(
                  //   "3",
                  //   style: theme.textTheme.bodyMedium?.copyWith(
                  //     fontWeight: FontWeight.w600,
                  //     color: theme.colorScheme.primary,
                  //   ),
                  // ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            /// 💬 CHAT LIST
            Expanded(
              child: Obx(
                () => ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  itemCount: controller.filtered.length,
                  separatorBuilder: (_, __) =>
                      Divider(color: theme.dividerColor),
                  itemBuilder: (_, index) {
                    final chat = controller.filtered[index];

                    return ListTile(
                      onTap: () => controller.openChat(chat),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                      leading: Stack(
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundImage:
                                AppImage.safeNetworkProviderOrAsset(
                                  chat.otherUserAvatar,
                                ),
                          ),
                          if (chat.isOnline)
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                height: 12,
                                width: 12,
                                decoration: BoxDecoration(
                                  color: Colors.green,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: theme.scaffoldBackgroundColor,
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      title: Text(
                        chat.otherUserName,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: chat.unread > 0
                              ? FontWeight.bold
                              : FontWeight.w500,
                        ),
                      ),
                      subtitle: Text(
                        chat.lastMessage,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: chat.unread > 0
                              ? FontWeight.w500
                              : FontWeight.normal,
                          color: chat.unread > 0
                              ? theme.textTheme.bodyLarge?.color
                              : theme.textTheme.bodySmall?.color,
                        ),
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(chat.time, style: theme.textTheme.bodySmall),
                          const SizedBox(height: 6),
                          if (chat.unread > 0)
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const LinearGradient(
                                  colors: [Colors.purple, Colors.blue],
                                ),
                              ),
                              child: Text(
                                chat.unread.toString(),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: Colors.white,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
