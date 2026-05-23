import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:showit/core/services/user_session_service.dart';
import 'package:showit/data/repositories/auth_repository.dart';
import 'package:showit/core/network/dio_interceptor.dart';
import 'package:showit/core/network/network_exceptions.dart';
import '../../routes/app_routes.dart';

class AppDrawerController extends GetxController {

  final AuthRepository authRepository;

  AppDrawerController(this.authRepository);

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  RxBool isLoading = false.obs;
  RxInt pushesCount = 0.obs;

  @override
  void onInit() {
    super.onInit();
    refreshStoredPushesCount();
  }

  Future<void> refreshStoredPushesCount() async {
    pushesCount.value = await UserSessionService.readCurrentUserPushesCount();
  }

  Future<void> logout() async {

    try {

      isLoading.value = true;

      /// CALL LOGOUT API
      await authRepository.logout();

    } catch (e) {

      /// Even if API fails we still logout locally
      if (e is DioException) {
        final message = NetworkExceptions.getErrorMessage(e);
        Get.snackbar("Error", message);
      }

    } finally {

      /// CLEAR TOKEN
     await _secureStorage.deleteAll();
      await _secureStorage.delete(key: "token");
      DioInterceptor.invalidateTokenCache();

      /// NAVIGATE TO LOGIN
      Get.offAllNamed(AppRoutes.login);

      Get.snackbar("Success", "Logged out successfully");

      isLoading.value = false;
    }
  }
}
