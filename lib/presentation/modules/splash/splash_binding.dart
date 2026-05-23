import 'package:get/get.dart';
import 'splash_controller.dart';

class SplashBinding extends Bindings {
  @override
  void dependencies() {
    // Eager put prevents rare lazy-init timing race on cold APK launch.
    Get.put<SplashController>(SplashController());
  }
}
