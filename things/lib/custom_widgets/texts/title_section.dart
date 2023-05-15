import "package:flutter/material.dart";
import "package:things/theme/theme_custom.dart";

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
      padding: ThemeCustom.paddingHorizontal,
      child: Padding(
        padding: ThemeCustom.paddingVertical,
        child: getText(context),
      ),
    );
  }

  Text getText(BuildContext context) {
    return Text(text, style: ThemeCustom.textTheme(context).headlineSmall);
  }
}
