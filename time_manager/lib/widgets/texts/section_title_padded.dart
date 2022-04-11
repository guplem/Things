import 'package:flutter/material.dart';
import 'package:time_manager/theme/custom_theme.dart';
import 'package:time_manager/widgets/texts/section_title.dart';

class SectionTitlePadded extends StatelessWidget {
  final String text;

  const SectionTitlePadded(this.text, {
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: CustomTheme.standardHorizontalPadding,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: CustomTheme.standardSeparation),
        child: SectionTitle(text),
      ),
    );
  }
}
