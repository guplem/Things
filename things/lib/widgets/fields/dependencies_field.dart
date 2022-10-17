import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:things/models/dependency_fs.dart';
import 'package:things/models/thing_fs.dart';
import 'package:things/pages/thing_details_page.dart';
import 'package:things/poy/extensions/string_extensions.dart';
import 'package:things/poy/theme/custom_theme.dart';
import 'package:things/poy/utils/flutter_shortcuts.dart';
import 'package:things/poy/widgets/center_column_dynamic_padding.dart';
import 'package:things/poy/widgets/full_screen_glass_morphism_dialog.dart';
import 'package:things/widgets/selectors/things_selector.dart';
import 'package:things/widgets/title_of_card.dart';

enum DependencyManagement {
  // To add/remove things that *require* this thing (need this thing to be completed before)
  required,
  // To add/remove things that this thing *depends* upon (this thing needs other things to be completed before)
  dependents,
}

class DependenciesField extends StatelessWidget {
  DependenciesField({required this.originalDependencies, required this.fieldManages, required this.originalThing, required this.onUpdate, Key? key}) : super(key: key);

  Function(List<DependencyFS> finalSelectedUsers) onUpdate;
  final List<DependencyFS> originalDependencies;
  final ThingFS originalThing;
  final DependencyManagement fieldManages;

  @override
  Widget build(BuildContext context) {
    final List<DependencyFS> finalSelectedDependencies = originalDependencies.where((element) {
      // If the Widget is set up to manage things that require this thing, then we only need those dependencies where the thing is the dependent thing
      if (fieldManages == DependencyManagement.required) {
        return element.dependentId == originalThing.id;
        // If the Widget is set up to manage things that depend upon this thing, then we only need those dependencies where the thing is the required thing
      } else {
        return element.requiredId == originalThing.id;
      }
    }).toList();

    return Card(
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      color: Theme.of(context).colorScheme.surfaceVariant,
      child: Padding(
        padding: CustomTheme.paddingInnerCard,
        child: FutureBuilder<List<ThingFS>>(
            future: ThingFS.thingsFuture(
              thingsIDs: finalSelectedDependencies.map((dep) => fieldManages == DependencyManagement.required ? dep.requiredId : dep.dependentId).toList(),
              groupId: originalThing.groupId,
            ),
            builder: (context, snapshot) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (snapshot.connectionState != ConnectionState.done) const Text("Loading..."),
                  TitleOfCard(title: fieldManages == DependencyManagement.required ? "Required Things" : "Dependant Things"),
                  Row(children: [
                    Text(fieldManages == DependencyManagement.required ? "Add a requirement for this Thing" : "Set this Things as  a dependency for another Thing"),
                    IconButton(
                      onPressed: () => {
                        Navigator.of(context).push(FullScreenGlassMorphismDialog(
                          child: CenterColumnDynamicPadding(
                            elevation: 1,
                            child: ThingsSelector(
                              excludedFromSearch: [originalThing.id ?? ""],
                              alreadySelectedThings: snapshot.data ?? [],
                              onSave: (finalSelectedThings) {
                                onUpdate(finalSelectedThings.map((e) {
                                  return DependencyFS(
                                    dependentId: fieldManages == DependencyManagement.dependents ? e.id! : originalThing.id ?? "",
                                    dependentGroupId: e.groupId!,
                                    requiredId: fieldManages == DependencyManagement.dependents ? originalThing.id ?? "" : e.id!,
                                    requiredGroupId: originalThing.groupId!,
                                  );
                                }).toList());
                                FlutterShortcuts.pop(context);
                              },
                            ),
                          ),
                        ))
                      },
                      icon: const Icon(Icons.add_rounded),
                    )
                  ]),
                  ...finalSelectedDependencies.map((dependency) {
                    return DependencyThingCard(
                      dependency: dependency,
                      thingDisplayingDependency: originalThing,
                      onDelete: () => onUpdate(finalSelectedDependencies.where((element) => element != dependency).toList()),
                    );
                  }).toList(),
                ],
              );
            }),
      ),
    );
  }
}

class DependencyThingCard extends StatelessWidget {
  const DependencyThingCard({required this.onDelete, required this.thingDisplayingDependency, required this.dependency, Key? key}) : super(key: key);
  final Function onDelete;
  final ThingFS thingDisplayingDependency;
  final DependencyFS dependency;

  @override
  Widget build(BuildContext context) {
    bool lookingForRequired = thingDisplayingDependency.id == dependency.dependentId;
    String thingId = lookingForRequired ? dependency.requiredId : dependency.dependentId;

    return Card(
        elevation: 0,
        child: Padding(
          padding: CustomTheme.paddingInnerCard,
          child: FutureBuilder<ThingFS?>(
              future: ThingFS.thingFuture(thingId: thingId, groupId: dependency.requiredGroupId),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return Text("Loading...");
                if (snapshot.data == null) return Text("Thing '${thingId}' not found");
                ThingFS thing = snapshot.data!;
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (!thing.name.isNullOrEmpty) Text(thing.name!.capitalizeFirstLetter()!, style: Theme.of(context).textTheme.titleMedium),
                        if (!thing.description.isNullOrEmpty)
                          Text(thing.description!.capitalizeFirstLetter()!, style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Theme.of(context).textTheme.bodySmall!.color)),
                      ],
                    ),
                    const Spacer(),
                    IconButton(onPressed: () => onDelete(), icon: const Icon(Icons.remove_circle_rounded))
                  ],
                );
                // return ListTile(
                //   // Space between leading and title/subtitle
                //   horizontalTitleGap: 0,
                //   // Space between title/subtitle and top/bottom edges
                //   minVerticalPadding: 0,
                //   // Minimum size of the leading widget
                //   minLeadingWidth: 0,
                //   contentPadding: const EdgeInsets.all(0),
                //   title: !thing.name.isNullOrEmpty ? Text(thing.name!.capitalizeFirstLetter()!) : null,
                //   subtitle: !thing.description.isNullOrEmpty ? Text(thing.description!.capitalizeFirstLetter()!) : null,
                //   // onTap: () => FlutterShortcuts.pushPage(context, ThingDetailsPage(thingOriginal: thing, dependenciesBidirectionalOriginal: bidirectionalDependencies)),
                //   trailing: IconButton(onPressed: () => onDelete(), icon: Icon(Icons.remove_circle_rounded)),
                // );
              }), ///////////////// TODO: Proper visualization of the dependency
        ));
  }
}
