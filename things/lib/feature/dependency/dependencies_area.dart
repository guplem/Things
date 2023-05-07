import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/custom_widgets/library.dart";
import "package:things/feature/dependency/dependency_preview.dart";
import "package:things/feature/dependency/model/dependency_fs.dart";
import "package:things/feature/thing/model/thing_reference.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/feature/thing/things_selection_editor.dart";
import "package:things/flutter_essentials/library.dart";

class DependenciesArea extends StatelessWidget {
  const DependenciesArea({required this.dependencies, required this.fieldManages, required this.thingId, required this.groupId, required this.onUpdate, Key? key}) : super(key: key);

  final void Function(List<DependencyFS> finalSelectedUsers) onUpdate;
  final List<DependencyFS>? dependencies;
  final String? thingId, groupId;
  final DependencyManagement fieldManages;

  @override
  Widget build(BuildContext context) {
    return AreaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TitleOfCard(title: fieldManages == DependencyManagement.required ? localizedText(context).requiredThings : localizedText(context).dependantThings),
          Row(children: [
            Text(fieldManages == DependencyManagement.required ? localizedText(context).addRequirement : localizedText(context).setAsDependency),
            IconButton(
              onPressed: dependencies == null || thingId == null || groupId == null ? null : () => selectDependencies(context),
              icon: const Icon(Icons.add_rounded),
            )
          ]),
          if (!(dependencies != null && thingId != null && groupId != null))
            ShimmerEffect.lines(
              enabled: true,
              lines: 1,
              linesHeight: 50,
              randomWidth: false,
              fullyRoundedBorder: false,
            ),
          if (dependencies != null && thingId != null && groupId != null)
            ...(dependencies ?? []).map((DependencyFS dependency) {
              return DependencyPreview(
                thingToDisplay: fieldManages == DependencyManagement.dependents ? dependency.dependent : dependency.required,
                onDelete: () => onUpdate(dependencies!.where((element) => element != dependency).toList()),
              );
            }).toList(),
        ],
      ),
    );
  }

  void selectDependencies(BuildContext context) {
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            content: ThingsSelectionEditor(
              excludedFromSearch: [thingId!],
              alreadySelectedThings: dependencies!.map((e) => e.required).toList(),
              onSave: (selectedThings) {
                onUpdate(selectedThings
                    .map((e) => DependencyFS(
                          dependent: ThingReference(
                            thingId: fieldManages == DependencyManagement.dependents ? e.id! : thingId!,
                            groupId: fieldManages == DependencyManagement.dependents ? e.groupId : groupId!,
                          ),
                          required: ThingReference(
                            thingId: fieldManages == DependencyManagement.dependents ? thingId! : e.id!,
                            groupId: fieldManages == DependencyManagement.dependents ? groupId! : e.groupId,
                          ),
                        ))
                    .toList());
                context.router.pop();
              },
            ),
          );
        });
  }
}
