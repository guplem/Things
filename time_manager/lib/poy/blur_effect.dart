import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class BlurEffectWithDecorations extends StatelessWidget {
  double blur;
  double opacity;
  Widget child;
  double borderRadius;
  Color color;
  double borderOpacity;
  double borderWidth;

  BlurEffectWithDecorations(
      {Key? key,
      this.blur = 12,
      this.opacity = 0.15,
      required this.child,
      this.borderRadius = 20,
      this.color = Colors.white,
      this.borderOpacity = 0.2,
      this.borderWidth = 1.5})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BlurEffect(
        blur: blur,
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

class BlurEffect extends StatelessWidget {
  const BlurEffect({
    Key? key,
    this.blur = 12,
    required this.child,
  }) : super(key: key);

  final double blur;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(
        sigmaX: blur,
        sigmaY: blur,
      ),
      child: child,
    );
  }
}

class GlassMorphismCapsule extends StatelessWidget {
  GlassMorphismCapsule({Key? key, this.child}) : super(key: key);

  Widget? child;

  @override
  Widget build(BuildContext context) {
    return BlurEffectWithDecorations(
        //color: Color.fromRGBO(255, 215, 0, 1.0),
        child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.5),
      child: child,
    ));
  }
}
