import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:showit/core/utils/media_source_validator.dart';
import 'package:cached_video_player_plus/cached_video_player_plus.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'dart:async';

import 'video_manager.dart';

/// Feed video: **dispose** when scrolled away so ExoPlayer buffers are freed (avoids OOM).
/// Enhanced with automatic memory cleanup when playback is disabled for extended periods.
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
  int _loadGeneration = 0;
  DateTime? _lastProgressUi;
  double _lastVisibleFraction = 0.0;
  bool _wasPlayingBeforeOverlay = false;

  /// Timer to dispose video when paused for extended duration
  Timer? _pauseDisposeTimer;
  static const Duration _pauseDisposeDelay = Duration(seconds: 3);

  static const double _playThreshold = 0.55;

  /// Below this, native ExoPlayer is disposed (frees ~tens of MB per video).
  static const double _releaseThreshold = 0.01;

  void _throttledVideoListener() {
    if (!mounted || _controller == null) return;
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

  /// Cancel the pause dispose timer
  void _cancelPauseDisposeTimer() {
    _pauseDisposeTimer?.cancel();
    _pauseDisposeTimer = null;
  }

  /// Start timer to dispose video if it stays paused
  void _startPauseDisposeTimer() {
    _cancelPauseDisposeTimer();
    _pauseDisposeTimer = Timer(_pauseDisposeDelay, () {
      // Only dispose if still paused and not playback enabled
      if (!widget.isPlaybackEnabled &&
          _controller != null &&
          !_controller!.value.isPlaying &&
          mounted) {
        _releasePlayer();
      }
    });
  }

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

    final c = await VideoControllerManager.instance.getController(url);
    try {
      if (!mounted || gen != _loadGeneration || widget.videoUrl != url) {
        return;
      }

      await c.setVolume(_isMuted ? 0.0 : 1.0);
      c.addListener(_throttledVideoListener);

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
      }
      _cancelPauseDisposeTimer();
    } catch (_) {
      await VideoControllerManager.instance.pause(url);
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
      unawaited(VideoControllerManager.instance.pause(widget.videoUrl));
    }
    if (notify && mounted) setState(() {});
  }

  void _onVisibilityChanged(VisibilityInfo info) {
    _lastVisibleFraction = info.visibleFraction;

    if (!widget.isPlaybackEnabled) {
      final c = _controller;
      if (c != null && c.value.isInitialized && c.value.isPlaying) {
        c.pause();
        if (mounted) {
          setState(() {
            _isPlaying = false;
            _showPlaybackControl = false;
          });
        }
        // Start timer to dispose after extended pause
        _startPauseDisposeTimer();
      }
      return;
    }

    _cancelPauseDisposeTimer();
    final f = info.visibleFraction;

    if (f >= _playThreshold) {
      if (_controller != null && 
          VideoControllerManager.instance.getExisting(widget.videoUrl) != _controller) {
        // Controller was evicted and disposed by the manager's rolling cache
        _releasePlayer(notify: false);
      }

      if (_controller == null && !_initializing) {
        _startPlayback();
      } else if (_controller != null &&
          _controller!.value.isInitialized &&
          !_controller!.value.isPlaying) {
        _controller!.play();
        if (mounted) {
          setState(() {
            _isPlaying = true;
            _showPlaybackControl = false;
          });
        }
      }
    } else if (f < _releaseThreshold) {
      if (mounted) {
        setState(() {
          _showPlaybackControl = false;
        });
      }
      _releasePlayer();
    } else {
      _controller?.pause();
      if (mounted) {
        setState(() {
          _isPlaying = false;
          _showPlaybackControl = false;
        });
      }
    }
  }

  void _togglePlayPause() {
    final c = _controller;
    if (c == null) return;
    if (VideoControllerManager.instance.getExisting(widget.videoUrl) != c) {
      _releasePlayer(notify: false);
      _startPlayback();
      return;
    }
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
  }

  void _toggleMute() {
    final c = _controller;
    if (c == null) return;
    if (VideoControllerManager.instance.getExisting(widget.videoUrl) != c) {
      _releasePlayer(notify: false);
      return;
    }
    if (!c.value.isInitialized) return;
    setState(() {
      _isMuted = !_isMuted;
      c.setVolume(_isMuted ? 0.0 : 1.0);
    });
  }

  @override
  void didUpdateWidget(covariant VideoWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoUrl != widget.videoUrl) {
      _releasePlayer();
      return;
    }
    if (oldWidget.isPlaybackEnabled == widget.isPlaybackEnabled) {
      return;
    }
    final c = _controller;
    if (c == null || !c.value.isInitialized) {
      return;
    }
    if (!widget.isPlaybackEnabled) {
      _wasPlayingBeforeOverlay = c.value.isPlaying;
      c.pause();
      if (mounted) {
        setState(() {
          _isPlaying = false;
          _showPlaybackControl = false;
        });
      }
      // Start timer to dispose after extended pause
      _startPauseDisposeTimer();
    } else {
      _cancelPauseDisposeTimer();
      if (_wasPlayingBeforeOverlay && _lastVisibleFraction >= _playThreshold) {
        c.play();
        if (mounted) {
          setState(() {
            _isPlaying = true;
            _showPlaybackControl = false;
          });
        }
      }
      _wasPlayingBeforeOverlay = false;
    }
  }

  @override
  void dispose() {
    _cancelPauseDisposeTimer();
    _releasePlayer(notify: false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stackChild = _isInitialized && _controller != null
        ? Stack(
            children: [
              if (widget.useContainFit)
                Positioned.fill(
                  child: ColoredBox(
                    color: Colors.black,
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: _controller!.value.aspectRatio,
                        child: CachedVideoPlayerPlus(_controller!),
                      ),
                    ),
                  ),
                )
              else if (widget.useCoverFit)
                Positioned.fill(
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
                )
              else
                Center(
                  child: AspectRatio(
                    aspectRatio: _controller!.value.aspectRatio,
                    child: CachedVideoPlayerPlus(_controller!),
                  ),
                ),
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
                      child: const Icon(
                        Icons.play_arrow,
                        color: Colors.white,
                        size: 32,
                      ),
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
              if (_controller!.value.isInitialized)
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
                      widthFactor:
                          _controller!.value.duration.inMilliseconds == 0
                          ? 0.0
                          : (_controller!.value.position.inMilliseconds /
                                    _controller!.value.duration.inMilliseconds)
                                .clamp(0.0, 1.0),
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
          )
        : _hasLoadError
        ? const Center(
            child: Icon(
              Icons.play_circle_fill,
              color: Colors.white70,
              size: 42,
            ),
          )
        : Stack(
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

    return VisibilityDetector(
      key: Key(widget.videoUrl),
      onVisibilityChanged: _onVisibilityChanged,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onVideoTap ?? _togglePlayPause,
        child: widget.useNaturalHeight
            ? (_isInitialized && _controller != null)
                  ? ColoredBox(
                      color: Colors.black,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final width = constraints.maxWidth.isFinite
                              ? constraints.maxWidth
                              : MediaQuery.sizeOf(context).width;
                          final aspect = _controller!.value.aspectRatio;
                          final safeAspect = aspect > 0 ? aspect : (16 / 9);
                          final targetHeight = width / safeAspect;
                          return AnimatedSize(
                            duration: const Duration(milliseconds: 280),
                            curve: Curves.easeOutCubic,
                            alignment: Alignment.topCenter,
                            child: SizedBox(
                              width: double.infinity,
                              height: targetHeight,
                              child: stackChild,
                            ),
                          );
                        },
                      ),
                    )
                  : SizedBox(
                      width: double.infinity,
                      height: widget.fixedHeight,
                      child: _hasLoadError
                          ? const Center(
                              child: Icon(
                                Icons.play_circle_fill,
                                color: Colors.white70,
                                size: 42,
                              ),
                            )
                          : Stack(
                              fit: StackFit.expand,
                              children: [
                                if (widget.previewImageUrl != null)
                                  CachedNetworkImage(
                                    imageUrl: widget.previewImageUrl!,
                                    fit: BoxFit.cover,
                                    placeholder: (_, __) =>
                                        Container(color: Colors.black26),
                                    errorWidget: (_, __, ___) =>
                                        Container(color: Colors.black26),
                                  )
                                else
                                  Container(color: Colors.black26),
                                Container(
                                  color: Colors.black.withValues(alpha: 0.24),
                                ),
                              ],
                            ),
                    )
            : Container(
                height: widget.fixedHeight,
                color: Colors.black,
                child: stackChild,
              ),
      ),
    );
  }
}
