import "dart:convert";

import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:things/theme/app_icons.dart";
import "package:things/theme/theme_custom.dart";

/// A widget that displays raw data in a JSON-like format for debugging purposes.
/// This is useful for inspecting the actual data being passed to widgets.
class RawDataView extends StatelessWidget {
  const RawDataView({required this.data, this.title, super.key});

  /// The data to display. Should be a Map that can be serialized to JSON.
  final Map<String, dynamic> data;

  /// Optional title to display above the data.
  final String? title;

  @override
  Widget build(BuildContext context) {
    final String prettyJson = const JsonEncoder.withIndent("  ").convert(data);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                children: [
                  Icon(AppIcons.debug, color: ThemeCustom.colorScheme(context).primary),
                  const SizedBox(width: 8),
                  Text(
                    title!,
                    style: ThemeCustom.textTheme(
                      context,
                    ).titleLarge?.copyWith(color: ThemeCustom.colorScheme(context).primary, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(AppIcons.copy),
                    tooltip: "Copy to clipboard",
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: prettyJson));
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(const SnackBar(content: Text("Copied to clipboard"), duration: Duration(seconds: 2)));
                    },
                  ),
                ],
              ),
            ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: ThemeCustom.colorScheme(context).surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: ThemeCustom.colorScheme(context).outline.withValues(alpha: 0.5)),
            ),
            child: SelectableText(
              prettyJson,
              style: TextStyle(fontFamily: "monospace", fontSize: 12, color: ThemeCustom.colorScheme(context).onSurface),
            ),
          ),
        ],
      ),
    );
  }
}
