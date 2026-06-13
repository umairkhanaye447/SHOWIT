import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:showit/core/utils/media_source_validator.dart';
import 'package:cached_video_player_plus/cached_video_player_plus.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'dart:async';

import 'video_manager.dart';

/// Feed video widget with TikTok-style lifecycle management.
///
/// Safety guarantees:
///  - [_pauseDisposeDelay] is intentionally 8 seconds to survive tab-switch
///    animations without black-screen flicker.
///  - Before any `.value` access, we check [_isControllerStale] to detect
///    controllers evicted by [VideoControllerManager] to avoid use-after-dispose.
///  - [VisibilityDetector] key includes the widget identity so that two posts
///    sharing the same URL get independent visibility tracking.
class VideoWidget extends StatefulWidget {
  final String videoUrl;

  /// When `false` (e.g. another route is open on top), pauses and ignores visibility.
  final bool isPlaybackEnabled;
  final bool useCoverFit;
  final bool useContainFit;
  final bool useNaturalHeight;
  final double fixedHeight;
  final String? previewImageUrl;
  final VoidCallback? onVideoTap;

  const VideoWidget({
    super.key,
    required this.videoUrl,
    this.isPlaybackEnabled = true,
    this.useCoverFit = false,
    this.useContainFit = false,
    this.useNaturalHeight = false,
    this.fixedHeight = 300,
    this.previewImageUrl,
    this.onVideoTap,
  });

  @override
  State<VideoWidget> createState() => _VideoWidgetState();
}

class _VideoWidgetState extends State<VideoWidget> {
  CachedVideoPlayerPlusController? _controller;
  bool _initializing = false;
  bool _isInitialized = false;
  bool _hasLoadError = false;
  bool _isPlaying = false;
  bool _showPlaybackControl = false;
  bool _isMuted = false;

  /// Incremented each time we abandon a controller load (URL change, scroll-away).
  int _loadGeneration = 0;

  DateTime? _lastProgressUi;
  double _lastVisibleFraction = 0.0;
  bool _wasPlayingBeforeOverlay = false;

  /// Timer to dispose video when paused for an extended period.
  /// Set to 8s so rapid tab-switch animations (~300ms) do NOT trigger it.
  Timer? _pauseDisposeTimer;
  static const Duration _pauseDisposeDelay = Duration(seconds: 8);

  static const double _playThreshold = 0.55;

  /// Below this fraction the native ExoPlayer is released (frees ~tens of MB).
  static const double _releaseThreshold = 0.01;

  // ── Stale-controller detection ─────────────────────────────────────────
  /// Returns true if our local _controller reference has been evicted and
  /// disposed by the VideoControllerManager's LRU eviction logic.
  /// This prevents use-after-dispose crashes.
  bool get _isControllerStale {
    if (_controller == null) return false;
    final existing = VideoControllerManager.instance.getExisting(widget.videoUrl);
    // If manager no longer holds our exact instance, it was evicted.
    return existing != _controller ||
        VideoControllerManager.instance.isEvicted(widget.videoUrl);
  }

  // ── Listener ──────────────────────────────────────────────────────────────
  void _throttledVideoListener() {
    if (!mounted || _controller == null) return;
    // Guard: don't touch a disposed controller.
    if (_isControllerStale) {
      _releasePlayer();
      return;
    }
    final now = DateTime.now();
    if (_lastProgressUi != null &&
        now.difference(_lastProgressUi!) < const Duration(milliseconds: 350)) {
      return;
    }
    _lastProgressUi = now;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  // ── Dispose timer ─────────────────────────────────────────────────────────
  void _cancelPauseDisposeTimer() {
    _pauseDisposeTimer?.cancel();
    _pauseDisposeTimer = null;
  }

  void _startPauseDisposeTimer() {
    _cancelPauseDisposeTimer();
    _pauseDisposeTimer = Timer(_pauseDisposeDelay, () {
      if (!widget.isPlaybackEnabled &&
          _controller != null &&
          !_isControllerStale &&
          mounted) {
        try {
          if (!_controller!.value.isPlaying) {
            _releasePlayer();
          }
        } catch (_) {
          _releasePlayer();
        }
      }
    });
  }

  // ── Playback control ──────────────────────────────────────────────────────
  Future<void> _startPlayback() async {
    if (_controller != null || _initializing) return;
    final normalized = normalizeHttpMediaUrl(widget.videoUrl);
    if (!isLikelyVideoUrl(normalized)) {
      if (mounted) {
        setState(() {
          _hasLoadError = true;
          _isInitialized = false;
          _initializing = false;
        });
      }
      return;
    }
    _initializing = true;
    _hasLoadError = false;
    final gen = _loadGeneration;
    final url = normalized!;

    try {
      final c = await VideoControllerManager.instance.getController(url);

      if (!mounted || gen != _loadGeneration) return;

      await c.setVolume(_isMuted ? 0.0 : 1.0);
      c.addListener(_throttledVideoListener);

      if (mounted && gen == _loadGeneration) {
        setState(() {
          _controller = c;
          _isInitialized = true;
          _initializing = false;
          _showPlaybackControl = false;
        });

        await c.play();
        if (mounted && gen == _loadGeneration) {
          setState(() {
            _isPlaying = true;
            _showPlaybackControl = false;
          });
          _cancelPauseDisposeTimer();
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _initializing = false;
          _isInitialized = false;
          _hasLoadError = true;
          _showPlaybackControl = false;
        });
      }
    }
  }

