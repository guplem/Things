import "package:flutter/material.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/theme/theme.dart";

class RejectionReasonCard extends StatelessWidget {
  final Image image;
  final String explanation, title;
  final VoidCallback? onButtonPressed;

  const RejectionReasonCard({
    Key? key,
    required this.image,
    this.explanation = "",
    required this.title,
    required this.onButtonPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      padding: EdgeInsets.zero,
      child: ListTile(
        horizontalTitleGap: ThemeCustom.spaceHorizontal,
        // Space between leading and title/subtitle
        minVerticalPadding: 0,
        // Space between title/subtitle and top/bottom edges
        minLeadingWidth: 0,
        // Minimum size of the leading widget
        contentPadding: ThemeCustom.paddingInnerCard,
        // Padding around the card ListTile
        title: Text(title),
        subtitle: explanation.isNullOrEmpty ? null : Text(explanation),
        enabled: onButtonPressed != null,
        onTap: () => onButtonPressed!(),
        leading: Image(image: image.image),
      ),
    );

    // return ElevatedCard(
    //     //padding: EdgeInsets.all(0),
    //     child: Padding(
    //   padding: CustomTheme.paddingInnerCard,
    //   // const EdgeInsets.fromLTRB(CustomTheme.spaceHorizontal / 2, 0, CustomTheme.spaceHorizontal / 2, CustomTheme.spaceVertical / 2),
    //   child: SizedBox(
    //     width: MediaQuery.of(context).size.width / 3.5,
    //     child: Column(
    //       crossAxisAlignment: CrossAxisAlignment.center,
    //       children: [
    //         Padding(
    //           padding: CustomTheme.paddingHorizontal.copyWith(bottom: CustomTheme.spaceVertical / 2),
    //           child: Image(image: image.image),
    //         ),
    //         Text(
    //           title,
    //           textAlign: TextAlign.center,
    //         ),
    //         const SizedBox(height: CustomTheme.spaceVertical / 2.5),
    //         OutlinedButton(onPressed: () => onButtonPressed(), child: Text(explanation)),
    //       ],
    //     ),
    //   ),
    // ));
  }
}
