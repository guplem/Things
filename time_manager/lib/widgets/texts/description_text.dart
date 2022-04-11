import 'package:flutter/material.dart';
import 'package:time_manager/models/ModelProvider.dart';

class DescriptionText extends StatelessWidget {
  const DescriptionText(this.text, {
    Key? key,
  }) : super(key: key);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.subtitle1,
    );
  }
}
