//
//
//
//
//
// import 'package:flutter/material.dart';
// import 'package:cached_network_image/cached_network_image.dart';
// import 'video_widget.dart';
//
// class MediaWidget extends StatelessWidget {
//   final String? fileUrl;
//   final String? mediaType;
//
//   const MediaWidget({
//     super.key,
//     this.fileUrl,
//     this.mediaType,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     if (fileUrl == null || fileUrl!.isEmpty) {
//       return const SizedBox();
//     }
//
//     /// VIDEO
//     if (mediaType == "video") {
//       return VideoWidget(videoUrl: fileUrl!);
//     }
//
//     /// IMAGE
//     return Container(
//       width: double.infinity,
//       height: 300,
//       color: Colors.black,
//       child: CachedNetworkImage(
//         imageUrl: fileUrl!,
//         fit: BoxFit.cover,
//         memCacheHeight: 400,
//         memCacheWidth: 400,
//         placeholder: (context, url) =>
//             Container(color: Colors.grey.shade300),
//         errorWidget: (_, __, ___) =>
//         const Icon(Icons.broken_image, color: Colors.white),
//       ),
//     );
//   }
// }
//
//

// latest one below
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:showit/core/constants/network_image_cache.dart';
import 'package:showit/core/utils/media_source_validator.dart';
import 'package:showit/core/widgets/video_frame_thumbnail.dart';
import 'video_widget.dart';

class MediaWidget extends StatelessWidget {
  final String? fileUrl;
  final String? mediaType;

  final bool showThumbnailOnly;
  final String? thumbnailUrl;

  final bool compactNetworkCache;

  /// When true, still images and video thumbnails expand to the parent
  /// (e.g. video/image masonry cells with fixed height).
  final bool forGrid;

  /// Passed to [VideoWidget] when showing full video (e.g. pause when a route covers the screen).
  final bool playbackEnabled;
  final bool useVideoCoverFit;
  final bool useVideoContainFit;
  final bool useNaturalVideoHeight;
  final bool useImageCoverFit;
  final bool useImageContainFit;
  final Alignment imageAlignment;
  final bool useNaturalImageHeight;
  final double fixedMediaHeight;

  const MediaWidget({
    super.key,
    this.fileUrl,
    this.mediaType,
    this.showThumbnailOnly = false,
    this.thumbnailUrl,
    this.compactNetworkCache = false,
    this.forGrid = false,
    this.playbackEnabled = true,
    this.useVideoCoverFit = false,
    this.useVideoContainFit = false,
    this.useNaturalVideoHeight = false,
    this.useImageCoverFit = false,
    this.useImageContainFit = false,
    this.imageAlignment = Alignment.center,
    this.useNaturalImageHeight = false,
    this.fixedMediaHeight = 300,
  });

  /// ---------- SAFE IMAGE HELPER ----------
  String? _safeImage(String? url) {
    if (url == null || url.isEmpty) return null;

    /// Fix ui-avatars svg issue
    if (url.contains('ui-avatars.com') && !url.contains('format=png')) {
      return "$url&format=png";
    }

    /// Block formats that frequently fail on some Android decoders.
    final lower = url.toLowerCase();
    if (lower.endsWith('.svg') ||
        lower.endsWith('.avif') ||
        lower.endsWith('.heic') ||
        lower.endsWith('.heif')) {
      return null;
    }

    return url;
  }

