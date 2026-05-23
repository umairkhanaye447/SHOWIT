import 'package:showit/core/network/api_client.dart';

class ProfileService {
  final ApiClient apiClient;

  ProfileService(this.apiClient);

  /// GET other user profile
  Future getOtherUserProfile(int userId) async {
    final response = await apiClient.get(
      "/users/$userId/profile",
    );

    return response.data;
  }
}
