import 'package:get/get.dart';
import 'create_write_post_controller.dart';

class CreateWritePostBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CreateWritePostController>(
          () => CreateWritePostController(),
    );
  }
}