  @override
  Widget build(BuildContext context) {
    final isVideo =
        (mediaType ?? '').toLowerCase().contains('video') ||
        isLikelyVideoUrl(fileUrl);

    if (fileUrl == null || fileUrl!.isEmpty) {
      return const SizedBox();
    }

    /// ===============================
    /// VIDEO THUMBNAIL (grid/explore/video feed mode)
    /// ===============================
    if (isVideo && showThumbnailOnly) {
      final thumb = _safeImage(thumbnailUrl);
      const simpleThumbLoading = ColoredBox(
        color: Colors.black,
        child: Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.white54,
            ),
          ),
        ),
      );
      const largePlayStub = ColoredBox(
        color: Colors.black,
        child: Center(
          child: Icon(
            Icons.play_circle_fill,
            color: Colors.white,
            size: 40,
          ),
        ),
      );
      const playOverlay = Center(
        child: Icon(
          Icons.play_circle_fill,
          color: Colors.white,
          size: 40,
        ),
      );
      final memW = compactNetworkCache
          ? NetworkImageCache.gridMem
          : NetworkImageCache.feedMemW;
      final memH = compactNetworkCache
          ? NetworkImageCache.gridMem
          : NetworkImageCache.feedMemH;
      final diskW = compactNetworkCache
          ? NetworkImageCache.gridDisk
          : NetworkImageCache.feedDiskW;
      final diskH = compactNetworkCache
          ? NetworkImageCache.gridDisk
          : NetworkImageCache.feedDiskH;

      Widget frameFromVideo() => VideoFrameThumbnail(
            videoUrl: fileUrl!,
            maxWidth: memW,
            loading: simpleThumbLoading,
            error: largePlayStub,
      );

      if (thumb != null) {
        return Stack(
          fit: StackFit.expand,
          children: [
            CachedNetworkImage(
              imageUrl: thumb,
              fit: BoxFit.cover,
              // memCacheWidth: memW,
              // memCacheHeight: memH,
              // maxWidthDiskCache: diskW,
              // maxHeightDiskCache: diskH,
              placeholder: (_, __) => simpleThumbLoading,
              errorWidget: (_, __, ___) => frameFromVideo(),
            ),
            playOverlay,
          ],
        );
      }

      if (forGrid) {
        return SizedBox.expand(
          child: Stack(
            fit: StackFit.expand,
            children: [frameFromVideo(), playOverlay],
          ),
        );
      }
      return SizedBox(
        width: double.infinity,
        height: 300,
        child: Stack(
          fit: StackFit.expand,
          children: [frameFromVideo(), playOverlay],
        ),
      );
    }

    /// ===============================
    /// VIDEO (default behavior)
    /// ===============================
    if (isVideo) {
      return VideoWidget(
        videoUrl: fileUrl!,
        isPlaybackEnabled: playbackEnabled,
        useCoverFit: useVideoCoverFit,
        useContainFit: useVideoContainFit,
        useNaturalHeight: useNaturalVideoHeight,
        fixedHeight: fixedMediaHeight,
      );
    }

    /// ===============================
    /// IMAGE (SAFE LOAD)
    /// ===============================
    final safeUrl = _safeImage(fileUrl);

    if (safeUrl == null) {
      return const SizedBox(
        height: 300,
        child: Center(child: Icon(Icons.broken_image, color: Colors.white)),
      );
    }

    final memW = compactNetworkCache
        ? NetworkImageCache.gridMem
        : NetworkImageCache.feedMemW;
    final memH = compactNetworkCache
        ? NetworkImageCache.gridMem
        : NetworkImageCache.feedMemH;
    final diskW = compactNetworkCache
        ? NetworkImageCache.gridDisk
        : NetworkImageCache.feedDiskW;
    final diskH = compactNetworkCache
        ? NetworkImageCache.gridDisk
        : NetworkImageCache.feedDiskH;

    final image = CachedNetworkImage(
        imageUrl: safeUrl,
        fit: useImageContainFit ? BoxFit.contain : BoxFit.cover,
      alignment: imageAlignment,
      width: forGrid ? null : double.infinity,
      height: forGrid ? null : fixedMediaHeight,
        // memCacheWidth: memW,
        // memCacheHeight: memH,
        // maxWidthDiskCache: diskW,
        // maxHeightDiskCache: diskH,
        placeholder: (_, __) => Container(color: Colors.grey.shade300),
        errorWidget: (_, __, ___) =>
            const Icon(Icons.broken_image, color: Colors.white),
    );

    if (forGrid) {
      return SizedBox.expand(
        child: ColoredBox(
          color: Colors.black,
          child: image,
        ),
      );
    }

    if (useNaturalImageHeight) {
      return ColoredBox(
        color: Colors.black,
        child: CachedNetworkImage(
          imageUrl: safeUrl,
          fit: BoxFit.fitWidth,
          alignment: Alignment.topCenter,
          width: double.infinity,
          placeholder: (_, __) => SizedBox(
            height: 260,
            child: Container(color: Colors.grey.shade300),
          ),
          errorWidget: (_, __, ___) => const SizedBox(
            height: 260,
            child: Center(
              child: Icon(Icons.broken_image, color: Colors.white),
            ),
          ),
        ),
      );
    }

    if (useImageContainFit) {
      return Container(
        width: double.infinity,
        height: fixedMediaHeight,
        color: Colors.transparent,
        alignment: Alignment.center,
        child: image,
      );
    }

    if (useImageCoverFit) {
      return SizedBox(
        width: double.infinity,
        height: fixedMediaHeight,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ClipRect(child: image),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      height: fixedMediaHeight,
      color: Colors.black,
      child: image,
    );
  }
}
