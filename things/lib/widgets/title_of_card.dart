import 'package:flutter/material.dart';
import 'package:things/poy/theme/custom_theme.dart';

class TitleOfCard extends StatelessWidget {
  final String title;

  const TitleOfCard({required this.title, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: CustomTheme.spaceVertical),
      ],
    );
  }
}
