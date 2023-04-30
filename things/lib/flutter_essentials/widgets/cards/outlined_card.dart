import 'package:flutter/material.dart';
import 'package:things/flutter_essentials/library.dart';
import 'package:things/theme/theme.dart';

// WaitingForUpdate: Once this issue is completed, delete this class. https://github.com/flutter/flutter/issues/119401
class OutlinedCard extends StatelessWidget {
  const OutlinedCard({Key? key, required this.child, this.onTap, this.padding, this.borderColor}) : super(key: key);

  final Widget? child;
  final void Function()? onTap;
  final EdgeInsets? padding;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return CardCustom(
      onTap: onTap,
      padding: padding,
      // color: ThemeCustom.colorScheme(context).surfaceVariant,
      borderSide: BorderSide(color: borderColor ?? ThemeCustom.colorScheme(context).outline),
      elevation: 0,
      child: child,
    );
  }
}
