import "package:flutter/material.dart";
import "package:things/theme/app_icons.dart";

final WidgetStateProperty<Icon?> switchThumbIcon = WidgetStateProperty.resolveWith<Icon?>((states) {
  if (states.contains(WidgetState.selected)) {
    return const Icon(AppIcons.check);
  }
  return const Icon(AppIcons.close);
});
