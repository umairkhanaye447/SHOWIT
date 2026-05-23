import 'package:showit/core/network/api_client.dart';
import 'package:showit/core/network/api_endpoints.dart';

class AuthService {

  final ApiClient apiClient;

  AuthService(this.apiClient);

  /// LOGIN
  Future<dynamic> login(
      String email,
      String password,
      ) async {

    final response = await apiClient.post(
      ApiEndpoints.login,
      data: {
        "email": email,
        "password": password,
      },
    );

    return response.data;
  }

  /// REGISTER

  Future<dynamic> register(
      String name,
      String email,
      String password,
      String confirmPassword,
      List<String> interests,
      ) async {

    final response = await apiClient.post(
      ApiEndpoints.register,
      data: {
        "name": name,
        "email": email,
        "password": password,
        "password_confirmation": confirmPassword,
        "interests": interests,
      },
    );

    return response.data;
  }

  Future<dynamic> logout() async {

    final response = await apiClient.post(
      ApiEndpoints.logout,
    );

    return response.data;

  }


}
