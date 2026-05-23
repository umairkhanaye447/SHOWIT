//
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:showit/core/constants/app_colors.dart';
//
// import '../../routes/app_routes.dart';
//
// class ChooseInterestView extends StatefulWidget {
//   const ChooseInterestView({super.key});
//
//   @override
//   State<ChooseInterestView> createState() => _ChooseInterestViewState();
// }
//
// class _ChooseInterestViewState extends State<ChooseInterestView> {
//
//   List<String> interests = [
//     "Entertainment",
//     "Sports",
//     "Movies",
//     "Gaming",
//     "Technology",
//     "Photography",
//     "Spirituality",
//     "Health & Fitness",
//     "Science & Innovation",
//     "Art & Design",
//     "Education",
//     "Travel & Tourism",
//   ];
//
//   List<String> selected = [];
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Stack(
//         children: [
//
//           /// Background Image
//           SizedBox.expand(
//             child: Image.asset(
//               "assets/images/guitar.jpeg",
//               fit: BoxFit.cover,
//             ),
//           ),
//
//           /// Dark overlay
//           Container(
//             color: Colors.blue.withOpacity(0.4),
//           ),
//
//           SafeArea(
//             child: Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 20),
//               child: Column(
//                 children: [
//
//                   const SizedBox(height: 10),
//
//                   /// Back Button
//                   Align(
//                     alignment: Alignment.centerLeft,
//                     child: CircleAvatar(
//                       backgroundColor: Colors.white,
//                       radius: 20,
//                       child: IconButton(
//                         icon: const Icon(Icons.keyboard_backspace,
//                             color: Colors.red, size: 18),
//                         onPressed: () {
//                           Navigator.pop(context);
//                         },
//                       ),
//                     ),
//                   ),
//
//                   const SizedBox(height: 20),
//
//                   /// Title
//                   const Text(
//                     "Choose interest",
//                     style: TextStyle(
//                       color: Colors.white,
//                       fontSize: 24,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//
//                   const SizedBox(height: 6),
//
//                   const Text(
//                     "select at least 4 interest\n to proceed",
//                     textAlign: TextAlign.center,
//                     style: TextStyle(
//                       color: Colors.white70,
//                       fontSize: 14,
//                     ),
//                   ),
//
//                   const SizedBox(height: 30),
//
//                   /// Interest Grid
//                   Expanded(
//                     child: GridView.builder(
//                       itemCount: interests.length,
//                       gridDelegate:
//                       const SliverGridDelegateWithFixedCrossAxisCount(
//                         crossAxisCount: 2,
//                         mainAxisSpacing: 15,
//                         crossAxisSpacing: 15,
//                         childAspectRatio: 3,
//                       ),
//                       itemBuilder: (context, index) {
//
//                         bool isSelected =
//                         selected.contains(interests[index]);
//
//                         return GestureDetector(
//                           onTap: () {
//                             setState(() {
//                               if (isSelected) {
//                                 selected.remove(interests[index]);
//                               } else {
//                                 selected.add(interests[index]);
//                               }
//                             });
//                           },
//                           child: Container(
//                             alignment: Alignment.center,
//                             decoration: BoxDecoration(
//                               color: isSelected
//                                   ? AppColors.primary
//                                   : Colors.white,
//                               borderRadius: BorderRadius.circular(15),
//                               boxShadow: [
//                                 BoxShadow(
//                                   color: Colors.black.withOpacity(0.2),
//                                   blurRadius: 6,
//                                   offset: const Offset(0, 3),
//                                 )
//                               ],
//                             ),
//                             child: Text(
//                               interests[index],
//                               textAlign: TextAlign.center,
//                               style: TextStyle(
//                                 color: isSelected
//                                     ? Colors.white
//                                     : Colors.black87,
//                                 fontWeight: FontWeight.w600,
//                               ),
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//                   ),
//
//                   /// Next Button
//                   Container(
//                     margin: const EdgeInsets.only(bottom: 30),
//                     width: double.infinity,
//                     height: 55,
//                     child: ElevatedButton(
//                       style: ElevatedButton.styleFrom(
//                         padding: EdgeInsets.zero,
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(30),
//                         ),
//                       ),
//                       onPressed: () {
//                         Get.offAllNamed(AppRoutes.main);
//
//                       },
//                       child: Ink(
//                         decoration: BoxDecoration(
//                           gradient: const LinearGradient(
//                             colors: [
//                               Color(0xffFF2E93),
//                               Color(0xffFF6EC7),
//                             ],
//                           ),
//                           borderRadius: BorderRadius.circular(30),
//                         ),
//                         child: const Center(
//                           child: Text(
//                             "Next",
//                             style: TextStyle(
//                                 fontSize: 18,
//                                 color: Colors.white,
//                                 fontWeight: FontWeight.bold),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showit/core/constants/app_colors.dart';
import 'choose_interest_controller.dart';

class ChooseInterestView extends GetView<ChooseInterestController> {
  const ChooseInterestView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [

          /// Background
          SizedBox.expand(
            child: Image.asset(
              "assets/images/guitar.jpeg",
              fit: BoxFit.cover,
            ),
          ),

          /// Overlay
          Container(
            color: Colors.blue.withOpacity(0.4),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [

                  const SizedBox(height: 10),

                  /// Back Button
                  Align(
                    alignment: Alignment.centerLeft,
                    child: CircleAvatar(
                      backgroundColor: Colors.white,
                      radius: 20,
                      child: IconButton(
                        icon: const Icon(
                          Icons.keyboard_backspace,
                          color: Colors.red,
                          size: 18,
                        ),
                        onPressed: Get.back,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    "Choose interest",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 6),

                  const Text(
                    "Select at least one interest to proceed",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 30),

                  /// Interests Grid (FIXED)
                  Expanded(
                    child:
                       GridView.builder(
                        itemCount: controller.interests.length,
                        gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 15,
                          crossAxisSpacing: 15,
                          childAspectRatio: 3,
                        ),
                        itemBuilder: (context, index) {
                          final interest = controller.interests[index];

                          // final isSelected =
                          // controller.selected.contains(interest);

                          return Obx((){
                            return  GestureDetector(
                              onTap: () => controller.toggleInterest(interest),
                              child: Container(
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: controller.selected.contains(interest)
                                      ? AppColors.primary
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(15),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.2),
                                      blurRadius: 6,
                                      offset: const Offset(0, 3),
                                    )
                                  ],
                                ),
                                child:
                                   Text(
                                    interest,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: controller.selected.contains(interest)
                                          ? Colors.white
                                          : Colors.black87,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),

                              ),
                            );
                          }

                          );
                        },
                      ),

                  ),


                  /// Next Button
                  Container(
                    margin: const EdgeInsets.only(bottom: 30),
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      onPressed: controller.registerUser,
                      child: Ink(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Color(0xffFF2E93),
                              Color(0xffFF6EC7),
                            ],
                          ),
                          borderRadius:
                          BorderRadius.all(Radius.circular(30)),
                        ),
                        child: Center(
                          child: Obx(() {
                            return controller.isLoading.value
                                ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
                                : const Text(
                              "Next",
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            );
                          }),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
