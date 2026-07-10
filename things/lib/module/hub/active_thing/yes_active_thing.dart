import "package:flutter/material.dart";
import "package:flutter_linkify/flutter_linkify.dart";
import "package:intl/intl.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/global/widgets/data_widget.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/auth/logged_user_service.dart";
import "package:things/module/duration/duration_editor.dart";
import "package:things/module/duration/min_max_duration.dart";
import "package:things/module/group/data/group_fs.dart";
import "package:things/module/group/data/group_repository.dart";
import "package:things/module/prioritization_algorithm.dart";
import "package:things/module/search/search_page.dart";
import "package:things/module/thing/data/thing_fs.dart";
import "package:things/module/thing/data/thing_repository.dart";
import "package:things/module/thing/thing_property_chip.dart";
import "package:things/module/user/data/user_fs.dart";
import "package:things/module/user/data/user_repository.dart";
import "package:things/router/app_router.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/app_icons.dart";
import "package:things/theme/theme_custom.dart";
import "package:url_launcher/url_launcher.dart";

class YesActiveThing extends StatefulWidget {
  const YesActiveThing({required this.thingId, required this.groupId, super.key});
  final String thingId;
  final String groupId;

  @override
  State<YesActiveThing> createState() => _YesActiveThingState();
}

class _YesActiveThingState extends State<YesActiveThing> {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(height: ThemeCustom.spaceVertical * 0.7),
        CustomCard(
          elevation: 0,
          color: ThemeCustom.colorScheme(context).surface,
          textColor: ThemeCustom.colorScheme(context).onSurface,
          onTap: () => AppRouter().navigate(ThingRoute(thingId: widget.thingId, groupId: widget.groupId)),
          child: ValueListenableBuilder<ThingFS?>(
            valueListenable: ThingRepository().get([widget.thingId]).first,
            builder: (BuildContext context, thing, Widget? child) {
              if (thing == null) {
                return Column(
                  children: [
                    Text(localizedText(context).loading(localizedText(context).thing(1))),
                    const SizedBox(height: ThemeCustom.spaceVertical),
                    const LinearProgressIndicator(),
                    const SizedBox(height: ThemeCustom.spaceVertical),
                    OutlinedButton(
                      onPressed: () => UserRepository().updateActiveThing(newThing: null, removeActiveThingIfEqualsGivenThing: false),
                      child: Text(localizedText(context).removeSomething(localizedText(context).activeThing)),
                    ),
                  ],
                );
              }

              return Column(
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          runAlignment: WrapAlignment.spaceBetween,
                          spacing: ThemeCustom.spaceHorizontal * 2,
                          runSpacing: ThemeCustom.spaceVertical,
                          children: [
                            ValueListenableBuilder<GroupFS?>(
                              valueListenable: GroupRepository().get([thing.groupId]).first,
                              builder: (BuildContext context, GroupFS? group, Widget? child) {
                                return ShimmerEffect(
                                  enabled: group == null,
                                  child: ActionChip(
                                    avatar: const Icon(AppIcons.users),
                                    label: Text(group?.nameFormatted ?? localizedText(context).loading(localizedText(context).group(1))),
                                    onPressed: () {
                                      if (group?.id != null) {
                                        AppRouter().navigate(SearchRoute(preselectedFilters: SearchPage.defaultEnabledFiltersWith([group!.id!])));
                                      }
                                    },
                                  ),
                                );
                              },
                            ),
                            Wrap(
                              spacing: ThemeCustom.spaceHorizontal,
                              runSpacing: ThemeCustom.spaceVertical,
                              children: [
                                ThingPropertyChip.duration(durationMin: thing.durationMin, durationMax: thing.durationMax, context: context),
                                ThingPropertyChip.importance(importance: thing.importance, context: context),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const Gap.verticalNewSection(),
                      Linkify(
                        text: thing.name?.capitalizeFirstLetter() ?? "",
                        style: ThemeCustom.textTheme(context).headlineSmall,
                        linkStyle: ThemeCustom.textTheme(context).headlineSmall!.copyWith(color: ThemeCustom.colorScheme(context).tertiary),
                        onOpen: (link) async => launchUrl(Uri.parse(link.url)),
                        options: const LinkifyOptions(removeWww: true),
                      ),
                      if (thing.description != null) ...[
                        const Divider(),
                        const Gap.verticalNewSection(),

                        // Linkify(
                        //   text: thing.description?.capitalizeFirstLetter() ?? "",
                        //   style: ThemeCustom.textTheme(context).bodyLarge,
                        //   linkStyle: ThemeCustom.textTheme(context).bodyLarge!.copyWith(color: ThemeCustom.colorScheme(context).tertiary),
                        //   onOpen: (link) async => launchUrl(Uri.parse(link.url)),
                        //   options: const LinkifyOptions(removeWww: true),
                        // ),
                        MarkdownBodyCustom(
                          data: thing.description?.capitalizeFirstLetter() ?? "",
                          baseTextStyle: ThemeCustom.textTheme(context).bodyLarge!,
                        ),
                      ],
                    ],
                  ),
                  const Gap.verticalNewSection(),
                  if (thing.deadline != null)
                    Text("${localizedText(context).deadline}: ${DateFormat.yMMMMd().add_Hm().format(thing.deadline!.toLocal())}"),
                  if (thing.deadline != null) const Gap.vertical(),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    alignment: WrapAlignment.center,
                    runAlignment: WrapAlignment.center,
                    spacing: ThemeCustom.spaceSquared,
                    runSpacing: ThemeCustom.spaceSquared,
                    children: [
                      OutlinedButton.icon(
                        icon: const Icon(AppIcons.reject),
                        onPressed: () => rejectIntent(thing, context),
                        label: Text(localizedText(context).reject),
                      ),
                      FilledButton.icon(
                        icon: const Icon(AppIcons.done),
                        onPressed: () {
                          ThingRepository().completed(thing: thing);
                        },
                        label: Text(localizedText(context).done),
                      ),
                    ],
                  ),
                  ValueListenableBuilder<UserFS?>(
                    valueListenable: LoggedUserService().userNotifier,
                    builder: (context, user, _) {
                      if (user == null || user.getRemainingSessionTime().inSeconds > Duration(minutes: 5).inSeconds) return const SizedBox.shrink();

                      return Padding(
                        padding: const EdgeInsets.only(top: ThemeCustom.spaceVertical),
                        child: TextButton(onPressed: () => _handleCouldNotFinish(context, thing), child: Text(localizedText(context).couldNotFinish)),
                      );
                    },
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  void rejectIntent(ThingFS thing, BuildContext context) async {
    bool continueRejection = true;
    if (isActiveThingOld(thing)) {
      continueRejection = await showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(localizedText(context).thingHasBeenSetAsActiveLongTimeAgoExplanation),
                const Gap.vertical(),
                Text(localizedText(context).rejectConfirmationVersusUpdateThing),
              ],
            ),
            actions: [
              OutlinedButton.icon(
                icon: const Icon(AppIcons.reject),
                onPressed: () => AppRouter().maybePop(true),
                label: Text(localizedText(context).reject),
              ),
              Tooltip(
                message: localizedText(context).getNewThingToDoTooltip,
                child: FilledButton.icon(
                  icon: const Icon(AppIcons.update),
                  onPressed: () => AppRouter().maybePop(false),
                  label: Text(localizedText(context).update),
                ),
              ),
            ],
          );
        },
      );
    }
    if (continueRejection) {
      AppRouter().navigate(RejectionRoute(thingId: thing.id!, groupId: thing.groupId));
    } else {
      if (!context.mounted) return;
      PrioritizationAlgorithm.updateActiveThing(context);
    }
  }

