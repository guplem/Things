import "package:flutter/material.dart";

final WidgetStateProperty<Icon?> switchThumbIcon = WidgetStateProperty.resolveWith<Icon?>((states) {
  if (states.contains(WidgetState.selected)) {
    return const Icon(Icons.check);
  }
  return const Icon(Icons.close);
});
