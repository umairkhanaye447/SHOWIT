import 'package:get/get.dart';
import '../../../core/network/api_client.dart';
import '../../../data/repositories/comment_repository.dart';
import '../../../data/services/comment_service.dart';
import 'comment_controller.dart';

class CommentBinding extends Bindings {
  @override
  void dependencies() {

    Get.lazyPut(() => CommentService(Get.find<ApiClient>()));

    Get.lazyPut(() => CommentRepository(Get.find<CommentService>()));

    Get.lazyPut<CommentController>(
          () => CommentController(
        Get.find<CommentRepository>(),
        homerepository: Get.find(),
      ),
      fenix: false,
    );

  }
}
