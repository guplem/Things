import "package:flutter/material.dart";
import "package:things/feature/dependency/data/dependency.dart";
import "package:things/feature/thing/data/thing_repository.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/router/app_router.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/theme_custom.dart";
import "package:things/flutter_essentials/library.dart";

class DependencyPreview extends StatelessWidget {
  const DependencyPreview({required this.onDelete, required this.dependency, super.key, required this.onChangeCompletionCriteria});
  final Function onDelete;
  final Dependency dependency;
  final Function(FinishedStatus newStatus) onChangeCompletionCriteria;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThingFS?>(
        valueListenable: ThingRepository().get([dependency.thingId]).first,
        builder: (BuildContext context, ThingFS? savedThing, Widget? child) {
          return CustomCard(
            onTap: () => AppRouter().navigate(ThingRoute(thingId: dependency.thingId, groupId: dependency.groupId)),
            elevation: 0,
            color: ThemeCustom.colorScheme(context).secondaryContainer,
            textColor: ThemeCustom.colorScheme(context).onSecondaryContainer,
            child: Builder(builder: (BuildContext context) {
              //if (!snapshot.hasData && snapshot.connectionState == ConnectionState.waiting) return Text(localizedText(context).loading(localizedText(context).thing(1).toLowerCase()));
              if (savedThing == null) {
                return Row(
                  children: [
                    const Icon(Icons.warning_rounded),
                    const Gap.horizontal(),
                    Text(localizedText(context).thingNotFound(dependency.thingId)),
                    const Spacer(),
                    IconButton(onPressed: () => onDelete(), icon: const Icon(Icons.remove_circle_rounded), tooltip: localizedText(context).remove),
                  ],
                );
              }
              ThingFS thing = savedThing;
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (!thing.name.isNullOrEmpty) Text(thing.nameFormatted, style: ThemeCustom.textTheme(context).titleMedium),
                        if (!thing.name.isNullOrEmpty) const Gap.vertical(),
                        // if (!thing.description.isNullOrEmpty) Text(thing.description!.capitalizeFirstLetter()!, style: ThemeCustom.textTheme(context).bodyMedium!.copyWith(color: ThemeCustom.textTheme(context).bodySmall!.color)),
                        DropdownMenu(
                          initialSelection: dependency.completionCriteria,
                          dropdownMenuEntries: FinishedStatus.values
                              .map((FinishedStatus status) => DropdownMenuEntry<FinishedStatus>(
                                    value: status,
                                    label: localizedText(context).finishedStatus(status.name),
                                  ))
                              .toList(),
                          onSelected: (FinishedStatus? newStatus) {
                            if (newStatus != null) onChangeCompletionCriteria(newStatus);
                          },
                          label: Text(localizedText(context).completionCriteria),
                        ),
                      ],
                    ),
                  ),
                  // const Spacer(),
                  IconButton(onPressed: () => onDelete(), icon: const Icon(Icons.remove_circle_rounded), tooltip: localizedText(context).remove)
                ],
              );
            }),
          );
        });
  }
}
