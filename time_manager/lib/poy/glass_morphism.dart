import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class GlassMorphism extends StatelessWidget {
  double blur;
  double opacity;
  Widget child;
  double borderRadius;
  Color color;
  double borderOpacity;
  double borderWidth;

  GlassMorphism({Key? key, this.blur = 12, this.opacity = 0.15, required this.child, this.borderRadius = 20, this.color = Colors.white, this.borderOpacity = 0.2, this.borderWidth = 1.5}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: blur,
          sigmaY: blur,
        ),
        child: Container(
          decoration: BoxDecoration(
              color: color.withOpacity(opacity),
              borderRadius: BorderRadius.all(Radius.circular(borderRadius)),
              border: Border.all(
                width: borderWidth,
                color: color.withOpacity(borderOpacity),
              )),
          child: child,
        ),
      ),
    );
  }
}
