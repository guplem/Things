import "package:flutter/material.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/feature/thing/thing_preview.dart";
import "package:things/flutter_essentials/library.dart";

class ListResults extends StatelessWidget {
  const ListResults({super.key, required this.things});

  final List<ThingFS> things;

  @override
  Widget build(BuildContext context) {
    return SmartPaddingCenterColumn(
      child: ListView.builder(
        itemCount: things.length,
        itemBuilder: (BuildContext context, int index) {
          return ThingPreview(
            thingId: things[index].id!,
            key: ValueKey(things[index].id),
            lightweight: true,
          );
        },
      ),
    );
  }
}
