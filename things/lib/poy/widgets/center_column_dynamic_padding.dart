import 'package:flutter/material.dart';

class CenterColumnDynamicPadding extends StatelessWidget {
  var child;

  CenterColumnDynamicPadding({Key? key, this.child}) : super(key: key);

  @override
  Widget build(BuildContext context) {

    bool isVertical = MediaQuery.of(context).orientation == Orientation.portrait;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isVertical ? 0 : (MediaQuery.of(context).size.width-MediaQuery.of(context).size.height)/1.7),
      child: child,
    );
  }
}
