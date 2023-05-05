import "package:flutter/material.dart";
import "package:things/feature/dependency/model/dependency_fs.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/thing/model/thing_reference.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/theme/theme.dart";
import "package:things/flutter_essentials/library.dart";

class DependencyThingCard extends StatelessWidget {
  const DependencyThingCard({required this.onDelete, required this.thingToDisplay, Key? key}) : super(key: key);
  final Function onDelete;
  final ThingReference thingToDisplay;

  @override
  Widget build(BuildContext context) {
    // ThingReference thingToDisplay = mainThingId == dependency.dependent.thingId ? dependency.required : dependency.dependent;

    // return CustomCard(
    //   elevation: 0,
    //   color: ThemeCustom.colorScheme(context).secondaryContainer,
    //   child: ,
    // );

    return FutureBuilder<ThingFS?>(
        future: ThingFS.thingFuture(thingId: thingToDisplay.thingId, groupId: thingToDisplay.groupId),
        builder: (context, snapshot) {
          return ShimmerEffect(
            enabled: !snapshot.hasData && snapshot.connectionState == ConnectionState.waiting,
            child: CustomCard(
              elevation: 0,
              color: ThemeCustom.colorScheme(context).secondaryContainer,
              child: Builder(builder: (BuildContext context) {
                //if (!snapshot.hasData && snapshot.connectionState == ConnectionState.waiting) return Text(localizedText(context).loading(localizedText(context).thing(1).toLowerCase()));
                if (snapshot.data == null) {
                  return Row(
                    children: [
                      const Icon(Icons.warning_rounded),
                      const Gap.horizontal(),
                      Text(localizedText(context).thingNotFound(thingToDisplay.thingId)),
                      const Spacer(),
                      IconButton(onPressed: () => onDelete(), icon: const Icon(Icons.remove_circle_rounded), tooltip: localizedText(context).remove),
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
                    IconButton(onPressed: () => onDelete(), icon: const Icon(Icons.remove_circle_rounded), tooltip: localizedText(context).remove)
                  ],
                );
              }),
            ),
          );
        });
  }
}
