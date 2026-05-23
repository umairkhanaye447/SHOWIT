// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'download_controller.dart';
//
// class DownloadView extends GetView<DownloadController> {
//   const DownloadView({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     // Set UI style when screen opens
//     controller.setSystemUIForScreen(context);
//
//     // Reset UI style when leaving
//     return WillPopScope(
//       onWillPop: () async {
//         controller.resetSystemUI();
//         return true;
//       },
//       child: Scaffold(
//         backgroundColor: Theme.of(context).colorScheme.background,
//         body: Column(
//           children: [
//             /// 🔥 TOP GRADIENT HEADER
//             Container(
//               padding: const EdgeInsets.only(
//                   top: 40, left: 20, right: 20, bottom: 25),
//               width: double.infinity,
//               decoration: BoxDecoration(
//                 gradient: LinearGradient(
//                   colors: [
//                     Theme.of(context).colorScheme.primary,
//                     Theme.of(context)
//                         .colorScheme
//                         .primary
//                         .withOpacity(0.7),
//                   ],
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                 ),
//                 borderRadius: const BorderRadius.vertical(
//                   bottom: Radius.circular(30),
//                 ),
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   /// 🔙 Back Arrow
//                   GestureDetector(
//                     onTap: () {
//                       controller.resetSystemUI();
//                       Get.back();
//                     },
//                     child: CircleAvatar(
//                       radius: 15,
//                       backgroundColor: Colors.white,
//                       child: const Icon(
//                         Icons.keyboard_backspace,
//                         size: 20,
//                         color: Colors.red,
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 30),
//                   const Icon(Icons.bookmark,
//                       color: Colors.white, size: 30),
//                   const SizedBox(height: 5),
//                   Text(
//                     "Saved Posts",
//                     style: Theme.of(context)
//                         .textTheme
//                         .titleLarge
//                         ?.copyWith(
//                       color: Colors.white,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                   const SizedBox(height: 5),
//                   Text(
//                     "12 Posts",
//                     style: Theme.of(context)
//                         .textTheme
//                         .bodyMedium
//                         ?.copyWith(color: Colors.white70),
//                   ),
//                 ],
//               ),
//             ),
//
//             const SizedBox(height: 20),
//
//             /// 📦 GRID SECTION
//             Expanded(
//               child: Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 16),
//                 child: GridView.builder(
//                   itemCount: 8,
//                   gridDelegate:
//                   const SliverGridDelegateWithFixedCrossAxisCount(
//                     crossAxisCount: 2,
//                     crossAxisSpacing: 16,
//                     mainAxisSpacing: 16,
//                     childAspectRatio: 0.75,
//                   ),
//                   itemBuilder: (context, index) {
//                     return GestureDetector(
//                       onTap: () {},
//                       child: Container(
//                         decoration: BoxDecoration(
//                           borderRadius: BorderRadius.circular(22),
//                           boxShadow: [
//                             BoxShadow(
//                               color: Theme.of(context)
//                                   .shadowColor
//                                   .withOpacity(0.1),
//                               blurRadius: 15,
//                               offset: const Offset(0, 8),
//                             ),
//                           ],
//                         ),
//                         child: Stack(
//                           children: [
//                             /// IMAGE
//                             ClipRRect(
//                               borderRadius: BorderRadius.circular(22),
//                               child: Image.asset(
//                                 "assets/images/post${(index % 4) + 1}.png",
//                                 fit: BoxFit.cover,
//                                 width: double.infinity,
//                                 height: double.infinity,
//                               ),
//                             ),
//
//                             /// DARK OVERLAY
//                             Container(
//                               decoration: BoxDecoration(
//                                 borderRadius: BorderRadius.circular(22),
//                                 gradient: LinearGradient(
//                                   colors: [
//                                     Colors.transparent,
//                                     Colors.black.withOpacity(0.4),
//                                   ],
//                                   begin: Alignment.topCenter,
//                                   end: Alignment.bottomCenter,
//                                 ),
//                               ),
//                             ),
//
//                             /// BOTTOM INFO
//                             Positioned(
//                               bottom: 10,
//                               left: 12,
//                               right: 12,
//                               child: Row(
//                                 mainAxisAlignment:
//                                 MainAxisAlignment.spaceBetween,
//                                 children: [
//                                   Row(
//                                     children: const [
//                                       Icon(Icons.favorite,
//                                           size: 16, color: Colors.white),
//                                       SizedBox(width: 5),
//                                       Text("2.3k",
//                                           style: TextStyle(
//                                               color: Colors.white)),
//                                     ],
//                                   ),
//                                   const Icon(Icons.bookmark,
//                                       color: Colors.white, size: 18),
//                                 ],
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     );
//                   },
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'download_controller.dart';

