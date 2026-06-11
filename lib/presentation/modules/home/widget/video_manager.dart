import 'dart:collection';
import 'dart:developer';

import 'package:cached_video_player_plus/cached_video_player_plus.dart';

class VideoControllerManager {
  VideoControllerManager._();

  static final VideoControllerManager instance = VideoControllerManager._();

  final LinkedHashMap<String, CachedVideoPlayerPlusController> _controllers =
      LinkedHashMap<String, CachedVideoPlayerPlusController>();
  final Map<String, Future<CachedVideoPlayerPlusController>> _pending =
      <String, Future<CachedVideoPlayerPlusController>>{};

  /// Keep a tiny rolling cache. TikTok-style playback works best with a small
  /// current/previous/next buffer instead of holding many full decoders open.
  final int maxControllers = 3;

  Future<CachedVideoPlayerPlusController> _createController(String url) async {
    log("CREATE CONTROLLER -> $url");

    final controller =
        CachedVideoPlayerPlusController.networkUrl(Uri.parse(url));
    await controller.initialize();
    await controller.setLooping(true);

    _controllers[url] = controller;
    _maintainLimit();
    return controller;
  }

  /// Get an existing controller or warm a new one.
  Future<CachedVideoPlayerPlusController> getController(String url) async {
    final existing = _controllers.remove(url);
    if (existing != null) {
      _controllers[url] = existing;
      return existing;
    }

    final pending = _pending[url];
    if (pending != null) {
      return pending;
    }

    final future = _createController(url);
    _pending[url] = future;

    try {
      return await future;
    } finally {
      _pending.remove(url);
    }
  }

  Future<void> preload(String url) async {
    final controller = await getController(url);
    if (controller.value.isPlaying) {
      await controller.pause();
    }
  }

  Future<void> preloadMany(Iterable<String> urls) async {
    for (final url in urls) {
      if (url.trim().isEmpty) continue;
      await preload(url);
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

  CachedVideoPlayerPlusController? getExisting(String url) {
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
    _pending.clear();
  }
}
