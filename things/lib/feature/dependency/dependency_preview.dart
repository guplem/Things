import "package:flutter/material.dart";
import "package:things/feature/thing/data/thing_repository.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/feature/thing/data/thing_reference.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/theme/theme_custom.dart";
import "package:things/flutter_essentials/library.dart";

class DependencyPreview extends StatelessWidget {
  const DependencyPreview({required this.onDelete, required this.thingToDisplay, Key? key}) : super(key: key);
  final Function onDelete;
  final ThingRef thingToDisplay;

  @override
  Widget build(BuildContext context) {

    return FutureBuilder<ThingFS?>(
        future: ThingRepository().fetchSingle([thingToDisplay.groupId, thingToDisplay.thingId]).future(),
        builder: (context, snapshot) {
          return ShimmerEffect(
            enabled: !snapshot.hasData && snapshot.connectionState == ConnectionState.waiting,
            child: CustomCard(
              elevation: 0,
              color: ThemeCustom.colorScheme(context).secondaryContainer,
              textColor: ThemeCustom.colorScheme(context).onSecondaryContainer,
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
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (!thing.name.isNullOrEmpty)if (!thing.name.isNullOrEmpty) Text(thing.name!.capitalizeFirstLetter()!, style: ThemeCustom.textTheme(context).titleMedium),
                          if (!thing.name.isNullOrEmpty) const Gap.vertical(),
                          if (!thing.description.isNullOrEmpty)
                            Text(thing.description!.capitalizeFirstLetter()!, style: ThemeCustom.textTheme(context).bodyMedium!.copyWith(color: ThemeCustom.textTheme(context).bodySmall!.color)),
                        ],
                      ),
                    ),
                    // const Spacer(),
                    IconButton(onPressed: () => onDelete(), icon: const Icon(Icons.remove_circle_rounded), tooltip: localizedText(context).remove)
                  ],
                );
              }),
            ),
          );
        });
  }
}
