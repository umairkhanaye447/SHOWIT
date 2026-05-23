import 'package:get/get.dart';
import 'package:showit/core/network/api_client.dart';
import 'package:showit/data/repositories/auth_repository.dart';
import 'package:showit/data/services/auth_service.dart';
import 'login_controller.dart';

class LoginBinding extends Bindings {
  @override
  void dependencies() {

    // Depends on AuthRepository
    Get.lazyPut<LoginController>(() => LoginController(Get.find()));
  }
}

