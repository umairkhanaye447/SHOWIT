import 'package:showit/data/models/comment_model.dart';
import '../services/comment_service.dart';

class CommentRepository {
  final CommentService service;

  CommentRepository(this.service);

  Future<CommentModel> getPostDetail(int postId) async {
    final data = await service.getPostDetail(postId);
    return CommentModel.fromJson(data);
  }

  Future<CommentSubmissionResponse> postComment(
    int postId,
    String comment,
  ) async {
    final data = await service.postComment(postId, comment);
    return CommentSubmissionResponse.fromJson(data);
  }

  Future<ReplySubmissionResponse> postReply(
    int commentId,
    String reply,
  ) async {
    final data = await service.postReply(commentId, reply);
    return ReplySubmissionResponse.fromJson(data);
  }
}
