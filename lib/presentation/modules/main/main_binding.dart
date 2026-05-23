import 'package:get/get.dart';
import 'package:showit/data/repositories/profile_repository.dart';
import 'package:showit/data/repositories/user_profile_repository.dart';
import 'package:showit/data/services/auth_service.dart';
import 'package:showit/data/services/profile_service.dart';
import 'package:showit/data/services/user_profile_service.dart';
import 'package:showit/presentation/modules/download/download_controller.dart';
import 'package:showit/presentation/modules/userprofile/edituserprofile/edit_profile_controller.dart';
import 'package:showit/presentation/modules/userprofile/user_profile_controller.dart';
import '../../../core/network/api_client.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/home_repository.dart';
import '../../../data/services/home_service.dart';
import '../chat/chat_controller.dart';
import '../drawer/drawer_controller.dart';
import 'main_controller.dart';
import '../explore/explore_controller.dart';
import '../profile/profile_controller.dart';
import '../home/home_controller.dart';
import '../home/controllers/video_feed_controller.dart';

class MainBinding extends Bindings {
  @override
  void dependencies() {
    // 1️⃣ Core dependencies
    Get.lazyPut(() => HomeService(Get.find()));
    Get.lazyPut(() => HomeRepository(Get.find()));
    Get.lazyPut(() => ExploreController(Get.find()), fenix: true);

    Get.put(MainController());

    Get.lazyPut(() => ProfileService(Get.find()));
    Get.lazyPut(() => ProfileRepository(Get.find()));
    // Keep HomeController alive across view/tab switches to avoid repeated
    // startup requests (/community/works and /users/recommended).
    if (!Get.isRegistered<HomeController>()) {
      Get.put(HomeController(Get.find()), permanent: true);
    }
    Get.lazyPut(() => VideoFeedController(Get.find()), fenix: true);
    Get.lazyPut(() => ChatController(), fenix: true);
    Get.lazyPut(() => ProfileController(Get.find()), fenix: true);
    Get.lazyPut(() => DownloadController(), fenix: true);
    Get.lazyPut(() => EditProfileController(Get.find()), fenix: true);
  }
}
