import 'package:showit/core/network/api_client.dart';

class CommentService {
  final ApiClient apiClient;

  CommentService(this.apiClient);

  /// GET post detail + comments
  Future getPostDetail(int postId) async {
    final response = await apiClient.get("works/$postId");
    return response.data;
  }

  /// POST comment
  Future<Map<String, dynamic>> postComment(int postId, String comment) async {
    final response = await apiClient.post(
      "works/$postId/comment",
      data: {
        "comment": comment,
      },
    );

    return Map<String, dynamic>.from(response.data);
  }

  /// POST reply
  Future<Map<String, dynamic>> postReply(int commentId, String reply) async {
    final response = await apiClient.post(
      "comments/$commentId/reply",
      data: {
        "reply": reply,
      },
    );

    return Map<String, dynamic>.from(response.data);
  }
}
