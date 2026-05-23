bool isHttpMediaUrl(String? raw) {
  if (raw == null) return false;
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return false;
  final uri = Uri.tryParse(trimmed);
  if (uri == null) return false;
  return uri.scheme == 'http' || uri.scheme == 'https';
}

String? normalizeHttpMediaUrl(String? raw) {
  if (!isHttpMediaUrl(raw)) return null;
  return raw!.trim();
}

bool _hasExtension(String url, Set<String> exts) {
  final uri = Uri.tryParse(url);
  final path = (uri?.path ?? url).toLowerCase();
  for (final ext in exts) {
    if (path.endsWith('.$ext')) return true;
  }
  return false;
}

const Set<String> _videoExts = <String>{
  'mp4',
  'm4v',
  'mov',
  'webm',
  'mkv',
  'avi',
  '3gp',
  'm3u8',
  'mpd',
  'ts',
  'mpeg',
  'mpg',
};

const Set<String> _imageExts = <String>{
  'jpg',
  'jpeg',
  'png',
  'gif',
  'webp',
  'bmp',
  'heic',
  'heif',
  'avif',
  'svg',
};

bool isLikelyVideoUrl(String? rawUrl) {
  final url = normalizeHttpMediaUrl(rawUrl);
  if (url == null) return false;
  if (_hasExtension(url, _imageExts)) return false;
  if (_hasExtension(url, _videoExts)) return true;
  final lower = url.toLowerCase();
  if (lower.contains('/videos/')) return true;
  if (lower.contains('video=')) return true;
  if (lower.contains('mime=video')) return true;
  if (lower.contains('content_type=video')) return true;
  return false;
}

bool isPlayableVideoSource({String? mediaType, String? fileUrl}) {
  final t = (mediaType ?? '').toLowerCase();
  final url = normalizeHttpMediaUrl(fileUrl);
  if (url == null) return false;
  if (_hasExtension(url, _imageExts)) return false;
  if (!t.contains('video')) return false;
  return isLikelyVideoUrl(url);
}
