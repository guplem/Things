import "package:flutter/material.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/feature/thing/data/thing_repository.dart";
import "package:things/feature/thing/thing_preview.dart";
import "package:things/flutter_essentials/library.dart";

class ListResults extends StatelessWidget {
  const ListResults({super.key, required this.things});

  final List<ThingFS> things;

  @override
  Widget build(BuildContext context) {
    return SmartPaddingCenterColumn(
      child: ValueListenableBuilder<Set<ValueNotifier<ThingFS>>>(
        valueListenable: ThingRepository().dataNotifiers,
        builder: (BuildContext context, Set<ValueNotifier<ThingFS>> thingsData, Widget? child) {
          // Create a map for efficient lookup
          final Map<String?, ThingFS> thingsMap = {for (ValueNotifier<ThingFS> thing in thingsData) thing.value.id: thing.value};

          // Filter and sort, using the originally provided thing if not found in the logged user list of things
          List<ThingFS> sortedThings = things.map((thing) {
            return thingsMap[thing.id] ?? thing;
          }).toList();

          return ListView.builder(
            itemCount: sortedThings.length,
            itemBuilder: (BuildContext context, int index) {
              return ThingPreview(
                thing: sortedThings[index],
                key: ValueKey(sortedThings[index].id),
                lightweight: true,
              );
            },
          );
        },
      ),
    );
  }
}