  void _releasePlayer({bool notify = true}) {
    _loadGeneration++;
    _lastProgressUi = null;
    _initializing = false;
    _cancelPauseDisposeTimer();

    final c = _controller;
    _controller = null;
    _isInitialized = false;
    _hasLoadError = false;
    _isPlaying = false;
    _showPlaybackControl = false;

    if (c != null) {
      c.removeListener(_throttledVideoListener);
      // Only pause via manager if the controller hasn't been evicted already.
      if (!VideoControllerManager.instance.isEvicted(widget.videoUrl)) {
        unawaited(VideoControllerManager.instance.pause(widget.videoUrl));
      }
    }
    if (notify && mounted) setState(() {});
  }

  // ── Visibility ────────────────────────────────────────────────────────────
  void _onVisibilityChanged(VisibilityInfo info) {
    _lastVisibleFraction = info.visibleFraction;

    if (!widget.isPlaybackEnabled) {
      final c = _controller;
      if (c != null && !_isControllerStale) {
        try {
          if (c.value.isInitialized && c.value.isPlaying) {
            c.pause();
            if (mounted) setState(() { _isPlaying = false; _showPlaybackControl = false; });
            _startPauseDisposeTimer();
          }
        } catch (_) {
          _releasePlayer();
        }
      }
      return;
    }

    _cancelPauseDisposeTimer();
    final f = info.visibleFraction;

    if (f >= _playThreshold) {
      // Detect eviction before trying to play.
      if (_controller != null && _isControllerStale) {
        _releasePlayer(notify: false);
      }

      if (_controller == null && !_initializing) {
        _startPlayback();
      } else if (_controller != null && !_isControllerStale) {
        try {
          if (_controller!.value.isInitialized && !_controller!.value.isPlaying) {
            _controller!.play();
            if (mounted) setState(() { _isPlaying = true; _showPlaybackControl = false; });
          }
        } catch (_) {
          _releasePlayer();
        }
      }
    } else if (f < _releaseThreshold) {
      if (mounted) setState(() { _showPlaybackControl = false; });
      _releasePlayer();
    } else {
      if (_controller != null && !_isControllerStale) {
        try {
          _controller?.pause();
          if (mounted) setState(() { _isPlaying = false; _showPlaybackControl = false; });
        } catch (_) {
          _releasePlayer();
        }
      }
    }
  }

  // ── Toggle play/pause ─────────────────────────────────────────────────────
  void _togglePlayPause() {
    final c = _controller;
    if (c == null) return;
    if (_isControllerStale) {
      _releasePlayer(notify: false);
      _startPlayback();
      return;
    }
    try {
      if (!c.value.isInitialized) return;
      setState(() {
        if (c.value.isPlaying) {
          c.pause();
          _isPlaying = false;
          _showPlaybackControl = true;
          _startPauseDisposeTimer();
        } else {
          c.play();
          _isPlaying = true;
          _showPlaybackControl = false;
          _cancelPauseDisposeTimer();
        }
      });
    } catch (_) {
      _releasePlayer();
    }
  }

  void _toggleMute() {
    final c = _controller;
    if (c == null || _isControllerStale) return;
    try {
      if (!c.value.isInitialized) return;
      setState(() {
        _isMuted = !_isMuted;
        c.setVolume(_isMuted ? 0.0 : 1.0);
      });
    } catch (_) {
      // Ignore volume errors.
    }
  }

  // ── Widget lifecycle ──────────────────────────────────────────────────────
  @override
  void didUpdateWidget(covariant VideoWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoUrl != widget.videoUrl) {
      _releasePlayer();
      return;
    }
    if (oldWidget.isPlaybackEnabled == widget.isPlaybackEnabled) return;

    final c = _controller;
    if (c == null || _isControllerStale) return;

