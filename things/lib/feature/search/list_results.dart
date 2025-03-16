import "package:flutter/material.dart";
import "package:things/feature/thing/thing_preview.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";

class ListResults extends StatelessWidget {
  const ListResults({super.key, required this.things});

  final List<String> things;

  @override
  Widget build(BuildContext context) {
    return SmartPaddingCenterColumn(
      child: PerformanceList<String>(
        items: things,
        shrinkWrap: true, // Enable shrink wrap for nested scrolling
        itemIdExtractor: (thingId) => thingId, // The item itself is already the ID
        emptyWidget: Center(child: Text(localizedText(context).noResultsFound)),
        itemBuilder: (context, thingId, _) {
          return ThingPreview(
            thingId: thingId,
            key: ValueKey(thingId),
            lightweight: true,
          );
        },
      ),
    );
  }
}
