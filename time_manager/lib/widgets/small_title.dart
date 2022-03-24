import 'package:flutter/material.dart';

import '../models/ModelProvider.dart';

class SmallTitle extends StatelessWidget {
  const SmallTitle(this.text, {Key? key}) : super(key: key);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(text, style: Theme.of(context).textTheme.headline4);
  }
}
