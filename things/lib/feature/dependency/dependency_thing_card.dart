import 'package:flutter/material.dart';
import 'package:things/feature/dependency/model/dependency_fs.dart';
import 'package:things/feature/thing/model/thing_fs.dart';
import 'package:things/l10n/wrapper.dart';
import 'package:things/theme/theme.dart';
import 'package:things/utils/extensions/string.dart';
import 'package:things/widgets/gap.dart';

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
        color: ThemeCustom.colorScheme(context).secondaryContainer,
        child: Padding(
          padding: ThemeCustom.paddingInnerCard,
          child: FutureBuilder<ThingFS?>(
              future: ThingFS.thingFuture(thingId: thingId, groupId: dependency.requiredGroupId),
              builder: (context, snapshot) {
                if (!snapshot.hasData && snapshot.connectionState == ConnectionState.waiting) return Text(localizedText(context).loading(localizedText(context).thing(1).toLowerCase()));
                if (snapshot.data == null) {
                  return Row(
                    children: [
                      const Icon(Icons.warning_rounded),
                      const Gap.horizontal(),
                      Text(localizedText(context).thingNotFound(thingId)),
                      const Spacer(),
                      IconButton(onPressed: () => onDelete(), icon: const Icon(Icons.remove_circle_rounded)),
                    ],
                  );
                }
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
