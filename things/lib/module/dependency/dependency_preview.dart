import "package:flutter/material.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/dependency/data/dependency.dart";
import "package:things/module/thing/data/thing_fs.dart";
import "package:things/module/thing/data/thing_reference.dart";
import "package:things/module/thing/data/thing_repository.dart";
import "package:things/router/app_router.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/app_icons.dart";
import "package:things/theme/theme_custom.dart";

class DependencyPreview extends StatelessWidget {
  const DependencyPreview({
    required this.onDelete,
    required this.completionCriteria,
    super.key,
    required this.onChangeCompletionCriteria,
    required this.thingToDisplay,
  });
  final Function onDelete;
  final FinishedStatus completionCriteria;
  final ThingRef thingToDisplay;
  final Function(FinishedStatus newStatus) onChangeCompletionCriteria;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThingFS?>(
      valueListenable: ThingRepository().get([thingToDisplay.thingId]).first,
      builder: (BuildContext context, ThingFS? savedThing, Widget? child) {
        return CustomCard(
          onTap: () => AppRouter().navigate(ThingRoute(thingId: thingToDisplay.thingId, groupId: thingToDisplay.groupId)),
          elevation: 0,
          color: ThemeCustom.colorScheme(context).secondaryContainer,
          textColor: ThemeCustom.colorScheme(context).onSecondaryContainer,
          child: Builder(
            builder: (BuildContext context) {
              //if (!snapshot.hasData && snapshot.connectionState == ConnectionState.waiting) return Text(localizedText(context).loading(localizedText(context).thing(1).toLowerCase()));
              if (savedThing == null) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(AppIcons.statusWarning, color: ThemeCustom.colorScheme(context).error),
                        const Gap.horizontal(),
                        Expanded(
                          child: Text(
                            localizedText(context).thingNotFound(thingToDisplay.thingId),
                            style: ThemeCustom.textTheme(context).titleMedium?.copyWith(color: ThemeCustom.colorScheme(context).error),
                          ),
                        ),
                        IconButton(onPressed: () => onDelete(), icon: const Icon(AppIcons.remove), tooltip: localizedText(context).remove),
                      ],
                    ),
                    const Gap.vertical(),
                    Text(localizedText(context).missingDependencyExplanation, style: ThemeCustom.textTheme(context).bodySmall),
                  ],
                );
              }
              ThingFS thing = savedThing;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: Text(thing.nameFormatted, style: ThemeCustom.textTheme(context).titleMedium)),
                      // const Spacer(),
                      IconButton(onPressed: () => onDelete(), icon: const Icon(AppIcons.remove), tooltip: localizedText(context).remove),
                    ],
                  ),
                  if (!thing.name.isNullOrEmpty) const Gap.vertical(),
                  DropdownMenu(
                    initialSelection: completionCriteria,
                    dropdownMenuEntries: FinishedStatus.values
                        .map(
                          (FinishedStatus status) =>
                              DropdownMenuEntry<FinishedStatus>(value: status, label: localizedText(context).finishedStatus(status.name)),
                        )
                        .toList(),
                    onSelected: (FinishedStatus? newStatus) {
                      if (newStatus != null) onChangeCompletionCriteria(newStatus);
                    },
                    label: Text(localizedText(context).completionCriteria),
                  ),
                  if (savedThing.deleted()) const Gap.vertical(),
                  if (savedThing.deleted())
                    Row(
                      children: [
                        Icon(AppIcons.statusWarning, color: ThemeCustom.colorScheme(context).error),
                        const Gap.horizontal(),
                        Text(localizedText(context).missingDependencyExplanation, style: ThemeCustom.textTheme(context).bodySmall),
                      ],
                    ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
