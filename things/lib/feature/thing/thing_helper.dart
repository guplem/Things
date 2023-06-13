import "package:flutter/material.dart";
import "package:things/theme/theme_custom.dart";

Widget thingPropertyChip(BuildContext context, {required IconData icon, required String text, String? tooltip}) {
  return RawChip(
    tapEnabled: false,
    tooltip: tooltip,
    avatar: Icon(icon, color: ThemeCustom.colorScheme(context).onSecondaryContainer),
    label: Text(text),
    onSelected: (_) {},
    backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
    side: const BorderSide(color: Colors.transparent),
  );
}
