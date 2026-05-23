import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showit/core/widgets/app_image.dart';
import 'package:showit/core/widgets/circle_back_arrow.dart';
import '../user_profile_controller.dart';
import 'edit_profile_controller.dart';

class EditProfileView extends GetView<EditProfileController> {
  EditProfileView({super.key});
  final profileController = Get.find<UserProfileController>();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircleBackArrow(
            icon: Icons.keyboard_backspace,
            callback: () {
              Get.back();
            },
            color: Colors.red,
          ),
        ),
        title: const Text("Edit Profile"),
        centerTitle: true,
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20).copyWith(top: 0),

          child: Column(
            children: [
              /// 🔥 Profile Image Section
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        // const CircleAvatar(
                        //   radius: 55,
                        //   backgroundImage:
                        //   AssetImage("assets/images/profile.png"),
                        // ),
                        Obx(() {
                          return ClipOval(
                            child: controller.imagePath.value.isNotEmpty
                                ? Image.file(
                                    File(controller.imagePath.value),
                                    width: 80,
                                    height: 80,
                                    fit: BoxFit.cover,
                                  )
                                : (() {
                                    final safeUrl = AppImage.safeNetworkUrl(
                                      profileController.profilePhoto.value,
                                    );
                                    if (safeUrl == null) {
                                      return Image.asset(
                                        'assets/images/user_placeholder.png',
                                        width: 80,
                                        height: 80,
                                        fit: BoxFit.cover,
                                      );
                                    }
                                    return FadeInImage.assetNetwork(
                                      placeholder:
                                          'assets/images/user_placeholder.png',
                                      image: safeUrl,
                                      width: 80,
                                      height: 80,
                                      fit: BoxFit.cover,
                                      imageErrorBuilder:
                                          (context, error, stackTrace) {
                                            return Image.asset(
                                              'assets/images/user_placeholder.png',
                                              width: 80,
                                              height: 80,
                                              fit: BoxFit.cover,
                                            );
                                          },
                                    );
                                  })(),
                          );
                        }),

                        GestureDetector(
                          onTap: controller.changeProfilePhoto,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [
                                  theme.primaryColor,
                                  theme.colorScheme.secondary,
                                ],
                              ),
                            ),
                            child: const Icon(
                              Icons.camera_alt,
                              size: 18,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    TextButton(
                      onPressed: controller.changeProfilePhoto,
                      child: Text(
                        "Change Profile Photo",
                        style: TextStyle(
                          color: theme.primaryColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              /// 🔥 Form Section
              _sectionCard(
                context,
                children: [
                  _title("Display Name", context),

                  _inputField(
                    controller.nameController,
                    "Enter your name",
                    context,
                  ),

                  const SizedBox(height: 15),

                  _title("Bio", context),

                  _inputField(
                    controller.bioController,
                    "Fashion Designer | Artist",
                    context,
                    maxLength: 70,
                  ),

                  const SizedBox(height: 15),

                  _title("About", context),

                  _inputField(
                    controller.aboutController,
                    "Tell something about yourself...",
                    context,
                    maxLines: 4,
                  ),
                ],
              ),

              const SizedBox(height: 30),

              /// 🔥 Save Button
              Obx(
                () => SizedBox(
                  width: double.infinity,
                  height: 55,

                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                      gradient: const LinearGradient(
                        colors: [Color(0xFFE81D82), Color(0xFFC50CAA)],
                      ),
                    ),

                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),

                      onPressed: controller.isLoading.value
                          ? null
                          : controller.saveProfile,

                      child: controller.isLoading.value
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(
                              "Save Changes",
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: Colors.white,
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

  /// SECTION CARD
  Widget _sectionCard(BuildContext context, {required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  /// TITLE
  Widget _title(String text, BuildContext context) {
    final theme = Theme.of(context);

    return Text(text, style: theme.textTheme.titleLarge);
  }

  /// INPUT FIELD
  Widget _inputField(
    TextEditingController controller,
    String hint,
    BuildContext context, {
    int maxLines = 1,
    int? maxLength,
  }) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: 8),

      child: TextField(
        controller: controller,
        maxLines: maxLines,
        maxLength: maxLength,
        style: theme.textTheme.bodyLarge?.copyWith(
          color: Colors.black,
        ),
        cursorColor: Colors.black,

        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            color: Colors.grey.shade500,
          ),
          filled: true,
          fillColor: Colors.grey.shade100,

          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),

          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}
