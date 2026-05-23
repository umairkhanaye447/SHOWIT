import 'dart:collection';
import 'dart:developer';

import 'package:video_player/video_player.dart';

class VideoControllerManager {
  VideoControllerManager._();

  static final VideoControllerManager instance = VideoControllerManager._();

  final LinkedHashMap<String, VideoPlayerController> _controllers =
      LinkedHashMap<String, VideoPlayerController>();

  /// max active videos
  final int maxControllers = 3;

  /// Get or create controller
  Future<VideoPlayerController> getController(String url) async {
    final existing = _controllers.remove(url);
    if (existing != null) {
      _controllers[url] = existing;
      return existing;
    }

    log("CREATE CONTROLLER -> $url");

    final controller = VideoPlayerController.networkUrl(Uri.parse(url));

    await Future.delayed(const Duration(milliseconds: 200));
    await controller.initialize();

    await controller.setLooping(true);

    _controllers[url] = controller;

    _maintainLimit();

    return controller;
  }

  Future<void> preload(String url) async {
    final controller = await getController(url);
    if (controller.value.isPlaying) {
      await controller.pause();
    }
  }

  Future<void> playOnly(String url) async {
    for (final entry in _controllers.entries) {
      final isTarget = entry.key == url;
      final controller = entry.value;
      if (!controller.value.isInitialized) continue;
      if (isTarget) {
        await controller.play();
      } else if (controller.value.isPlaying) {
        await controller.pause();
      }
    }
  }

  Future<void> pause(String url) async {
    final controller = _controllers[url];
    if (controller == null || !controller.value.isInitialized) return;
    if (controller.value.isPlaying) {
      await controller.pause();
    }
  }

  void disposeController(String url) {
    final controller = _controllers.remove(url);
    controller?.dispose();
  }

  void _maintainLimit() {
    if (_controllers.length <= maxControllers) return;

    final firstKey = _controllers.keys.firstWhere(
      (key) => !_controllers[key]!.value.isPlaying,
      orElse: () => _controllers.keys.first,
    );

    log("DISPOSE CONTROLLER -> $firstKey");

    _controllers[firstKey]?.dispose();
    _controllers.remove(firstKey);
  }

  VideoPlayerController? getExisting(String url) {
    return _controllers[url];
  }

  void pauseAll() {
    for (final c in _controllers.values) {
      c.pause();
    }
  }

  void disposeAll() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    _controllers.clear();
  }
}
