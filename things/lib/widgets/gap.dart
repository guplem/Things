import 'package:flutter/material.dart';
import 'package:things/theme/custom_theme.dart';

class Gap extends StatelessWidget {
  final double width;
  final double height;
  final Widget? child;

  const Gap.vertical({super.key, this.child})
      : width = 0,
        height = CustomTheme.spaceVertical;

  const Gap.verticalNewSection({super.key, this.child})
      : width = 0,
        height = CustomTheme.spaceVertical * 2;

  const Gap.horizontal({super.key, this.child})
      : width = CustomTheme.spaceVertical,
        height = 0;

  @override
  Widget build(BuildContext context) {
    return SizedBox(height: height, width: width, child: child);
  }
}