class DownloadView extends GetView<DownloadController>  {
  const DownloadView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
// Set UI style when screen opens
    controller.setSystemUIForScreen(context);
    // Mock data for now
    final downloadedFiles = List.generate(8, (index) => index);

    return WillPopScope(
        onWillPop: () async {
        controller.resetSystemUI();
        return true;
      },
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        body: Column(
          children: [
            /// 🔥 TOP GRADIENT HEADER
            Container(
              padding: const EdgeInsets.only(
                  top: 40, left: 20, right: 20, bottom: 25),
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    theme.primaryColor,
                    theme.primaryColor.withOpacity(0.7),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(30),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// 🔙 Back Arrow
                  GestureDetector(
                    onTap: (){
      controller.resetSystemUI();
                       Get.back();
      },
                    child: CircleAvatar(
                      radius: 15,
                      backgroundColor: Colors.white,
                      child: Icon(
                        Icons.keyboard_backspace,
                        size: 20,
                        color: theme.primaryColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),
                  Row(
                    children: [
                      Container(
                       padding: EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.white),
                            //color: Colors.white,

                          borderRadius: BorderRadius.circular(30)
                        ),
                        child: Icon(
                          Icons.download_done,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        "My Downloads",
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    "${downloadedFiles.length} Posts",
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            /// 📦 GRID SECTION
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16).copyWith(bottom: 20),
                child: GridView.builder(
                  itemCount: downloadedFiles.length,
                  padding: EdgeInsets.only(top: 10,bottom: 20),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.75,
                  ),
                  itemBuilder: (context, index) {
                    // Alternate between images and videos for demo
                    final isVideo = index % 3 == 0;

                    return GestureDetector(
                      onTap: () {
                        // Placeholder for fullscreen viewer
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.2),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Stack(
                          children: [
                            /// IMAGE / VIDEO THUMB
                            ClipRRect(
                              borderRadius: BorderRadius.circular(22),
                              child: isVideo
                                  ? Container(
                                decoration: BoxDecoration(
                                  color: Colors.grey[800], // darker grey for video
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.grey[700]!,
                                      Colors.grey[850]!,
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                ),
                                child: const Center(
                                  child: Icon(
                                    Icons.play_circle_fill,
                                    size: 50,
                                    color: Colors.white70,
                                  ),
                                ),
                              )
                                  : Image.asset(
                                "assets/images/post${(index % 4) + 1}.png",
                                fit: BoxFit.cover,
                                width: double.infinity,
                                height: double.infinity,
                              ),
                            ),


                            /// DARK GRADIENT OVERLAY
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(22),
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.transparent,
                                    Colors.black.withOpacity(0.4),
                                  ],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ),
                              ),
                            ),

                            /// BOTTOM INFO
                            Positioned(
                              bottom: 10,
                              left: 12,
                              right: 12,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: const [
                                      Icon(Icons.favorite,
                                          size: 16, color: Colors.white),
                                      SizedBox(width: 5),
                                      Text(
                                        "2.3k",
                                        style: TextStyle(color: Colors.white),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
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
