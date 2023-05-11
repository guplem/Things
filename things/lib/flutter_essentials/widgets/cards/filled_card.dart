import "package:flutter/material.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/theme/theme.dart";

// WaitingForUpdate: Once this issue is completed, delete this class. https://github.com/flutter/flutter/issues/119401
class FilledCard extends StatelessWidget {
  const FilledCard({Key? key, required this.child, this.onTap, this.padding}) : super(key: key);

  final Widget? child;
  final void Function()? onTap;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      onTap: onTap,
      padding: padding,
      color: ThemeCustom.colorScheme(context).surfaceVariant, // Alternatively it could be changed to secondaryContainer, it looks better IMO
      textColor: Colors.red, // Alternatively it could be changed to onSecondaryContainer, it looks better IMO
      // textColor: ThemeCustom.colorScheme(context).onSurfaceVariant, // Alternatively it could be changed to onSecondaryContainer, it looks better IMO
      elevation: 0,
      child: child,
    );
  }
}
