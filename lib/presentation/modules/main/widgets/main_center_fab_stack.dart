import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showit/core/enums/fab_option.dart';

import '../main_controller.dart';
import 'animated_logo_fab.dart';
import 'floating_option_button.dart';
import 'glowing_fab_button.dart';

class MainCenterFabStack extends StatelessWidget {
  const MainCenterFabStack({super.key});

  static const _fabOptions = <Map<String, dynamic>>[
    {
      "icon": Icons.camera_alt,
      "color": Colors.pink,
      "option": FabOption.camera,
    },
    {
      "icon": Icons.photo_library,
      "color": Colors.orange,
      "option": FabOption.gallery,
    },
    {"icon": Icons.edit, "color": Colors.blue, "option": FabOption.writePost},
    {"icon": Icons.videocam, "color": Colors.purple, "option": FabOption.video},
  ];

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MainController>();
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.bottomCenter,
      children: [
        Positioned(
          bottom: 20,
          child: AnimatedLogoFab(
            size: 60,
            onTap: controller.onCenterLogoTap,
            onDoubleTap: controller.onCenterLogoDoubleTap,
          ),
        ),
        Positioned(
          bottom: 90,
          right: 20,
          child: Obx(() {
            // Hide the pink "+" FAB button when on the Reels screen (Home sub-tab 1)
            if (controller.currentIndex.value == 0 &&
                controller.currentHomeSubTab.value == 1) {
              return const SizedBox();
            }

            return SizedBox(
              width: 60,
              height: _fabOptions.length * 70.0 + 60,
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  for (var i = 0; i < _fabOptions.length; i++)
                    AnimatedPositioned(
                      duration: const Duration(milliseconds: 300),
                      bottom: controller.isFabExpanded.value
                          ? (i + 1) * 70.0
                          : 0,
                      child: FloatingOptionButton(
                        icon: _fabOptions[i]['icon'] as IconData,
                        color: _fabOptions[i]['color'] as Color,
                        onTap: () => controller.onFabOptionTap(
                          _fabOptions[i]['option'] as FabOption,
                        ),
                      ),
                    ),
                  GlowingFabButton(
                    isExpanded: controller.isFabExpanded.value,
                    onTap: controller.toggleFab,
                  ),
                ],
              ),
            );
          }),
        ),
      ],
    );
  }
}
