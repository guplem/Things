import "package:flutter/material.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/theme/theme_custom.dart";

class TitleOfCard extends StatelessWidget {
  final String title;
  final bool padding;

  const TitleOfCard({required this.title, Key? key, this.padding = true}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: padding ? ThemeCustom.paddingHorizontal*1.5 : EdgeInsets.zero,
          child: Text(title, style: ThemeCustom.textTheme(context).headlineSmall),
        ),
        const Gap.vertical(),
      ],
    );
  }
}
