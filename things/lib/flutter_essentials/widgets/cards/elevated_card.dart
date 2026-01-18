import "package:flutter/material.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/theme/theme_custom.dart";

// Using this instead of the Card.elevated because that one does not have simple support for onTap and is not so easily customizable
class ElevatedCard extends StatelessWidget {
  const ElevatedCard({super.key, required this.child, this.onTap, this.padding});

  final Widget? child;
  final void Function()? onTap;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      onTap: onTap,
      padding: padding,
      color: ThemeCustom.colorScheme(context).surface,
      textColor: ThemeCustom.colorScheme(context).onSurface,
      elevation: 1,
      child: child,
    );
  }
}