  void _handleCouldNotFinish(BuildContext context, ThingFS thing) async {
    if (thing.isRecurrent) {
      // Simply remove the active thing without updating duration
      await UserRepository().updateActiveThing(newThing: null, removeActiveThingIfEqualsGivenThing: false);
    }

    if (!context.mounted) return;
    DataWidget.inPopup(
      context,
      title: localizedText(context).updateRemainingTime,
      closeButtonText: localizedText(context).cancel,
      additionalActions: [
        TextButton(
          onPressed: () async {
            // Clear the active thing without updating duration
            await UserRepository().updateActiveThing(newThing: null, removeActiveThingIfEqualsGivenThing: false);
            // Close the popup
            AppRouter().maybePop();
          },
          child: Text(localizedText(context).dontChange),
        ),
      ],
      editor: (BuildContext dialogContext) => DurationEditor(
        emptySelectionAllowed: false,
        initialValue: thing.expectedDuration,
        onUpdate: (MinMaxDuration? newValue) async {
          if (newValue != null && newValue.min != null && newValue.max != null) {
            // Update the thing with the new estimated duration
            await ThingRepository().durationChange(thingReference: thing.asRef(), durationMin: newValue.min!, durationMax: newValue.max!);
            // Clear the active thing
            await UserRepository().updateActiveThing(newThing: null, removeActiveThingIfEqualsGivenThing: false);
            // Close the popup
            if (dialogContext.mounted) AppRouter().maybePop();
          }
        },
      ),
    );
  }

  bool isActiveThingOld(ThingFS thing) {
    Duration timeSinceStart = DateTime.now().difference(LoggedUserService().userNotifier.value!.activeThingSetDate ?? DateTime.now());
    return timeSinceStart > (thing.durationMax * 1.5);
  }
}
