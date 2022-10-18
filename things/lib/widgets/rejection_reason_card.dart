import 'package:flutter/material.dart';
import 'package:things/poy/theme/custom_theme.dart';

class RejectionReasonCard extends StatelessWidget {
  Image image;
  String buttonText, explanation;
  VoidCallback onButtonPressed;

  RejectionReasonCard({
    Key? key,
    required this.image,
    required this.buttonText,
    required this.explanation,
    required this.onButtonPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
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
                  explanation,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: CustomTheme.spaceVertical / 2.5),
                OutlinedButton(onPressed: () => onButtonPressed(), child: Text(buttonText)),
              ],
            ),
          ),
        ));
  }
}
