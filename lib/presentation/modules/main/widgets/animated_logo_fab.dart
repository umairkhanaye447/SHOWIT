import 'package:flutter/material.dart';
import 'package:showit/core/widgets/app_image.dart';

class AnimatedLogoFab extends StatefulWidget {
  const AnimatedLogoFab({
    super.key,
    required this.size,
    this.onTap,
    this.onDoubleTap,
  });

  final double size;
  final VoidCallback? onTap;
  final VoidCallback? onDoubleTap;

  @override
  State<AnimatedLogoFab> createState() => _AnimatedLogoFabState();
}

class _AnimatedLogoFabState extends State<AnimatedLogoFab>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 2))
          ..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onDoubleTap: widget.onDoubleTap,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          width: widget.size,
          height: widget.size,
          padding: const EdgeInsets.all(8),
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                offset: Offset(0, 0),
                blurRadius: 8,
                color: Colors.grey,
              )
            ],
          ),
          child: const AppImage(
            path: "assets/images/logo.png",
            height: 10,
            width: 10,
          ),
        ),
      ),
    );
  }
}
