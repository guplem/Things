import 'package:flutter/material.dart';
import 'package:time_manager/widgets/card_custom.dart';

class CardPage extends StatelessWidget {
  var child;

  CardPage({Key? key, this.child}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 50),
          child: CardCustom(child: child),
        ),
      ),
    );
  }
}
