import "package:flutter/material.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/theme/theme.dart";

class TitleOfCard extends StatelessWidget {
  final String title;

  // TODO: require color or set the default color. Normalize card and title colors
  const TitleOfCard({required this.title, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, style: ThemeCustom.textTheme(context).headlineSmall),
        const Gap.vertical(),
      ],
    );
  }
}
