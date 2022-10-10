import 'package:flutter/material.dart';
import 'package:things/poy/theme/custom_theme.dart';

class CenterColumnDynamicPadding extends StatelessWidget {
  var child;
  int elevation;

  CenterColumnDynamicPadding({this.elevation = 0,Key? key, this.child}) : super(key: key);

  @override
  Widget build(BuildContext context) {

    bool isVertical = MediaQuery.of(context).orientation == Orientation.portrait;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isVertical ? CustomTheme.spaceHorizontal * 0.8 : (MediaQuery.of(context).size.width-MediaQuery.of(context).size.height)/1.7 + CustomTheme.spaceHorizontal*elevation),
      child: child,
    );
  }
}
