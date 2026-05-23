import 'package:showit/data/models/comment_model.dart';
import '../services/comment_service.dart';

class CommentRepository {
  final CommentService service;

  CommentRepository(this.service);

  Future<CommentModel> getPostDetail(int postId) async {
    final data = await service.getPostDetail(postId);
    return CommentModel.fromJson(data);
  }

  Future<void> postComment(int postId, String comment) async {
    await service.postComment(postId, comment);
  }
}
