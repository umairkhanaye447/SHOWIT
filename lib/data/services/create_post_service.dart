import 'package:dio/dio.dart';
import '../../core/network/api_client.dart';

class CreatePostService {

  final ApiClient apiClient;

  CreatePostService(this.apiClient);

  Future<Response> createPost(FormData data) async {

    final response = await apiClient.post(
      "/works",
      data: data,
    );

    return response;
  }
}
