import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:things/models/dependency_fs.dart';
import 'package:things/models/thing_fs.dart';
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
      // If the Widget is set up to manage things that require this thing, then we only need those dependencies where the thing is the required thing
      if (fieldManages == DependencyManagement.required) {
        return element.requiredId == originalThing.id;
        // If the Widget is set up to manage things that are required by this thing, then we only need those dependencies where the thing is the dependent thing
      } else {
        return element.dependentId == originalThing.id;
      }
    }).toList();

    return Card(
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      color: Theme.of(context).colorScheme.surfaceVariant,
      child: Padding(
        padding: CustomTheme.paddingInnerCard,
        child: FutureBuilder<List<ThingFS>>(
            future: ThingFS.getStreamThings(finalSelectedDependencies.map((dep) => fieldManages == DependencyManagement.required ? dep.dependentId : dep.requiredId).toList(),
                groupId: originalThing.groupId!),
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
                                    dependentId: fieldManages == DependencyManagement.required ? e.id! : originalThing.id ?? "",
                                    dependentGroupId: e.groupId!,
                                    requiredId: fieldManages == DependencyManagement.required ? originalThing.id ?? "" : e.id!,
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
                    return Card(
                        elevation: 0,
                        child: Padding(
                          padding: CustomTheme.paddingInnerCard,
                          child: Text(dependency.requiredId), ///////////////// TODO: Proper visualization of the dependency
                        ));
                  }).toList(),
                  // StreamBuilder(
                  //   stream: DependencyFS.getStreamOfDependenciesOfThing(thingId: originalThing.id),
                  //   builder: (context, AsyncSnapshot<QuerySnapshot<DependencyFS>> dependenciesSnapshot) {
                  //     if (dependenciesSnapshot.hasError) {
                  //       return Text('Something went wrong with dependenciesOfThing stream: ${dependenciesSnapshot.error}');
                  //     }
                  //
                  //     if (dependenciesSnapshot.connectionState == ConnectionState.waiting && !dependenciesSnapshot.hasData) {
                  //       return const Text("Loading dependencies...");
                  //     }
                  //     List<DependencyFS> dependenciesFS = [];
                  //     if (dependenciesSnapshot.data?.docs.isNotEmpty ?? false) {
                  //       dependenciesFS = originalDependencies + dependenciesSnapshot.data!.docs.map((DocumentSnapshot document) => document.data()! as DependencyFS).toList();
                  //     }
                  //     return Column(children: [
                  //
                  //     ]);
                  //   },
                  // )
                ],
              );
            }),
      ),
    );
  }
}
