import "package:flutter/material.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/thing/thing_preview.dart";
import "package:things/flutter_essentials/library.dart";

class ListResults extends StatelessWidget {
  const ListResults({Key? key, required this.things}) : super(key: key);
  final List<ThingFS> things;

  @override
  Widget build(BuildContext context) {
    return SmartPaddingCenterColumn(
      child: ListView.builder(
        itemCount: things.length,
        itemBuilder: (BuildContext context, int index) {
          // return ThingPreview(thing: things[index], key: ValueKey(things[index].id));
          return CustomCard(child: Text(things[index].nameFormatted));
        },
      ),
    );
  }
}
