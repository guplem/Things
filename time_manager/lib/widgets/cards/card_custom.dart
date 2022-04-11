import 'package:flutter/material.dart';
import 'package:time_manager/theme/custom_theme.dart';

class CardCustom extends StatelessWidget {
  Widget? child;
  EdgeInsetsGeometry? innerPadding;
  EdgeInsetsGeometry? outerPadding;

  CardCustom({Key? key, this.child, this.innerPadding, this.outerPadding}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      //padding: const EdgeInsets.only(bottom: 12.0),
      padding: outerPadding ?? EdgeInsets.fromLTRB(CustomTheme.standardHorizontalPadding.left, CustomTheme.standardSeparation, CustomTheme.standardHorizontalPadding.right, 0),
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
          padding: innerPadding ?? EdgeInsets.fromLTRB(CustomTheme.standardHorizontalPadding.left, CustomTheme.standardSeparation, CustomTheme.standardHorizontalPadding.right, CustomTheme.standardSeparation),
          child: child,
        ),
      ),
    );
  }
}
