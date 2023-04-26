import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:things/feature/dependency/model/dependency_fs.dart';
import 'package:things/feature/thing/model/thing_fs.dart';
import 'package:things/l10n/wrapper.dart';
import 'package:things/utils/extensions/string.dart';
import 'package:things/theme/theme.dart';
import 'package:things/feature/thing/things_selector.dart';
import 'package:things/widgets/shimmer.dart';
import 'package:things/widgets/title_of_card.dart';

class DependenciesField extends StatelessWidget {
  const DependenciesField({required this.originalDependencies, required this.fieldManages, required this.originalThing, required this.onUpdate, Key? key}) : super(key: key);

  final Function(List<DependencyFS> finalSelectedUsers) onUpdate;
  final List<DependencyFS>? originalDependencies;
  final ThingFS? originalThing;
  final DependencyManagement fieldManages;

  @override
  Widget build(BuildContext context) {
    final List<DependencyFS> finalSelectedDependencies = originalDependencies?.where((element) {
      // If the Widget is set up to manage things that require this thing, then we only need those dependencies where the thing is the dependent thing
      if (fieldManages == DependencyManagement.required) {
        return element.dependentId == originalThing?.id;
        // If the Widget is set up to manage things that depend upon this thing, then we only need those dependencies where the thing is the required thing
      } else {
        return element.requiredId == originalThing?.id;
      }
    }).toList() ?? [];

    return Card(
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      color: ThemeCustom.colorScheme(context).surfaceVariant,
      child: Padding(
        padding: ThemeCustom.paddingInnerCard,
        child: FutureBuilder<List<ThingFS>>(
            future: originalThing != null ? ThingFS.thingsFuture(
              thingsIDs: finalSelectedDependencies.map((dep) => fieldManages == DependencyManagement.required ? dep.requiredId : dep.dependentId).toList(),
              groupId: originalThing!.groupId,
            ) : Future.value([]),
            builder: (context, snapshot) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (snapshot.connectionState != ConnectionState.done) Text(localizedText(context).loading(localizedText(context).thing(finalSelectedDependencies.length))), // TODO: remove flickering in ThingDetailsPage, probably adding && !snapshot.hasData
                  TitleOfCard(title: fieldManages == DependencyManagement.required ? localizedText(context).requiredThings : localizedText(context).dependantThings),
                  Row(children: [
                    Text(fieldManages == DependencyManagement.required ? localizedText(context).addRequirement : localizedText(context).setAsDependency),
                    IconButton(
                      onPressed: () => {
                        showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return AlertDialog(
                                elevation: 1,
                                content: ThingsSelector(
                                  excludedFromSearch: [originalThing?.id ?? ""],
                                  alreadySelectedThings: snapshot.data ?? [],
                                  onSave: (finalSelectedThings) {
                                    onUpdate(finalSelectedThings.map((e) {
                                      return DependencyFS(
                                        dependentId: fieldManages == DependencyManagement.dependents ? e.id! : originalThing?.id ?? "",
                                        dependentGroupId: fieldManages == DependencyManagement.dependents ? e.groupId : originalThing?.groupId ?? "",
                                        requiredId: fieldManages == DependencyManagement.dependents ? originalThing?.id ?? "" : e.id!,
                                        requiredGroupId: fieldManages == DependencyManagement.dependents ? originalThing?.groupId ?? "" : e.groupId,
                                      );
                                    }).toList());
                                    context.router.pop();
                                  },
                                ),
                              );
                            })
                      },
                      icon: const Icon(Icons.add_rounded),
                    )
                  ]),
                  if (originalDependencies == null) ShimmerEffect.lines(enabled: true, lines: 3,),
                  ...finalSelectedDependencies.map((DependencyFS dependency) {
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
  final ThingFS? thingDisplayingDependency;
  final DependencyFS dependency;

  @override
  Widget build(BuildContext context) {
    bool lookingForRequired = thingDisplayingDependency?.id == dependency.dependentId;
    String thingId = lookingForRequired ? dependency.requiredId : dependency.dependentId;

    return Card(
        elevation: 0,
        child: Padding(
          padding: ThemeCustom.paddingInnerCard,
          child: FutureBuilder<ThingFS?>(
              future: ThingFS.thingFuture(thingId: thingId, groupId: dependency.requiredGroupId),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return Text(localizedText(context).loading(localizedText(context).thing));
                if (snapshot.data == null) return Text(localizedText(context).thingNotFound(thingId));
                ThingFS thing = snapshot.data!;
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (!thing.name.isNullOrEmpty) Text(thing.name!.capitalizeFirstLetter()!, style: ThemeCustom.textTheme(context).titleMedium),
                        if (!thing.description.isNullOrEmpty)
                          Text(thing.description!.capitalizeFirstLetter()!, style: ThemeCustom.textTheme(context).bodyMedium!.copyWith(color: ThemeCustom.textTheme(context).bodySmall!.color)),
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
