/// Decode and on-disk bounds for [CachedNetworkImage] to cut RAM use and
/// reduce simultaneous large decodes / HTTPS downloads.
abstract final class NetworkImageCache {
  static const int avatarMem = 128;
  static const int avatarDisk = 256;

  /// Profile header (larger than feed row avatars)
  static const int profileHeaderMem = 180;
  static const int profileHeaderDisk = 360;

  static const int talentMemW = 280;
  static const int talentMemH = 360;
  static const int talentDiskW = 560;
  static const int talentDiskH = 720;

  /// Full-width home feed rows
  static const int feedMemW = 720;
  static const int feedMemH = 720;
  static const int feedDiskW = 960;
  static const int feedDiskH = 960;

  /// Grids (Explore, profile works)
  static const int gridMem = 400;
  static const int gridDisk = 800;
}
