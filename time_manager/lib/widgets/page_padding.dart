import 'package:flutter/material.dart';

class PagePadding extends StatelessWidget {

  Widget? child;

  PagePadding({Key? key, this.child}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: child,
      ),
    );
  }
}
