import 'package:get/get.dart';
import 'package:showit/core/network/api_client.dart';
import 'package:showit/data/services/auth_service.dart';
import 'package:showit/data/repositories/auth_repository.dart';
import 'register_controller.dart';

class RegisterBinding extends Bindings {

  @override
  void dependencies() {


    Get.lazyPut<AuthService>(() => AuthService(Get.find<ApiClient>()));

    Get.lazyPut<AuthRepository>(() => AuthRepository(Get.find<AuthService>()));

    Get.lazyPut<RegisterController>(
          () => RegisterController(Get.find<AuthRepository>()),
    );

  }

}
