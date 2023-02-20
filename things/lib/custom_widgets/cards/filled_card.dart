import 'package:flutter/material.dart';
import 'package:things/custom_widgets/cards/card.dart';
import 'package:things/theme/custom_theme.dart';

// WaitingForUpdate: Once this issue is completed, delete this class. https://github.com/flutter/flutter/issues/119401
class FilledCard extends StatelessWidget {
  const FilledCard({Key? key, required this.child, this.onTap, this.padding}) : super(key: key);

  final Widget? child;
  final void Function()? onTap;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    return CardCustom(
      onTap: onTap,
      padding: padding,
      color: CustomTheme.colorScheme(context).surfaceVariant,
      elevation: 0,
      child: child,
    );
  }
}
