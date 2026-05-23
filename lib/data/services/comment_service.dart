import 'package:showit/core/network/api_client.dart';

class CommentService {
  final ApiClient apiClient;

  CommentService(this.apiClient);

  /// GET post detail + comments
  Future getPostDetail(int postId) async {
    final response = await apiClient.get("/works/$postId");
    return response.data;
  }

  /// POST comment
  Future postComment(int postId, String comment) async {
    final response = await apiClient.post(
      "/works/$postId/comment",
      data: {
        "comment": comment,
      },
    );

    return response.data;
  }
}
