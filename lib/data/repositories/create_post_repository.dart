import 'package:dio/dio.dart';
import '../services/create_post_service.dart';

class CreatePostRepository {

  final CreatePostService service;

  CreatePostRepository(this.service);

  Future<void> createPost(FormData data) async {

    await service.createPost(data);

  }
}
