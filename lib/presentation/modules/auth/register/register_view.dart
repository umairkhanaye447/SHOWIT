

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:showit/core/constants/app_colors.dart';
import '../login/widgets/custom_field.dart';
import 'register_controller.dart';

class RegisterView extends GetView<RegisterController> {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {

    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );

    return Scaffold(
      body: Container(

        decoration: BoxDecoration(

          image:  DecorationImage(
              fit: BoxFit.cover,
              image: AssetImage(
            "assets/images/login.png",
          )),
        ),
        child: Container(
          color: Colors.black.withOpacity(0.55),
          height: double.infinity,
          child: Column(
            children: [
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: CircleAvatar(
                        backgroundColor: AppColors.primary,
                        child: IconButton(
                          icon: const Icon(Icons.arrow_back, color: Colors.white),
                          onPressed: () => Get.back(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [

                      Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [

                              /// TOP SECTION
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [



                                  const SizedBox(height: 10),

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





                            ],
                          ),
                        ),

                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24).copyWith(top: 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [

                            const Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                "SIGN UP",
                                style: TextStyle(
                                  fontSize: 28,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),

                            const SizedBox(height: 20),

                            /// Name
                            Obx(() => Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                customField(
                                  controller: controller.nameController,
                                  hint: "Name",
                                  icon: Icons.person_outline,
                                ),
                                if (controller.nameError.value.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(left: 10, top: 4),
                                    child: Text(
                                      controller.nameError.value,
                                      style: const TextStyle(color: Colors.red, fontSize: 12),
                                    ),
                                  ),
                              ],
                            )),

                            /// Email
                            Obx(() => Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                customField(
                                  controller: controller.emailController,
                                  hint: "Email",
                                  icon: Icons.person_outline,
                                ),
                                if (controller.emailError.value.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(left: 10, top: 4),
                                    child: Text(
                                      controller.emailError.value,
                                      style: const TextStyle(color: Colors.red, fontSize: 12),
                                    ),
                                  ),
                              ],
                            )),

                            /// Password
                            Obx(() => Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                customField(
                                  controller: controller.passwordController,
                                  hint: "Password",
                                  icon: Icons.lock_outline,
                                  isPassword: true,
                                  showEye: true,
                                  obscureText: controller.obscurePassword.value,
                                  onEyeTap: controller.togglePassword,
                                ),
                                if (controller.passwordError.value.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(left: 10, top: 4),
                                    child: Text(
                                      controller.passwordError.value,
                                      style: const TextStyle(color: Colors.red, fontSize: 12),
                                    ),
                                  ),
                              ],
                            )),

                            /// Confirm Password
                            Obx(() => Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                customField(
                                  controller: controller.confirmPasswordController,
                                  hint: "Confirm Password",
                                  icon: Icons.lock_outline,
                                  isPassword: true,
                                  showEye: true,
                                  obscureText: controller.obscureConfirmPassword.value,
                                  onEyeTap: controller.toggleConfirmPassword,
                                ),
                                if (controller.confirmPasswordError.value.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(left: 10, top: 4),
                                    child: Text(
                                      controller.confirmPasswordError.value,
                                      style: const TextStyle(color: Colors.red, fontSize: 12),
                                    ),
                                  ),
                              ],
                            )),


                          ],
                        ),
                      ),

                    ],
                  ),
                ),

              ),
              /// Sign Up Button
              Padding(
                padding: const EdgeInsets.only(left: 24,right: 24,bottom: 10,top: 15),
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
                    onPressed: controller.goToInterestSelection,
                    child: Ink(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFE81D82), Color(0xFFC50CAA)],
                        ),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: const Center(
                        child: Text(
                          "Sign Up",
                          style: TextStyle(
                              fontSize: 16,
                              color: Colors.white,
                              fontWeight: FontWeight.bold),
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
  }
}
