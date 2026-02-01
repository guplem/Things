import "package:flutter/material.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/theme/theme_custom.dart";

// Using this instead of the Card.outlined because that one does not have simple support for onTap and is not so easily customizable
class OutlinedCard extends StatelessWidget {
  const OutlinedCard({super.key, required this.child, this.onTap, this.onLongPress, this.padding, this.borderColor});

  final Widget? child;
  final void Function()? onTap;
  final void Function()? onLongPress;
  final EdgeInsets? padding;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      onTap: onTap,
      onLongPress: onLongPress,
      padding: padding,
      borderSide: BorderSide(color: borderColor ?? ThemeCustom.colorScheme(context).outline),
      elevation: 0,
      // textColor: ThemeCustom.colorScheme(context).onSomething, // Should it be defined? The card uses the default card color with the 0 elevation, so I do not know what color it should be used for the text
      child: child,
    );
  }
}
