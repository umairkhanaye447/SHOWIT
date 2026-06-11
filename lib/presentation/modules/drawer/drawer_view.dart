import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:showit/core/constants/app_colors.dart';
import 'package:showit/core/widgets/app_image.dart';

import '../../routes/app_routes.dart';
import '../userprofile/user_profile_controller.dart';
import 'drawer_controller.dart';

class AppDrawer extends GetView<AppDrawerController> {
  AppDrawer({super.key});

  //final ThemeController themeController = Get.find();
  final drawerController = Get.find<AppDrawerController>();

  @override
  Widget build(BuildContext context) {
    final hasProfileController = Get.isRegistered<UserProfileController>();
    final profileController = hasProfileController
        ? Get.find<UserProfileController>()
        : null;
    final profilePhoto = AppImage.safeNetworkUrl(
      profileController?.profilePhoto.value,
    );
    final profileName = profileController?.name.value ?? 'Profile';
    return SizedBox(
      width: MediaQuery.of(context).size.width * .70, // 👈 65% screen

      child: Drawer(
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors:
                  // themeController.isDark.value
                  //     ? [Colors.black, Colors.grey.shade900]
                  //     :
                  [Colors.white, Colors.grey.shade100],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                /// PROFILE HEADER
                Container(
                  padding: EdgeInsets.all(12),
                  child: Column(
                    children: [
                      ClipOval(
                        child: profilePhoto == null
                            ? Image.asset(
                                'assets/images/user_placeholder.png',
                                width: 80,
                                height: 80,
                                fit: BoxFit.cover,
                              )
                            : FadeInImage.assetNetwork(
                                placeholder:
                                    'assets/images/user_placeholder.png',
                                image: profilePhoto,
                                width: 80,
                                height: 80,
                                fit: BoxFit.cover,
                                imageErrorBuilder:
                                    (context, error, stackTrace) {
                                      return Image.asset(
                                        'assets/images/user_placeholder.png',
                                        width: 80,
                                        height: 80,
                                        fit: BoxFit.cover,
                                      );
                                    },
                              ),
                      ),

                      SizedBox(height: 10),
                      Text(
                        profileName,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(color: Theme.of(context).primaryColor),
                      ),
                      // Text(
                      //   "Fashion Designer, Artist",
                      //   style: Theme.of(context).textTheme.bodyMedium,
                      // ),
                      SizedBox(height: 4),
                      Obx(() {
                        final followersCount = profileController != null
                            ? profileController.followers.value
                            : 0;
                        final followingCount = profileController != null
                            ? profileController.following.value
                            : 0;
                        return Text(
                          "$followingCount Following   |   $followersCount Followers   |   ${drawerController.pushesCount.value} Pushes",
                          style: Theme.of(context).textTheme.bodySmall,
                        );
                      }),
                    ],
                  ),
                ),

                Divider(color: Theme.of(context).primaryColor),

                /// MENU ITEMS
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      buildTile(
                        iconPath: "assets/images/music.svg",
                        title: "Music Library",
                        context: context,
                      ),
                      buildTile(
                        iconPath: "assets/images/download.svg",
                        title: "Downloads",
                        context: context,
                        callBack: () {
                          Get.back(); // close drawer
                          Get.toNamed(AppRoutes.download);
                        },
                      ),
                      buildTile(
                        iconPath: "assets/images/settings.svg",
                        title: "Settings",
                        context: context,
                        callBack: () {
                          Get.back(); // close drawer
                          Get.toNamed(AppRoutes.editProfile);
                        },
                      ),

                      /// DARK MODE SWITCH
                      ListTile(
                        leading: Icon(
                          Icons.dark_mode_outlined,
                          size: 15,
                          color: Theme.of(context).primaryColor,
                        ),
                        title: Text(
                          "Dark Mode",
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(color: Theme.of(context).primaryColor),
                        ),
                        trailing: Transform.scale(
                          scale: 0.7,
                          child: Switch(
                            value: false, //themeController.isDark.value,
                            onChanged: (f) {},
                            inactiveThumbColor: Colors.white,
                            inactiveTrackColor: Theme.of(
                              context,
                            ).primaryColor.withValues(alpha: 0.5),
                            trackOutlineColor: WidgetStateProperty.all(
                              Colors.transparent,
                            ),

                            //themeController.toggleTheme,
                          ),
                        ),
                      ),

                      buildTile(
                        iconPath: "assets/images/mic.svg",
                        title: "Podcast",
                        context: context,
                      ),
                      buildTile(
                        icon: Icons.question_mark,
                        title: "Help Center",
                        context: context,
                      ),
                      buildTile(
                        icon: Icons.star_border_outlined,
                        title: "Rate Us",
                        context: context,
                      ),

                      /// LOGOUT BUTTON
                      GestureDetector(
                        onTap: () {
                          // controller.logout();
                          Get.defaultDialog(
                            title: "Logout",
                            middleText: "Are you sure you want to logout?",
                            backgroundColor: Colors.white,
                            radius: 20,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 20,
                            ),
                            barrierDismissible: true,
                            confirm: GestureDetector(
                              onTap: () async {
                                Get.back(); // close dialog

                                Navigator.of(
                                  Get.context!,
                                ).pop(); // close drawer

                                await controller.logout();
                              },
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(30),
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFFE81D82),
                                      Color(0xFFC50CAA),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black26,
                                      blurRadius: 6,
                                      offset: Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: const Center(
                                  child: Text(
                                    "Yes",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            cancel: GestureDetector(
                              onTap: () {
                                Get.back();
                              },
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: AppColors.primary,
                                    width: 1.5,
                                  ),
                                  borderRadius: BorderRadius.circular(30),
                                  color: Colors.white,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black12,
                                      blurRadius: 4,
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: const Center(
                                  child: Text(
                                    "Cancel",
                                    style: TextStyle(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },

                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 50,
                            vertical: 10,
                          ),
                          child: Container(
                            height: 40,
                            padding: EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Color(0xff30D7EB)),
                            ),
                            child: Center(
                              child: Text(
                                "Log Out",
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      color: Theme.of(context).primaryColor,
                                    ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                AppImage(path: "assets/images/logo.png", height: 45, width: 45),
                SizedBox(height: 6),
                Text(
                  "SHOWiT",
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Theme.of(context).primaryColor,
                    fontSize: 20,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  "2020 - All Right Reserved",
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: Color(0xff707070)),
                ),

                SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildTile({
    IconData? icon,
    String? iconPath,
    required String title,
    context,
    VoidCallback? callBack,
  }) {
    return ListTile(
      minTileHeight: 10,
      minVerticalPadding: 12,
      leading: SizedBox(
        width: 14,
        height: 14,
        child: icon != null
            ? Icon(icon, color: Theme.of(context).primaryColor, size: 15)
            : SvgPicture.asset(
                iconPath!,
                colorFilter: ColorFilter.mode(
                  Theme.of(context).primaryColor,
                  BlendMode.srcIn,
                ),
                height: 12,
                width: 12,
              ),
      ),
      title: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          color: Theme.of(context).primaryColor,
        ),
      ),
      onTap: callBack,
    );
  }
}
