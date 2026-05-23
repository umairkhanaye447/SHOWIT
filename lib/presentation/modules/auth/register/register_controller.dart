import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showit/core/network/network_exceptions.dart';
import 'package:showit/data/repositories/auth_repository.dart';
import '../../../routes/app_routes.dart';



class RegisterController extends GetxController {

  final AuthRepository authRepository;

  RegisterController(this.authRepository);

  /// Controllers
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  /// UI State
  RxBool obscurePassword = true.obs;
  RxBool obscureConfirmPassword = true.obs;
  RxBool savePassword = false.obs;

  /// Error Messages
  RxString nameError = "".obs;
  RxString emailError = "".obs;
  RxString passwordError = "".obs;
  RxString confirmPasswordError = "".obs;

  void togglePassword() {
    obscurePassword.value = !obscurePassword.value;
  }

  void toggleConfirmPassword() {
    obscureConfirmPassword.value = !obscureConfirmPassword.value;
  }

  void toggleSavePassword(bool? value) {
    savePassword.value = value ?? false;
  }

  /// Validation Method
  bool validateFields() {

    nameError.value = "";
    emailError.value = "";
    passwordError.value = "";
    confirmPasswordError.value = "";

    bool isValid = true;

    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    final confirmPassword = confirmPasswordController.text.trim();

    if (name.isEmpty) {
      nameError.value = "Name is required";
      isValid = false;
    }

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

    if (confirmPassword.isEmpty) {
      confirmPasswordError.value = "Confirm password required";
      isValid = false;
    } else if (confirmPassword != password) {
      confirmPasswordError.value = "Passwords do not match";
      isValid = false;
    }

    return isValid;
  }

  void goToInterestSelection() {

    if (!validateFields()) return;

    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    final confirmPassword = confirmPasswordController.text.trim();

    Get.toNamed(
      AppRoutes.chooseInterest,
      arguments: {
        "name": name,
        "email": email,
        "password": password,
        "confirmPassword": confirmPassword,
      },
    );
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
