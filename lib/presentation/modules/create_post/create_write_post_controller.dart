import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:dio/dio.dart' as dio;
import '../../../data/repositories/create_post_repository.dart';

class CreateWritePostController extends GetxController {
  final CreatePostRepository repository = Get.find(); // Use existing repository

  final TextEditingController textController = TextEditingController();
  final FocusNode focusNode = FocusNode();

  RxInt selectedBgIndex = 0.obs;

  final List<List<Color>> backgrounds = [
    [Color(0xFF1D8AE9), Color(0xFFC90DA6)],
    [Colors.deepPurple, Colors.pink],
    [Colors.orange, Colors.red],
    [Colors.green, Colors.teal],
    [Colors.black87, Colors.grey],
  ];

  RxBool isLoading = false.obs;

  // Key to capture widget as image
  final textPostKey = GlobalKey();

  void changeBackground(int index) {
    selectedBgIndex.value = index;
  }

  /// 🔹 Capture the text widget as a high-resolution image
  Future<File?> captureTextPost() async {
    try {
      final context = textPostKey.currentContext;
      if (context == null) return null;

      final boundary = context.findRenderObject() as RenderRepaintBoundary;
      if (boundary.debugNeedsPaint) {
        await WidgetsBinding.instance.endOfFrame;
      }

      final pixelRatio =
          ui.PlatformDispatcher.instance.views.first.devicePixelRatio * 2.0;

      final ui.Image image = await boundary.toImage(pixelRatio: pixelRatio);

      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      final pngBytes = byteData!.buffer.asUint8List();

      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/text_post.png');
      await file.writeAsBytes(pngBytes);

      print("✅ Text post captured at ${image.width}x${image.height}");
      return file;
    } catch (e) {
      print("❌ Error capturing text post: $e");
      return null;
    }
  }

  /// 🔹 Post text + background as image
  Future<void> post() async {
    final text = textController.text.trim();

    if (text.isEmpty) {
      Get.snackbar("Error", "Write something first");
      return;
    }

    isLoading.value = true;
    focusNode.unfocus();
    await Future.delayed(const Duration(milliseconds: 40));

    File? imageFile = await captureTextPost();
    if (imageFile == null) {
      Get.snackbar("Error", "Failed to create image from text");
      isLoading.value = false;
      return;
    }

    try {
      dio.FormData formData = dio.FormData.fromMap({
        "title": "text",
        "description": "",
        "visibility": "community",
        "media_type": "photo",
        "file": await dio.MultipartFile.fromFile(
          imageFile.path,
          filename: "text_post.png",
        ),
      });

      await repository.createPost(formData);

      Get.back(result: true); // send result back

      Get.snackbar("Success", "Post Created");
    } catch (e) {
      print("❌ Post API error: $e");
      Get.snackbar("Error", "Failed to create post");
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    textController.dispose();
    focusNode.dispose();
    super.onClose();
  }
}
