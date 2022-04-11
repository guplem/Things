import 'package:flutter/material.dart';
import 'package:time_manager/theme/custom_theme.dart';
import 'package:time_manager/widgets/cards/card_custom.dart';

// NOT IN USE // TODO: Delete (?)
class CardPage extends StatelessWidget {
  var child;

  CardPage({Key? key, this.child}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
            padding: CustomTheme.standardHorizontalPadding,
          child: Padding(
            padding: const EdgeInsets.symmetric( vertical: 50),
            child: CardCustom(child: child),
          ),
        ),
      ),
    );
  }
}
