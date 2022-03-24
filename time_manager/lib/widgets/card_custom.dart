import 'package:flutter/material.dart';
import 'package:time_manager/theme/custom_theme.dart';

class CardCustom extends StatelessWidget {
  Widget? child;
  EdgeInsetsGeometry? padding;

  CardCustom({Key? key, this.child, this.padding}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      //padding: const EdgeInsets.only(bottom: 12.0),
      padding: EdgeInsets.fromLTRB(CustomTheme.standardHorizontalPadding.left, 0, CustomTheme.standardHorizontalPadding.right, CustomTheme.standardSeparation),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: CustomTheme.borderRadius,
          boxShadow: [BoxShadow(
            color: const Color(0xFF887AA6).withAlpha(25),
            spreadRadius: 0,
            blurRadius: 40,
            offset: const Offset(0, 4), // changes position of shadow
          )],
        ),
        child: Padding(
          padding: padding ?? EdgeInsets.fromLTRB(CustomTheme.standardHorizontalPadding.left, CustomTheme.standardSeparation, CustomTheme.standardHorizontalPadding.right, CustomTheme.standardSeparation),
          child: child,
        ),
      ),
    );
  }
}
