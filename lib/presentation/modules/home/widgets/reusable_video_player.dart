import 'package:flutter/material.dart';

class ReusableVideoPlayer extends StatelessWidget {
  const ReusableVideoPlayer({
    super.key,
    required this.videoUrl,
    this.isActive = false,
    this.shouldInitialize = true,
  });

  final String videoUrl;
  final bool isActive;
  final bool shouldInitialize;

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
