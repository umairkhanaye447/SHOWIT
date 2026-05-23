import 'package:flutter/cupertino.dart';

class LiquidClipper extends CustomClipper<Path> {
  final double progress;
  final double offset;

  LiquidClipper(this.progress, {this.offset = 0});

  @override
  Path getClip(Size size) {
    Path path = Path();

    double rise = size.height * (1 - progress);
    double waveHeight = 40;

    path.lineTo(0, rise);

    path.quadraticBezierTo(
      size.width * 0.25,
      rise - waveHeight + offset,
      size.width * 0.5,
      rise,
    );

    path.quadraticBezierTo(
      size.width * 0.75,
      rise + waveHeight - offset,
      size.width,
      rise,
    );

    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => true;
}
