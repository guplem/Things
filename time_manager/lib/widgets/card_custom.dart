import 'package:flutter/material.dart';

class CardCustom extends StatelessWidget {
  Widget? child;

  CardCustom({Key? key, this.child}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(
          color: Color(0xFF887AA6).withAlpha(25),
          spreadRadius: 0,
          blurRadius: 40,
          offset: Offset(0, 4), // changes position of shadow
        )],
      ),
      child: child,
    );
  }
}
