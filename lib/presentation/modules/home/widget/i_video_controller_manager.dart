import 'package:cached_video_player_plus/cached_video_player_plus.dart';

/// Abstract interface for the video controller pool.
///
/// Controllers (HomeController, VideoWidget) depend on THIS interface — not the
/// concrete VideoControllerManager singleton. Satisfies DIP + SRP.
abstract interface class IVideoControllerManager {
  /// Returns an initialized controller for [url], creating one if needed.
  Future<CachedVideoPlayerPlusController> getController(String url);

  /// Pre-warms a controller for [url] without starting playback.
  Future<void> preload(String url);

  /// Pre-warms multiple URLs concurrently (bounded concurrency).
  Future<void> preloadMany(Iterable<String> urls);

  /// Plays the controller for [url] and pauses all others.
  Future<void> playOnly(String url);

  /// Pauses the controller for [url] if it is playing.
  Future<void> pause(String url);

  /// Returns an already-created controller without side-effects, or null.
  CachedVideoPlayerPlusController? getExisting(String url);

  /// Pauses all managed controllers.
  void pauseAll();

  /// Disposes all managed controllers and clears the pool.
  void disposeAll();
}
