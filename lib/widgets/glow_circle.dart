import 'package:flutter/material.dart';

class GlowCircle extends StatelessWidget {
  final double? top, left, right, bottom; 
  final Color color;
  final double size;

  const GlowCircle({
    super.key,
    this.top, 
    this.left, 
    this.right, 
    this.bottom, 
    this.size = 280,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top, 
      left: left, 
      right: right, 
      bottom: bottom, 
      child: Container(
        width: size, 
        height: size, 
        decoration: BoxDecoration(
          shape: BoxShape.circle, 
          gradient: RadialGradient(
            colors: [color, color.withAlpha(0)],
          ),
        ),
      ),
    );
  }
}
