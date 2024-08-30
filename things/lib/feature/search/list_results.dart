import "package:flutter/material.dart";
import "package:things/feature/auth/logged_user_service.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/feature/thing/thing_preview.dart";
import "package:things/flutter_essentials/library.dart";

class ListResults extends StatelessWidget {
  const ListResults({super.key, required this.things});

  final List<String> things;

  @override
  Widget build(BuildContext context) {
    return SmartPaddingCenterColumn(
      child: ValueListenableBuilder<Set<ThingFS>>(
          valueListenable: LoggedUserService().thingsNotifier,
          builder: (BuildContext context, Set<ThingFS> thingsData, Widget? child) {
            // Only get the things that are in the list
            List<ThingFS> filteredThings = thingsData.where((element) => things.contains(element.id)).toList();
            // Sort them like they are in the widget parameter "things"
            List<ThingFS> sortedThings = things.map((e) => filteredThings.firstWhere((element) => element.id == e)).toList();

            Debug.logWarning(sortedThings.length != things.length, "Some things from the search results were not found in the logged user list of things. Found: ${sortedThings.length}, Expected: ${things.length}");

            return ListView.builder(
              itemCount: sortedThings.length,
              itemBuilder: (BuildContext context, int index) {
                return ThingPreview(thing: sortedThings[index], key: ValueKey(sortedThings[index].id), lightweight: true);
              },
            );
          }),
    );
  }
}
