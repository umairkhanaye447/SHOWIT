import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../main/main_controller.dart';
import 'normal_feed_screen.dart';
import 'classic_feed_screen.dart';

class VideoFeedScreen extends StatelessWidget {
  const VideoFeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final mainController = Get.find<MainController>();
    return Obx(() {
      if (mainController.showNormalFeed.value) {
        return const NormalFeedScreen(attachScrollController: true);
      } else {
        return const ClassicFeedScreen();
      }
    });
  }
}
