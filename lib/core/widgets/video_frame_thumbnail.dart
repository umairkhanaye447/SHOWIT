import 'dart:async';
import 'dart:collection';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:video_thumbnail/video_thumbnail.dart';

/// A lightweight semaphore to bound the number of concurrent async operations.
class _Semaphore {
  _Semaphore(this._maxCount);

  final int _maxCount;
  int _currentCount = 0;
  final Queue<Completer<void>> _waitQueue = Queue();

  Future<void> acquire() async {
    if (_currentCount < _maxCount) {
      _currentCount++;
      return;
    }
    final completer = Completer<void>();
    _waitQueue.add(completer);
    await completer.future;
  }

  void release() {
    if (_waitQueue.isNotEmpty) {
      final next = _waitQueue.removeFirst();
      next.complete();
    } else {
      _currentCount--;
    }
  }
}

/// One JPEG frame from a remote or local video URL, for grid cards when the
/// API does not provide [thumbnail_url].
///
/// A global semaphore caps simultaneous frame-decode operations at 2 to
/// prevent OOM / ANR on devices with limited memory.
class VideoFrameThumbnail extends StatefulWidget {
  const VideoFrameThumbnail({
    super.key,
    required this.videoUrl,
    required this.loading,
    required this.error,
    this.maxWidth = 400,
    this.timeMs = 800,
    this.quality = 75,
  });

  final String videoUrl;
  final Widget loading;
  final Widget error;
  final int maxWidth;
  final int timeMs;
  final int quality;

  @override
  State<VideoFrameThumbnail> createState() => _VideoFrameThumbnailState();
}

/// LRU in-memory cache for decoded frames (max 100 entries).
class _ThumbnailCache {
  static final _cache = LinkedHashMap<String, Uint8List>();
  static const int _maxSize = 100;

  static Uint8List? get(String key) {
    if (_cache.containsKey(key)) {
      final value = _cache.remove(key)!;
      _cache[key] = value; // Move to end (most recently used).
      return value;
    }
    return null;
  }

  static void put(String key, Uint8List bytes) {
    _cache[key] = bytes;
    if (_cache.length > _maxSize) {
      _cache.remove(_cache.keys.first);
    }
  }
}

class _VideoFrameThumbnailState extends State<VideoFrameThumbnail> {
  /// Max 2 simultaneous video-frame decode operations across all instances.
  /// Prevents memory spikes and ANR when the grid contains many frame-less videos.
  static final _Semaphore _decodeSemaphore = _Semaphore(2);

  Uint8List? _bytes;
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant VideoFrameThumbnail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoUrl != widget.videoUrl ||
        oldWidget.maxWidth != widget.maxWidth) {
      setState(() {
        _bytes = null;
        _loading = true;
        _failed = false;
      });
      _load();
    }
  }

  Future<void> _load() async {
    final url = widget.videoUrl.trim();
    if (url.isEmpty ||
        !(url.startsWith('http://') || url.startsWith('https://'))) {
      if (mounted) setState(() { _loading = false; _failed = true; });
      return;
    }

    final cacheKey = '${url}_${widget.maxWidth}_${widget.timeMs}';
    final cached = _ThumbnailCache.get(cacheKey);
    if (cached != null) {
      if (mounted) setState(() { _bytes = cached; _loading = false; _failed = false; });
      return;
    }

    // Acquire semaphore slot — waits if 2 decodes are already in progress.
    await _decodeSemaphore.acquire();
    try {
      if (!mounted) return;
      final b = await VideoThumbnail.thumbnailData(
        video: url,
        imageFormat: ImageFormat.JPEG,
        maxWidth: widget.maxWidth,
        quality: widget.quality,
        timeMs: widget.timeMs,
      );
      if (!mounted) return;
      if (b != null && b.isNotEmpty) {
        _ThumbnailCache.put(cacheKey, b);
      }
      setState(() {
        _bytes = b;
        _loading = false;
        _failed = b == null || b.isEmpty;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() { _loading = false; _failed = true; });
    } finally {
      _decodeSemaphore.release();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return widget.loading;
    if (_failed || _bytes == null) return widget.error;
    return Image.memory(
      _bytes!,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      gaplessPlayback: true,
      filterQuality: FilterQuality.low,
    );
  }
}
