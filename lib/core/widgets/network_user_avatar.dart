import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:showit/core/widgets/app_image.dart';

import '../constants/network_image_cache.dart';

String _initialsFromName(String? name) {
  if (name == null) return '';
  final t = name.trim();
  if (t.isEmpty) return '';
  final parts = t.split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();
  if (parts.isEmpty) return '';
  if (parts.length >= 2) {
    final a = parts[0].isNotEmpty ? parts[0][0] : '';
    final b = parts[1].isNotEmpty ? parts[1][0] : '';
    return ('$a$b').toUpperCase();
  }
  final s = parts[0];
  if (s.length >= 2) {
    return s.substring(0, 2).toUpperCase();
  }
  return s.toUpperCase();
}

/// Initials from [displayName], or a single "?" so we never show a bare grey disk.
String _labelForAvatar(String? displayName) {
  final i = _initialsFromName(displayName);
  return i.isNotEmpty ? i : '?';
}

/// Letter fill: always light blue + blue text (same as profile when no image).
Widget _initialsTile({
  required double side,
  required String? displayName,
  required double fontSize,
}) {
  return Container(
    width: side,
    height: side,
    alignment: Alignment.center,
    color: NetworkUserAvatar.profileInitialsBackground,
    child: Text(
      _labelForAvatar(displayName),
      style: TextStyle(
        color: NetworkUserAvatar.profileInitialsForeground,
        fontSize: fontSize,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.4,
        height: 1.0,
      ),
      maxLines: 1,
    ),
  );
}

/// Uploaded photo only via [AppImage.safeNetworkUrl]; no grey placeholders —
/// use light-blue letter tile while loading / on error / when [imageUrl] is empty.
class NetworkUserAvatar extends StatelessWidget {
  const NetworkUserAvatar({
    super.key,
    required this.imageUrl,
    required this.radius,
    this.displayName,
    this.onTap,
    this.useLargeCache = false,
  });

  final String? imageUrl;
  final String? displayName;
  final double radius;
  final VoidCallback? onTap;
  final bool useLargeCache;

  static const profileInitialsBackground = Color(0xFFEEF6FC);
  static const profileInitialsForeground = Color(0xFF6D8EB5);

  Widget _maybeTap(Widget child) {
    if (onTap != null) {
      return GestureDetector(onTap: onTap, child: child);
    }
    return child;
  }

  @override
  Widget build(BuildContext context) {
    final mem = useLargeCache
        ? NetworkImageCache.profileHeaderMem
        : NetworkImageCache.avatarMem;
    final diskW = useLargeCache
        ? NetworkImageCache.profileHeaderDisk
        : NetworkImageCache.avatarDisk;
    final diskH = diskW;
    final size = radius * 2;
    final fontSize = radius * 0.85;

    final safe = AppImage.safeNetworkUrl(imageUrl);
    if (safe == null) {
      return _maybeTap(
        CircleAvatar(
          radius: radius,
          backgroundColor: profileInitialsBackground,
          child: Text(
            _labelForAvatar(displayName),
            style: TextStyle(
              color: profileInitialsForeground,
              fontSize: fontSize,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.4,
              height: 1.0,
            ),
            maxLines: 1,
          ),
        ),
      );
    }

    return _maybeTap(
      CircleAvatar(
        radius: radius,
        backgroundColor: profileInitialsBackground,
        child: ClipOval(
          child: CachedNetworkImage(
            imageUrl: safe,
            width: size,
            height: size,
            fit: BoxFit.cover,
            memCacheWidth: mem,
            memCacheHeight: mem,
            maxWidthDiskCache: diskW,
            maxHeightDiskCache: diskH,
            placeholder: (_, __) => _initialsTile(
              side: size,
              displayName: displayName,
              fontSize: fontSize,
            ),
            errorWidget: (_, __, ___) => _initialsTile(
              side: size,
              displayName: displayName,
              fontSize: fontSize,
            ),
            fadeInDuration: const Duration(milliseconds: 150),
            fadeOutDuration: const Duration(milliseconds: 0),
          ),
        ),
      ),
    );
  }
}
