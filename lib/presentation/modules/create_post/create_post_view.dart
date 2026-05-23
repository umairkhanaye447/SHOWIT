import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showit/core/widgets/circle_back_arrow.dart';
import 'create_post_controller.dart';

class CreatePostView extends GetView<CreatePostController> {
  const CreatePostView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: theme.scaffoldBackgroundColor,
        centerTitle: true,
        title: Text(
          "Create Post",
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.primaryColor,
          ),
        ),
        leading: Padding(
          padding: const EdgeInsets.all(10.0),
          child: CircleBackArrow(
            icon: Icons.keyboard_backspace,
            color: Colors.red,
            callback: () {
              Get.back();
            },
          ),
        ),
      ),

      /// Scrollable content
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              /// MEDIA PREVIEW
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: controller.mediaPath.isNotEmpty
                    ? Image.file(
                  File(controller.mediaPath),
                  width: double.infinity,
                  height: 220,
                  fit: BoxFit.cover,
                )
                    : Container(
                  width: double.infinity,
                  height: 220,
                  color: Colors.grey.shade300,
                  child: const Icon(
                    Icons.image,
                    size: 60,
                    color: Colors.white70,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              /// TITLE FIELD
              Text(
                "Title",
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Obx(
                    () => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: controller.titleController,
                      decoration: InputDecoration(
                        hintText: "Enter title",
                        filled: true,
                        fillColor: Colors.grey.shade100,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onChanged: (_) {
                        if (controller.titleError.value.isNotEmpty) {
                          controller.titleError.value = "";
                        }
                      },
                    ),
                    if (controller.titleError.value.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          controller.titleError.value,
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 12,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              /// DESCRIPTION FIELD
              Text(
                "Description",
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: controller.descriptionController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: "Write something about this post",
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),

      /// POST BUTTON ABOVE KEYBOARD
      bottomNavigationBar: Obx(
            () => Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: SizedBox(
            height: 56,
            child: ElevatedButton(
              onPressed: controller.isLoading.value
                  ? null
                  : () {
                // Inline title validation
                if (controller.titleController.text.trim().isEmpty) {
                  controller.titleError.value = "Title cannot be empty";
                  return;
                }
                controller.createPost();
              },
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
              ),
              child: Ink(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFE81D82), Color(0xFFC50CAA)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.purple.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Container(
                  alignment: Alignment.center,
                  child: controller.isLoading.value
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                    "Post",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
