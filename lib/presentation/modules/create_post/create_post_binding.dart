import 'package:get/get.dart';
import '../../../data/repositories/create_post_repository.dart';
import '../../../data/services/create_post_service.dart';
import '../../../core/network/api_client.dart';
import 'create_post_controller.dart';

class CreatePostBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => CreatePostService(Get.find<ApiClient>()));
    Get.lazyPut(() => CreatePostRepository(Get.find<CreatePostService>()));
    Get.lazyPut(() => CreatePostController(Get.find<CreatePostRepository>()));
  }
}
