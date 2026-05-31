import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/bindings_interface.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:showit/core/network/api_client.dart';
import 'package:showit/data/repositories/comment_repository.dart';
import 'package:showit/data/repositories/home_repository.dart';
import 'package:showit/data/services/comment_service.dart';
import '../controllers/pinterest_detail_controller.dart';

class PinterestDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => CommentService(Get.find<ApiClient>()));
    Get.lazyPut(() => CommentRepository(Get.find<CommentService>()));

    Get.lazyPut<PinterestDetailController>(
      () => PinterestDetailController(
        commentRepository: Get.find<CommentRepository>(),
        homeRepository: Get.find<HomeRepository>(),
      ),
    );
  }
}
