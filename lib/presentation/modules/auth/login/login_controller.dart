import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:showit/core/network/dio_interceptor.dart';
import 'package:showit/core/network/network_exceptions.dart';
import 'package:showit/core/services/messaging_service.dart';
import 'package:showit/core/services/user_session_service.dart';
import 'package:showit/data/repositories/auth_repository.dart';
import 'package:showit/presentation/modules/main/main_view.dart';
import 'package:showit/presentation/modules/drawer/drawer_controller.dart';
import '../../../routes/app_routes.dart';

class LoginController extends GetxController {
  final AuthRepository authRepository;
  final _secureStorage = const FlutterSecureStorage();

  LoginController(this.authRepository);

  /// Text Controllers
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  /// Reactive State
  RxBool rememberMe = false.obs;
  RxBool obscurePassword = true.obs;
  RxBool isLoading = false.obs;

  /// Error messages
  RxString emailError = "".obs;
  RxString passwordError = "".obs;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      loadSavedCredentials();
    });
  }

  @override
  void onReady() {
    super.onReady();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  void toggleRememberMe(bool? value) {
    rememberMe.value = value ?? false;
  }

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  /// Validation Method
  bool validateFields() {
    emailError.value = "";
    passwordError.value = "";

    bool isValid = true;

    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty) {
      emailError.value = "Email is required";
      isValid = false;
    } else if (!GetUtils.isEmail(email)) {
      emailError.value = "Enter valid email";
      isValid = false;
    }

    if (password.isEmpty) {
      passwordError.value = "Password is required";
      isValid = false;
    } else if (password.length < 8) {
      passwordError.value = "Password must be at least 8 characters";
      isValid = false;
    }

    return isValid;
  }

  /// LOGIN FUNCTION
  Future<void> login() async {
    if (!validateFields()) return; // stop if validation fails

    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    try {
      isLoading.value = true;

      final loginModel = await authRepository.login(email, password);
      log("API RESPONSE: $loginModel");
      log("LOGIN SUCCESS: ${loginModel.success}");
      log("LOGIN MESSAGE: ${loginModel.message}");
      log("LOGIN TOKEN: ${loginModel.data?.token}");
      log("LOGIN USER ID: ${loginModel.data?.user?.id}");

      if (loginModel.success != true) {
        Get.snackbar(
          "Login failed",
          loginModel.message ??
              "Unable to login. Please check your credentials.",
        );
        return;
      }

      final token = loginModel.data?.token;
      final loginUser = loginModel.data?.user;

      if (token == null || token.isEmpty || loginUser?.id == null) {
        Get.snackbar(
          "Login failed",
          "Login response was incomplete. Please try again.",
        );
        return;
      }

      /// SAVE TOKEN
      await _secureStorage.write(key: "token", value: token);
      await _secureStorage.write(
        key: 'user_id',
        value: loginUser!.id.toString(),
      );
      await _secureStorage.write(key: 'user_name', value: loginUser.name ?? '');
      await _secureStorage.write(
        key: 'user_photo',
        value: loginUser.profilePhoto ?? '',
      );
      await _secureStorage.write(
        key: 'user_email',
        value: loginUser.email ?? '',
      );
      await UserSessionService.savePushesCountForUser(
        loginUser.id!,
        loginUser.pushesCount ?? 0,
      );

      DioInterceptor.invalidateTokenCache();

      if (isClosed) return;

      /// HANDLE REMEMBER ME
      if (rememberMe.value) {
        await saveCredentials(email, password);
      } else {
        await clearCredentials();
      }

      if (Get.isRegistered<AppDrawerController>()) {
        await Get.find<AppDrawerController>().refreshStoredPushesCount();
      }

      // Run FCM registration in background without blocking the login flow
      MessagingService.registerCurrentUserToken().timeout(
        const Duration(seconds: 10),
      ).catchError((e, stack) {
        log('FCM registration skipped or timed out: $e');
      });

      Get.snackbar("Success", loginModel.message ?? "Login successful");
      log('Attempting navigation to ${AppRoutes.main}');
      await Get.offAllNamed(AppRoutes.main);
      log('Current route after navigation: ${Get.currentRoute}');
      if (Get.currentRoute != AppRoutes.main) {
        log('Named route navigation failed, falling back to MainView');
        await Get.offAll(() => const MainView());
      }
    } catch (e) {
      if (e is DioException) {
        final message = NetworkExceptions.getErrorMessage(e);
        Get.snackbar("Error", message);
      } else {
        Get.snackbar("Error", "Unexpected error occurred");
      }
    } finally {
      isLoading.value = false;
    }
  }

  /// LOAD SAVED EMAIL/PASSWORD (single readAll — fewer platform round-trips than multiple reads)
  Future<void> loadSavedCredentials() async {
    final Map<String, String> all = await _secureStorage.readAll();
    if (all["remember_me"] == "true") {
      rememberMe.value = true;
      final savedEmail = all["saved_email"];
      final savedPassword = all["saved_password"];
      if (savedEmail != null && savedEmail.isNotEmpty) {
        emailController.text = savedEmail;
      }
      if (savedPassword != null && savedPassword.isNotEmpty) {
        passwordController.text = savedPassword;
      }
    }
  }

  /// SAVE LOGIN INFO
  Future<void> saveCredentials(String email, String password) async {
    await _secureStorage.write(key: "remember_me", value: "true");
    await _secureStorage.write(key: "saved_email", value: email);
    await _secureStorage.write(key: "saved_password", value: password);
  }

  /// CLEAR SAVED INFO
  Future<void> clearCredentials() async {
    await _secureStorage.delete(key: "remember_me");
    await _secureStorage.delete(key: "saved_email");
    await _secureStorage.delete(key: "saved_password");
  }
}
