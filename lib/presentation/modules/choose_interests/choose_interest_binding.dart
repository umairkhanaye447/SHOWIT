import 'package:get/get.dart';
import '../../../data/repositories/auth_repository.dart';
import 'choose_interest_controller.dart';

class ChooseInterestBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ChooseInterestController>(
          () => ChooseInterestController(Get.find<AuthRepository>()),);
  }
}
