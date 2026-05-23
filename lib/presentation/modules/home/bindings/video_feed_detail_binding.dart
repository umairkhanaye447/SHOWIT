import 'package:get/get.dart';

import '../controllers/video_feed_detail_controller.dart';

class VideoFeedDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(VideoFeedDetailController());
  }
}
