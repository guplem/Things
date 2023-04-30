import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/custom_widgets/library.dart";
import "package:things/feature/dependency/dependency_thing_card.dart";
import "package:things/feature/dependency/model/dependency_fs.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/theme/theme.dart";
import "package:things/feature/thing/things_selector.dart";
import "package:things/flutter_essentials/library.dart";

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
      color: ThemeCustom.colorScheme(context).surface,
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
                    if (originalDependencies != null) IconButton(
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
                  if (originalDependencies == null) ShimmerEffect.lines(enabled: true, lines: 4,),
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