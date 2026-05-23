import 'package:flutter/material.dart';

class AppImage extends StatelessWidget {
  final String path;
  final double? height;
  final double? width;
  final BoxFit fit;

  const AppImage({
    super.key,
    required this.path,
    this.height,
    this.width,
    this.fit = BoxFit.cover,
  });

  static ImageProvider provider(String path) {
    if (path.startsWith('http')) {
      return NetworkImage(path);
    } else {
      return AssetImage(path);
    }
  }

  /// Guards against bad remote URLs that can crash/throw in image decoders.
  static String? safeNetworkUrl(String? url) {
    if (url == null) return null;
    final trimmed = url.trim();
    if (trimmed.isEmpty) return null;

    if (!(trimmed.startsWith('http://') || trimmed.startsWith('https://'))) {
      return null;
    }

    final lower = trimmed.toLowerCase();
    if (lower.endsWith('.svg') ||
        lower.endsWith('.avif') ||
        lower.endsWith('.heic') ||
        lower.endsWith('.heif')) {
      return null;
    }

    if (trimmed.contains('ui-avatars.com') &&
        !trimmed.contains('format=png')) {
      return '$trimmed&format=png';
    }

    return trimmed;
  }

  /// Avatar URL: uploaded [profilePhoto] when present and safe; otherwise the
  /// same **ui-avatars.com** default image the API usually sends when there is
  /// no custom photo (letters are **in the image**, from that URL).
  static String? effectiveAvatarImageUrl(
    String? profilePhoto, [
    String? displayName,
  ]) {
    final primary = safeNetworkUrl(profilePhoto);
    if (primary != null) return primary;
    final n = displayName?.trim();
    if (n == null || n.isEmpty) return null;
    return safeNetworkUrl(
      'https://ui-avatars.com/api/?name=${Uri.encodeComponent(n)}'
      '&size=256&background=random&format=png',
    );
  }

  static ImageProvider safeNetworkProviderOrAsset(
    String? url, {
    String fallbackAsset = 'assets/images/user_placeholder.png',
  }) {
    final safe = safeNetworkUrl(url);
    if (safe == null) return AssetImage(fallbackAsset);
    return NetworkImage(safe);
  }

  @override
  Widget build(BuildContext context) {
    return Image(
      image: provider(path),
      height: height,
      width: width,
      fit: fit,
    );
  }
}
