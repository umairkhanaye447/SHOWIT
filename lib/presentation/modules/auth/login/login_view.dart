

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../routes/app_routes.dart';
import 'login_controller.dart';
import 'widgets/custom_field.dart';

class LoginView extends GetView<LoginController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final size = MediaQuery.sizeOf(context);
    final bgCacheW = (size.width * dpr).round();
    final bgCacheH = (size.height * dpr).round();

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        fit: StackFit.expand,
        children: [

          /// Background (decode at screen resolution — avoids full-size bitmap decode jank)
          Image.asset(
            "assets/images/login.png",
            fit: BoxFit.cover,
            cacheWidth: bgCacheW,
            cacheHeight: bgCacheH,
            filterQuality: FilterQuality.medium,
          ),

          /// Overlay
          Container(color: Colors.black.withValues(alpha: 0.55)),

          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

                return SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.fromLTRB(24, 0, 24, bottomInset + 20),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: IntrinsicHeight(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          /// TOP SECTION
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              /// Back Button
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Padding(
                                  padding: const EdgeInsets.only(top: 10),
                                  child: CircleAvatar(
                                    backgroundColor: AppColors.primary,
                                    child: IconButton(
                                      icon: const Icon(
                                        Icons.arrow_back,
                                        color: Colors.white,
                                      ),
                                      onPressed: () {
                                        Get.offAllNamed(AppRoutes.onBoarding);
                                      },
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 10),

                              /// Logo
                              Image.asset(
                                "assets/images/logo.png",
                                height: 80,
                              ),

                              const SizedBox(height: 5),

                              const Text(
                                "SHOWiT",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),

                          /// MIDDLE SECTION
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "SIGN IN",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 20),

                              /// Email Field
                              Obx(
                                () => Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    customField(
                                      controller: controller.emailController,
                                      hint: "Email",
                                      icon: Icons.person_outline,
                                    ),
                                    if (controller.emailError.value.isNotEmpty)
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          left: 10,
                                          top: 4,
                                        ),
                                        child: Text(
                                          controller.emailError.value,
                                          style: const TextStyle(
                                            color: Colors.red,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),

                              /// Password Field
                              Obx(
                                () => Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    customField(
                                      controller: controller.passwordController,
                                      hint: "Password",
                                      icon: Icons.lock_outline,
                                      isPassword: true,
                                      showEye: true,
                                      obscureText:
                                          controller.obscurePassword.value,
                                      onEyeTap:
                                          controller.togglePasswordVisibility,
                                    ),
                                    if (controller
                                        .passwordError.value.isNotEmpty)
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          left: 10,
                                          top: 4,
                                        ),
                                        child: Text(
                                          controller.passwordError.value,
                                          style: const TextStyle(
                                            color: Colors.red,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),

                              /// Remember Row
                              Obx(
                                () => Row(
                                  children: [
                                    Checkbox(
                                      value: controller.rememberMe.value,
                                      activeColor: AppColors.primary,
                                      onChanged: controller.toggleRememberMe,
                                    ),
                                    const Text(
                                      "Remember Me",
                                      style: TextStyle(color: Colors.white),
                                    ),
                                    const Spacer(),
                                    TextButton(
                                      onPressed: () {},
                                      child: const Text(
                                        "Forgot Password?",
                                        style: TextStyle(
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          /// BUTTON
                          Padding(
                            padding: const EdgeInsets.only(bottom: 20),
                            child: SizedBox(
                              width: double.infinity,
                              height: 55,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                ),
                                onPressed: () {
                                  controller.login();
                                },
                                child: Ink(
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFFE81D82),
                                        Color(0xFFC50CAA),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  child: const Center(
                                    child: Text(
                                      "Sign In",
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
