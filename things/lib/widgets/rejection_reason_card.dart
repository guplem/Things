import 'package:flutter/material.dart';
import 'package:things/poy/extensions/string_extensions.dart';
import 'package:things/poy/theme/custom_theme.dart';

class RejectionReasonCard extends StatelessWidget {
  Image image;
  String explanation, title;
  VoidCallback onButtonPressed;

  RejectionReasonCard({
    Key? key,
    required this.image,
    this.explanation = "",
    required this.title,
    required this.onButtonPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        horizontalTitleGap: CustomTheme.spaceHorizontal,
        // Space between leading and title/subtitle
        minVerticalPadding: 0,
        // Space between title/subtitle and top/bottom edges
        minLeadingWidth: 0,
        // Minimum size of the leading widget
        contentPadding: CustomTheme.paddingInnerCard,
        // Padding around the card ListTile
        title: Text(title),
        subtitle: explanation.isNullOrEmpty ? null : Text(explanation),
        onTap: () => onButtonPressed(),
        leading: Image(image: image.image),
      ),
    );

    return Card(
        //padding: EdgeInsets.all(0),
        child: Padding(
      padding: CustomTheme.paddingInnerCard,
      // const EdgeInsets.fromLTRB(CustomTheme.spaceHorizontal / 2, 0, CustomTheme.spaceHorizontal / 2, CustomTheme.spaceVertical / 2),
      child: SizedBox(
        width: MediaQuery.of(context).size.width / 3.5,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Padding(
              padding: CustomTheme.paddingHorizontal.copyWith(bottom: CustomTheme.spaceVertical / 2),
              child: Image(image: image.image),
            ),
            Text(
              title,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: CustomTheme.spaceVertical / 2.5),
            OutlinedButton(onPressed: () => onButtonPressed(), child: Text(explanation)),
          ],
        ),
      ),
    ));
  }
}
