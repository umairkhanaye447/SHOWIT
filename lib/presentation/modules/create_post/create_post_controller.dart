import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide FormData, MultipartFile;
import 'package:dio/dio.dart' as dio;
import '../../../data/repositories/create_post_repository.dart';

class CreatePostController extends GetxController {

  final CreatePostRepository repository;

  CreatePostController(this.repository);

  RxBool isLoading = false.obs;

  late String mediaPath;

  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  RxString titleError = "".obs;

  @override
  void onInit() {
    super.onInit();

    mediaPath = Get.arguments;
  }

  Future<void> createPost() async {

    try {

      isLoading.value = true;

      dio.FormData formData = dio.FormData.fromMap({
        "title": titleController.text,
        "description": descriptionController.text,
        "visibility": "community", // or "private" depending on your app logic
        "media_type": mediaPath.endsWith(".mp4") ? "video" : "photo",
        "file": await dio.MultipartFile.fromFile(
          mediaPath,
          filename: mediaPath.split("/").last, // make sure filename is sent
        ),
      });


      await repository.createPost(formData);
      Get.back();
      Get.snackbar("Success", "Post Created");



    } catch (e) {

      Get.snackbar("Error", "Failed to create post");

    } finally {

      isLoading.value = false;

    }
  }
}
