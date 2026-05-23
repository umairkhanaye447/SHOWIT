import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:showit/presentation/routes/app_routes.dart';

class SplashController extends GetxController
    with GetSingleTickerProviderStateMixin {

  late AnimationController animationController;

  final _secureStorage = const FlutterSecureStorage();
  bool _didNavigate = false;

  @override
  void onInit() {
    super.onInit();

    animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );

    animationController.forward();

    // Absolute watchdog for APK cold-start edge cases.
    Future<void>.delayed(const Duration(seconds: 8), () {
      _safeNavigate(AppRoutes.onBoarding);
    });

    _navigateAfterDelay();
  }

  void _navigateAfterDelay() async {
    await Future.delayed(const Duration(seconds: 3));

    String? token;
    try {
      // Keystore / migration can occasionally stall; timeout keeps startup moving.
      token = await _secureStorage
          .read(key: "token")
          .timeout(const Duration(seconds: 2));
    } catch (_) {
      token = null;
    }

    if (token != null && token.isNotEmpty) {
      _safeNavigate(AppRoutes.main);
    } else {
      _safeNavigate(AppRoutes.onBoarding);
    }
  }

  void _safeNavigate(String route) {
    if (_didNavigate || isClosed) return;
    _didNavigate = true;
    Get.offAllNamed(route);
  }

  @override
  void onClose() {
    animationController.dispose();
    super.onClose();
  }

}
