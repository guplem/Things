import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:things/models/dependency_fs.dart';
import 'package:things/models/thing_fs.dart';
import 'package:things/poy/theme/custom_theme.dart';
import 'package:things/widgets/title_of_card.dart';

class DependenciesField extends StatelessWidget {
  DependenciesField({required this.title, required this.originalDependencies, required this.originalThing, required this.onUpdate, Key? key}) : super(key: key);

  Function(List<DependencyFS> finalSelectedUsers) onUpdate;
  final List<DependencyFS> originalDependencies;
  final ThingFS originalThing;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      color: Theme.of(context).colorScheme.surfaceVariant,
      child: Padding(
        padding: CustomTheme.paddingInnerCard,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TitleOfCard(title: title),
            StreamBuilder(
              stream: DependencyFS.getStreamOfDependenciesOfThing(thingId: originalThing.id),
              builder: (context, AsyncSnapshot<QuerySnapshot<DependencyFS>> dependenciesSnapshot) {
                if (dependenciesSnapshot.hasError) {
                  return Text('Something went wrong with dependenciesOfThing stream: ${dependenciesSnapshot.error}');
                }

                if (dependenciesSnapshot.connectionState == ConnectionState.waiting && !dependenciesSnapshot.hasData) {
                  return const Text("Loading dependencies...");
                }
                List<DependencyFS> dependenciesFS = [];
                if (dependenciesSnapshot.data?.docs.isNotEmpty ?? false) {
                  dependenciesFS = originalDependencies + dependenciesSnapshot.data!.docs.map((DocumentSnapshot document) => document.data()! as DependencyFS).toList();
                }
                return Column(children: [
                  Row(children: [
                    Text("Add a new requirement"),
                    IconButton(
                      onPressed: () => {},
                      icon: const Icon(Icons.add_rounded),
                    )
                  ]),
                  ...dependenciesFS.map((dependency) {
                    return Card(
                        elevation: 0,
                        child: Padding(
                          padding: CustomTheme.paddingInnerCard,
                          child: Text(dependency.requiredId),
                        ));
                  }).toList()
                ]);
              },
            )
          ],
        ),
      ),
    );
  }
}
