import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../data/repositories/user_profile_repository.dart';
import '../user_profile_controller.dart';

class EditProfileController extends GetxController {
  final UserProfileRepository userprofileRepository;

  EditProfileController(this.userprofileRepository);

  final nameController = TextEditingController();
  final bioController = TextEditingController();

  final aboutController = TextEditingController();

  final profileController = Get.find<UserProfileController>();

  RxBool isLoading = false.obs;

  RxString imagePath = "".obs;

  List<String> selectedInterests = [];

  @override
  void onInit() {
    nameController.text = profileController.name.value;
    // bioController.text = profileController.bio.value;

    super.onInit();
  }

  Future<void> saveProfile() async {
    try {
      isLoading.value = true;
      print(
        "${nameController.text} and ${profileController.email.value}"
        "$imagePath"
        "$selectedInterests",
      );
      final rawBio = bioController.text.trim();
      final bio = rawBio.length > 70 ? rawBio.substring(0, 70) : rawBio;

      await userprofileRepository.updateProfile(
        name: nameController.text.trim(),
        email: profileController.email.value,
        bio: bio,
        imagePath: imagePath.value.isEmpty ? null : imagePath.value,
        interests: selectedInterests,
      );

      await profileController.fetchProfile();
      Get.back();
      Get.snackbar("Success", "Profile updated successfully");
    } catch (e) {
      Get.snackbar("Error", "Failed to update profile");
    } finally {
      isLoading.value = false;
    }
  }

  /// Pick Image
  Future<void> changeProfilePhoto() async {
    final picker = ImagePicker();

    final image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      imagePath.value = image.path; // reactive update
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    bioController.dispose();
    aboutController.dispose();
    super.onClose();
  }
}
