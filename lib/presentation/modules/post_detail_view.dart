import 'package:flutter/material.dart';
import 'package:get/get.dart';

class PostDetailView extends StatelessWidget {

  const PostDetailView({super.key});

  @override
  Widget build(BuildContext context) {

    final postId = Get.arguments;

    return Scaffold(

      appBar: AppBar(
        title: const Text("Post"),
      ),

      body: Center(
        child: Text(
          "Post ID: $postId",
          style: const TextStyle(fontSize: 20),
        ),
      ),

    );
  }
}
