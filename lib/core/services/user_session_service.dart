import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class UserSessionService {
  UserSessionService._();

  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static const String _userIdKey = 'user_id';

  static String pushesCountKey(int userId) => 'pushes_count_$userId';

  static Future<int?> readCurrentUserId() async {
    final value = await _storage.read(key: _userIdKey);
    return int.tryParse(value ?? '');
  }

  static Future<String?> readCurrentUserToken() async {
    return _storage.read(key: 'token');
  }

  static Future<void> savePushesCountForUser(int userId, int count) async {
    await _storage.write(
      key: pushesCountKey(userId),
      value: count.toString(),
    );
  }

  static Future<int> readPushesCountForUser(int userId) async {
    final value = await _storage.read(key: pushesCountKey(userId));
    return int.tryParse(value ?? '') ?? 0;
  }

  static Future<int> readCurrentUserPushesCount() async {
    final userId = await readCurrentUserId();
    if (userId == null) return 0;
    return readPushesCountForUser(userId);
  }

  static Future<int> adjustCurrentUserPushesCount(int delta) async {
    final userId = await readCurrentUserId();
    if (userId == null) return 0;

    final current = await readPushesCountForUser(userId);
    final updated = (current + delta).clamp(0, 1 << 31);
    await savePushesCountForUser(userId, updated);
    return updated;
  }
}
