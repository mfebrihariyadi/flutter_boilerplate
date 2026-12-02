import 'package:flutter/material.dart';

class Clipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    path.moveTo(0, size.height - 20);

    path.quadraticBezierTo(
      (size.width / 6) * 1,
      (size.height / 2) + 15,
      (size.width / 3) * 1,
      size.height - 30,
    );
    path.quadraticBezierTo(
      (size.width / 2) * 1,
      (size.height + 0),
      (size.width / 3) * 2,
      (size.height / 4) * 3,
    );
    path.quadraticBezierTo(
      (size.width / 6) * 5,
      (size.height / 2) - 20,
      size.width,
      size.height - 60,
    );

    path.lineTo(size.width, size.height - 60);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);

    path.close();

    return path;
  }

  @override
  bool shouldReclip(Clipper oldClipper) => false;
}
