import "package:flutter/material.dart";
import "package:things/theme/theme_custom.dart";

class ThingPropertyChip extends StatelessWidget {
  const ThingPropertyChip({required this.icon, required this.text, this.tooltip, this.color, super.key});

  final IconData icon;
  final String text;
  final String? tooltip;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return RawChip(
      tapEnabled: false,
      tooltip: tooltip,
      avatar: Icon(icon, color: ThemeCustom.colorScheme(context).onSecondaryContainer),
      label: Text(text),
      onSelected: (_) {},
      backgroundColor: color ?? Theme.of(context).colorScheme.secondaryContainer,
      side: const BorderSide(color: Colors.transparent),
    );
  }
}
