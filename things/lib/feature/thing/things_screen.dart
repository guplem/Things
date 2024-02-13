import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/dependency/model/dependency_fs.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/thing/thing_preview.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/prioritization_algorithm.dart";
import "package:uuid/uuid.dart";

@RoutePage()
class ThingsScreen extends StatefulWidget {
  final Duration? durationMin, durationMax;
  final double? importanceMin, importanceMax;
  final bool includeIfCompletedForNow, includeIfCanNotBeDoneRightNow;

  const ThingsScreen({Key? key, this.durationMin, this.durationMax, this.importanceMin, this.importanceMax, this.includeIfCompletedForNow = true, this.includeIfCanNotBeDoneRightNow = true}) : super(key: key);

  @override
  State<ThingsScreen> createState() => _ThingsScreenState();
}

class _ThingsScreenState extends State<ThingsScreen> {
  @override
  Widget build(BuildContext context) {
    List<ThingFS> thingsToDisplay = getThingsToDisplay();

    return Builder(builder: (context) {
      return ScaffoldCustom.scrollable(
        pageTitle: localizedText(context).thing(2),
        appBar: AppBar(title: Text("${localizedText(context).thing(2)} (${thingsToDisplay.length})"), actions: [
          IconButton(
            onPressed: () => setState(() {
              thingsToDisplay = getThingsToDisplay();
            }),
            icon: const Icon(Icons.refresh_rounded),
            tooltip: localizedText(context).refresh,
          )
        ]),
        bodyBuilder: (BuildContext context, ScrollController scrollController) {
          return ListView.builder(
            itemCount: thingsToDisplay.length,
            itemBuilder: (BuildContext context, int index) {
              return SmartPaddingCenterColumn(
                child: ThingPreview(
                  key: ValueKey(thingsToDisplay[index].id ?? const Uuid().v4()),
                  thing: thingsToDisplay[index],
                  bidirectionalDependencies: LoggedUserProvider.instance.dependencies
                      .where((element) => DependencyFS.isThingRequired(element, thingsToDisplay[index].asRef()) || DependencyFS.isThingDependent(element, thingsToDisplay[index].asRef()))
                      .toSet(),
                ),
              );
            },
          );
        },
      );
    });
  }

  List<ThingFS> getThingsToDisplay() {
    List<ThingFS> filtered = LoggedUserProvider.instance.things.where((thing) {
      // Remove deleted and completed Things
      if (thing.deletionDate != null) return false;
      if (widget.includeIfCompletedForNow == false && thing.temporallyOrFullyFinished()) return false;
      // Remove those without a value in the filtered property
      //if (widget.durationMin != null && thing.durationMin == null) return false;
      //if (widget.durationMax != null && thing.durationMax == null) return false;
      // Filter duration
      if (widget.durationMin != null && thing.durationMin < widget.durationMin!) return false;
      if (widget.durationMax != null && thing.durationMax > widget.durationMax!) return false;
      // Filter importance
      if (widget.importanceMin != null && thing.importance < widget.importanceMin!) return false;
      if (widget.importanceMax != null && thing.importance > widget.importanceMax!) return false;
      if (widget.importanceMax != null && thing.importance > widget.importanceMax!) return false;
      // All OK
      return true;
    }).toList();

    if (widget.includeIfCanNotBeDoneRightNow == false) {
      filtered = PrioritizationAlgorithm.getThingsToDo(includeOnlyThoseThatCanBeDoneAtGivenDate: true, thingsToFilter: filtered.toSet()).toList();
    }

    // Sort here
    // ...

    return filtered;
  }
}
