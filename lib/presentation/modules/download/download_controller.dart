import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class DownloadController extends GetxController {
  /// Call this when the screen opens
  void setSystemUIForScreen(BuildContext context) {
    final theme = Theme.of(context);
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      statusBarColor: theme.colorScheme.primary,
      statusBarIconBrightness: Brightness.dark,
      //systemNavigationBarColor: Colors.purple,
      systemNavigationBarIconBrightness: Brightness.dark,
    ));
  }

  /// Reset to default when leaving screen
  void resetSystemUI() {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.white,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ));
  }
}
