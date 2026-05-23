import 'package:get/get.dart';
import '../../../core/network/api_client.dart';
import '../../../data/services/profile_service.dart';
import '../../../data/repositories/profile_repository.dart';

class ProfileBinding extends Bindings {
  @override
  void dependencies() {
    //
    // Get.lazyPut(() => ProfileService(Get.find<ApiClient>()));
    //
    // Get.lazyPut(() => ProfileRepository(Get.find<ProfileService>()));

  }
}
