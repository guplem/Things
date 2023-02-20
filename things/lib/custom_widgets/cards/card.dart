import 'package:flutter/material.dart';
import 'package:things/theme/custom_theme.dart';

class CardCustom extends StatelessWidget {
  const CardCustom({Key? key, required this.child, this.onTap, this.padding, this.color, this.elevation, this.borderSide}) : super(key: key);

  final Widget? child;
  final void Function()? onTap;
  final EdgeInsets? padding;
  final Color? color;
  final double? elevation;
  final BorderSide? borderSide;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color,
      elevation: elevation,
      shape: RoundedRectangleBorder(borderRadius: CustomTheme.borderRadiusStandard, side: borderSide ?? BorderSide.none),
      child: InkWell(
        onTap: onTap,
        borderRadius: CustomTheme.borderRadiusStandard,
        child: Padding(
          padding: padding ?? CustomTheme.paddingInnerCard,
          child: child,
        ),
      ),
    );
  }
}
