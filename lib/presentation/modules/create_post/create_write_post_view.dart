import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'create_write_post_controller.dart';

class CreateWritePostView extends GetView<CreateWritePostController> {
  const CreateWritePostView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Obx(() {
        return Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: controller.backgrounds[controller.selectedBgIndex.value],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                /// 🔝 TOP BAR
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () => Get.back(),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: theme.colorScheme.surface,
                          ),
                          child: Icon(
                            Icons.keyboard_backspace,
                            size: 18,
                            color: theme.primaryColor,
                          ),
                        ),
                      ),
                      Text(
                        "Create Post",
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.onPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      GestureDetector(
                        onTap: controller.isLoading.value
                            ? null
                            : controller.post,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surface,
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: controller.isLoading.value
                              ? SizedBox(
                                  height: 16,
                                  width: 16,
                                  child: CircularProgressIndicator(
                                    color: theme.primaryColor,
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(
                                  "Post",
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.primaryColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),

                /// ✍️ CAPTURE AREA (only this will be posted)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    child: RepaintBoundary(
                      key: controller.textPostKey,
                      child: GestureDetector(
                        onTap: () {
                          FocusScope.of(
                            context,
                          ).requestFocus(controller.focusNode);
                        },
                        child: Container(
                          width: double.infinity,
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(horizontal: 30),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors:
                                  controller.backgrounds[controller
                                      .selectedBgIndex
                                      .value],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: TextField(
                            controller: controller.textController,
                            focusNode: controller.focusNode,
                            autofocus: true,
                            maxLines: null,
                            textAlign: TextAlign.center,
                            cursorColor: theme.colorScheme.onPrimary,
                            keyboardType: TextInputType.multiline,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: theme.colorScheme.onPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                            decoration: InputDecoration(
                              hintText: "What's on your mind?",
                              hintStyle: theme.textTheme.headlineSmall
                                  ?.copyWith(
                                    color: theme.colorScheme.onPrimary
                                        .withOpacity(0.68),
                                  ),
                              fillColor: Colors.transparent,
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                /// 🎨 BACKGROUND SELECTOR (excluded from capture)
                Container(
                  height: 110,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface.withOpacity(0.15),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(25),
                    ),
                  ),
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: controller.backgrounds.length,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemBuilder: (context, index) {
                      final isSelected =
                          controller.selectedBgIndex.value == index;

                      return GestureDetector(
                        onTap: () => controller.changeBackground(index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.symmetric(horizontal: 10),
                          width: isSelected ? 70 : 60,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: controller.backgrounds[index],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: isSelected
                                ? [
                                    const BoxShadow(
                                      color: Colors.white,
                                      blurRadius: 10,
                                    ),
                                  ]
                                : [],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}
