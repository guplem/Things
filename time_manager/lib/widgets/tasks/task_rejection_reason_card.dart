import 'package:flutter/material.dart';
import 'package:time_manager/theme/custom_theme.dart';
import 'package:time_manager/widgets/card_custom.dart';
import 'package:time_manager/widgets/elevated_button_custom.dart';
import 'package:time_manager/widgets/outlined_button_custom.dart';

class TaskRejectionReasonCard extends StatelessWidget {
  Image image;
  String buttonText, explanation;
  VoidCallback onButtonPressed;

  TaskRejectionReasonCard({
    Key? key,
    required this.image,
    required this.buttonText,
    required this.explanation,
    required this.onButtonPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CardCustom(
        outerPadding:
            EdgeInsets.fromLTRB(CustomTheme.standardHorizontalPadding.left / 2, 0, CustomTheme.standardHorizontalPadding.right / 2, CustomTheme.standardSeparation / 2),
        //padding: EdgeInsets.all(0),
        child: SizedBox(
          width: MediaQuery.of(context).size.width / 3.5,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Padding(
                padding: CustomTheme.standardHorizontalPadding.copyWith(bottom: CustomTheme.standardSeparation / 2),
                child: Image(image: image.image),
              ),
              Text(
                explanation,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: CustomTheme.standardSeparation / 2.5),
              OutlinedButtonCustom(onPressed: () => onButtonPressed(), child: Text(buttonText), distanceFromTextToEdge: 12,),
            ],
          ),
        ));
  }
}