    try {
      if (!c.value.isInitialized) return;
      if (!widget.isPlaybackEnabled) {
        _wasPlayingBeforeOverlay = c.value.isPlaying;
        c.pause();
        if (mounted) setState(() { _isPlaying = false; _showPlaybackControl = false; });
        _startPauseDisposeTimer();
      } else {
        _cancelPauseDisposeTimer();
        if (_wasPlayingBeforeOverlay && _lastVisibleFraction >= _playThreshold) {
          c.play();
          if (mounted) setState(() { _isPlaying = true; _showPlaybackControl = false; });
        }
        _wasPlayingBeforeOverlay = false;
      }
    } catch (_) {
      _releasePlayer();
    }
  }

  @override
  void dispose() {
    _cancelPauseDisposeTimer();
    _releasePlayer(notify: false);
    super.dispose();
  }

  // ── Build ─────────────────────────────────────────────────────────────────
  Widget _buildVideoSurface() {
    if (_controller == null || !_isInitialized) {
      return _buildPlaceholder();
    }
    // Safety: if controller is stale, show placeholder to avoid crash.
    if (_isControllerStale) return _buildPlaceholder();

    try {
      final aspectRatio = _controller!.value.aspectRatio;
      final safeAspect = aspectRatio > 0 ? aspectRatio : 16 / 9;

      Widget player;
      if (widget.useContainFit) {
        player = Positioned.fill(
          child: ColoredBox(
            color: Colors.black,
            child: Center(
              child: AspectRatio(
                aspectRatio: safeAspect,
                child: CachedVideoPlayerPlus(_controller!),
              ),
            ),
          ),
        );
      } else if (widget.useCoverFit) {
        player = Positioned.fill(
          child: ClipRect(
            child: FittedBox(
              fit: BoxFit.cover,
              alignment: Alignment.center,
              child: SizedBox(
                width: _controller!.value.size.width,
                height: _controller!.value.size.height,
                child: CachedVideoPlayerPlus(_controller!),
              ),
            ),
          ),
        );
      } else {
        player = Center(
          child: AspectRatio(
            aspectRatio: safeAspect,
            child: CachedVideoPlayerPlus(_controller!),
          ),
        );
      }

      final duration = _controller!.value.duration.inMilliseconds;
      final position = _controller!.value.position.inMilliseconds;

      return Stack(
        children: [
          player,
          if (_showPlaybackControl && !_isPlaying)
            Center(
              child: GestureDetector(
                onTap: _togglePlayPause,
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.black45,
                    shape: BoxShape.circle,
                  ),
                  padding: const EdgeInsets.all(12),
                  child: const Icon(Icons.play_arrow, color: Colors.white, size: 32),
                ),
              ),
            ),
          Positioned(
            bottom: 10,
            right: 10,
            child: GestureDetector(
              onTap: _toggleMute,
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.black45,
                  shape: BoxShape.circle,
                ),
                padding: const EdgeInsets.all(8),
                child: Icon(
                  _isMuted ? Icons.volume_off : Icons.volume_up,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: duration == 0
                    ? 0.0
                    : (position / duration).clamp(0.0, 1.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.redAccent,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    } catch (_) {
      // If anything fails when rendering (e.g. disposed controller), show placeholder.
      return _buildPlaceholder();
    }
  }

  Widget _buildPlaceholder() {
    if (_hasLoadError) {
      return const Center(
        child: Icon(Icons.play_circle_fill, color: Colors.white70, size: 42),
      );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        if (widget.previewImageUrl != null)
          CachedNetworkImage(
            imageUrl: widget.previewImageUrl!,
            fit: BoxFit.cover,
            placeholder: (_, __) => Container(color: Colors.black12),
            errorWidget: (_, __, ___) => Container(color: Colors.black12),
          )
        else
          Container(color: Colors.black12),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // Use a compound key so two posts with the same URL get separate
    // VisibilityDetector tracking (prevents key collision crash).
    final visKey = ValueKey('vd_${widget.videoUrl}_${widget.hashCode}');

    return VisibilityDetector(
      key: visKey,
      onVisibilityChanged: _onVisibilityChanged,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onVideoTap ?? _togglePlayPause,
        child: widget.useNaturalHeight
            ? (_isInitialized && _controller != null && !_isControllerStale)
                  ? ColoredBox(
                      color: Colors.black,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final width = constraints.maxWidth.isFinite
                              ? constraints.maxWidth
                              : MediaQuery.sizeOf(context).width;
                          double safeAspect;
                          try {
                            final ar = _controller!.value.aspectRatio;
                            safeAspect = ar > 0 ? ar : 16 / 9;
                          } catch (_) {
                            safeAspect = 16 / 9;
                          }
                          final targetHeight = width / safeAspect;
                          return AnimatedSize(
                            duration: const Duration(milliseconds: 280),
                            curve: Curves.easeOutCubic,
                            alignment: Alignment.topCenter,
                            child: SizedBox(
                              width: double.infinity,
                              height: targetHeight,
                              child: _buildVideoSurface(),
                            ),
                          );
                        },
                      ),
                    )
                  : SizedBox(
                      width: double.infinity,
                      height: widget.fixedHeight,
                      child: _buildPlaceholder(),
                    )
            : Container(
                height: widget.fixedHeight,
                color: Colors.black,
                child: _buildVideoSurface(),
              ),
      ),
    );
  }
}
