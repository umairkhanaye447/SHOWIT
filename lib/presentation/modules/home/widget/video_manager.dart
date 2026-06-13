import 'dart:async';
import 'dart:collection';
import 'dart:developer';

import 'package:cached_video_player_plus/cached_video_player_plus.dart';

import 'i_video_controller_manager.dart';

/// Concrete LRU-based video controller pool.
///
/// Implements [IVideoControllerManager] so widgets depend on the interface,
/// not this concrete singleton (Dependency Inversion Principle).
///
/// Key safety guarantees:
///  - Evicted controllers are tracked in [_evicted] so VideoWidget can detect
///    stale references before calling `.value` on a disposed controller.
///  - At most [maxControllers] ExoPlayer instances exist at any time (OOM guard).
///  - Concurrent preloads are bounded to [_maxConcurrentPreloads].
class VideoControllerManager implements IVideoControllerManager {
  VideoControllerManager._();

  static final VideoControllerManager instance = VideoControllerManager._();

  // ── Pool ──────────────────────────────────────────────────────────────────
  final LinkedHashMap<String, CachedVideoPlayerPlusController> _controllers =
      LinkedHashMap<String, CachedVideoPlayerPlusController>();

  /// URLs whose controllers have been evicted and disposed.
  /// VideoWidget checks this set to detect stale local references.
  final Set<String> _evicted = <String>{};

  /// In-flight initialization futures (deduplication).
  final Map<String, Future<CachedVideoPlayerPlusController>> _pending =
      <String, Future<CachedVideoPlayerPlusController>>{};

  // ── Limits ────────────────────────────────────────────────────────────────
  /// Maximum live ExoPlayer instances. 4 is safe for mid-range devices.
  static const int maxControllers = 4;

  /// Maximum simultaneous preload network operations.
  static const int _maxConcurrentPreloads = 3;

  // ── Internal ──────────────────────────────────────────────────────────────
  Future<CachedVideoPlayerPlusController> _createController(String url) async {
    log('VideoManager: CREATE $url');
    final controller =
        CachedVideoPlayerPlusController.networkUrl(Uri.parse(url));
    await controller.initialize();
    await controller.setLooping(true);
    _evicted.remove(url); // No longer evicted now that it's recreated.
    _controllers[url] = controller;
    _maintainLimit();
    return controller;
  }

  // ── IVideoControllerManager ───────────────────────────────────────────────

  @override
  Future<CachedVideoPlayerPlusController> getController(String url) async {
    // LRU: remove and re-insert to mark as most-recently used.
    final existing = _controllers.remove(url);
    if (existing != null) {
      _controllers[url] = existing;
      return existing;
    }

    // Deduplicate simultaneous requests for the same URL.
    final pending = _pending[url];
    if (pending != null) return pending;

    final future = _createController(url);
    _pending[url] = future;
    try {
      return await future;
    } finally {
      _pending.remove(url);
    }
  }

  @override
  Future<void> preload(String url) async {
    // Skip if already cached.
    if (_controllers.containsKey(url)) return;
    // Skip if a pending init is already running.
    if (_pending.containsKey(url)) return;

    try {
      final controller = await getController(url);
      if (controller.value.isPlaying) {
        await controller.pause();
      }
    } catch (e) {
      log('VideoManager: preload failed for $url — $e');
    }
  }

  @override
  Future<void> preloadMany(Iterable<String> urls) async {
    final pending = <Future<void>>[];
    var active = 0;
    final completer = Completer<void>();

    final urlList = urls.where((u) => u.trim().isNotEmpty).toList();
    if (urlList.isEmpty) return;

    var completed = 0;
    final total = urlList.length;

    void tryLaunchNext(int startIndex) {
      for (var i = startIndex; i < total && active < _maxConcurrentPreloads; i++) {
        active++;
        pending.add(
          preload(urlList[i]).then((_) {
            active--;
            completed++;
            if (completed == total) completer.complete();
            if (!completer.isCompleted) tryLaunchNext(i + 1);
          }).catchError((_) {
            active--;
            completed++;
            if (completed == total) completer.complete();
            if (!completer.isCompleted) tryLaunchNext(i + 1);
          }),
        );
      }
      if (total == 0 && !completer.isCompleted) completer.complete();
    }

    tryLaunchNext(0);
    if (!completer.isCompleted) await completer.future;
  }

  @override
  Future<void> playOnly(String url) async {
    for (final entry in _controllers.entries) {
      final isTarget = entry.key == url;
      final c = entry.value;
      if (!c.value.isInitialized) continue;
      if (isTarget) {
        await c.play();
      } else if (c.value.isPlaying) {
        await c.pause();
      }
    }
  }

  @override
  Future<void> pause(String url) async {
    final c = _controllers[url];
    if (c == null || !c.value.isInitialized) return;
    if (c.value.isPlaying) await c.pause();
  }

  @override
  CachedVideoPlayerPlusController? getExisting(String url) =>
      _controllers[url];

  /// Returns `true` if [url] has been evicted from the pool.
  /// VideoWidget uses this to detect stale controller references.
  bool isEvicted(String url) => _evicted.contains(url);

  @override
  void pauseAll() {
    for (final c in _controllers.values) {
      c.pause();
    }
  }

  @override
  void disposeAll() {
    for (final entry in _controllers.entries) {
      _evicted.add(entry.key);
      entry.value.dispose();
    }
    _controllers.clear();
    _pending.clear();
    _evicted.clear();
  }

  // ── Private ───────────────────────────────────────────────────────────────
  void _maintainLimit() {
    while (_controllers.length > maxControllers) {
      // Prefer evicting a non-playing controller first (LRU order).
      final victimKey = _controllers.keys.firstWhere(
        (key) => !(_controllers[key]?.value.isPlaying ?? false),
        orElse: () => _controllers.keys.first,
      );
      log('VideoManager: EVICT $victimKey');
      _evicted.add(victimKey);
      _controllers[victimKey]?.dispose();
      _controllers.remove(victimKey);
    }
  }
}
