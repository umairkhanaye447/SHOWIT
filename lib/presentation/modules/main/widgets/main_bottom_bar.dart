import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../main_controller.dart';

/// Rounded [BottomAppBar] with four tabs — used on [MainView] and overlays
/// (e.g. video feed detail) so the footer stays consistent.
class MainBottomNavigationBar extends StatelessWidget {
  const MainBottomNavigationBar({super.key});

  static const _icons = <MapEntry<String, int>>[
    MapEntry('assets/images/bell.svg', 0),
    MapEntry('assets/images/chat.svg', 1),
    MapEntry('assets/images/board_icon.svg', 2),
    MapEntry('assets/images/user_icon.svg', 3),
  ];

  @override
  Widget build(BuildContext context) {
    return BottomAppBar(
      elevation: 0,
      notchMargin: 14,
      child: Container(
        height: 68,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(35),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.07),
              blurRadius: 5,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            for (int i = 0; i < 2; i++) _icon(_icons[i].key, _icons[i].value),
            const SizedBox(width: 20),
            for (int i = 2; i < 4; i++) _icon(_icons[i].key, _icons[i].value),
          ],
        ),
      ),
    );
  }

  Widget _icon(String asset, int index) {
    return Obx(() {
      final controller = Get.find<MainController>();
      final isSelected = controller.currentIndex.value == index;
      return SizedBox(
        width: 52,
        height: 52,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => controller.bottomBarTapFromOverlay(index),
          child: Center(
            child: AnimatedScale(
              duration: const Duration(milliseconds: 160),
              curve: Curves.easeOutCubic,
              scale: isSelected ? 1.2 : 1.0,
              child: SvgPicture.asset(
                asset,
                height: 18,
                width: 18,
                colorFilter: ColorFilter.mode(
                  isSelected ? Colors.purple : Colors.grey,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
        ),
      );
    });
  }
}
