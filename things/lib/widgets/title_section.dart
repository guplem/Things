import 'package:flutter/material.dart';
import 'package:things/poy/theme/custom_theme.dart';

class TitleSection extends StatelessWidget {
  final String text;
  final bool padded;

  const TitleSection(
    this.text, {
    this.padded = true,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (!padded) {
      return getText(context);
    }

    return Padding(
      padding: CustomTheme.paddingHorizontal,
      child: Padding(
        padding: CustomTheme.paddingVertical,
        child: getText(context),
      ),
    );
  }

  getText(context) {
    return Text(text, style: Theme.of(context).textTheme.headline5);
  }
}
