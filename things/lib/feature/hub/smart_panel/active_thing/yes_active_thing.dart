import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:flutter_linkify/flutter_linkify.dart";
import "package:intl/intl.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/duration/duration_helper.dart";
import "package:things/feature/group/model/group_fs.dart";
import "package:things/feature/importance/importance_helper.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/thing/thing_helper.dart";
import "package:things/prioritization_algorithm.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/theme_custom.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:url_launcher/url_launcher.dart";

class YesActiveThing extends StatefulWidget {
  const YesActiveThing({Key? key, required this.thing}) : super(key: key);
  final ThingFS thing;

  @override
  State<YesActiveThing> createState() => _YesActiveThingState();
}

class _YesActiveThingState extends State<YesActiveThing> {
  @override
  Widget build(BuildContext context) {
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
                  FutureBuilder<GroupFS?>(
                      future: GroupFS.groupFuture(groupId: widget.thing.groupId),
                      builder: (BuildContext context, AsyncSnapshot<GroupFS?> snapshot) {
                        GroupFS? group = snapshot.data;
                        return ShimmerEffect(
                          enabled: group == null,
                          child: ActionChip(
                            avatar: const Icon(Icons.groups_rounded),
                            label: Text(group?.nameFormatted ?? "Loading..."),
                            onPressed: () => context.router.navigate(ThingsOfGroupRoute(groupId: widget.thing.groupId, group: group)),
                          ),
                        );
                      }),
                  Wrap(
                    spacing: ThemeCustom.spaceHorizontal,
                    runSpacing: ThemeCustom.spaceVertical,
                    children: [
                      thingPropertyChip(context, icon: Icons.timer_rounded, text: getDurationText(context, widget.thing.durationMin, widget.thing.durationMax)),
                      thingPropertyChip(context, icon: widget.thing.importance < 0.3 ? Icons.local_cafe_rounded : Icons.priority_high_rounded, text: getImportanceText(context, widget.thing.importance)),
                    ],
                  )
                ],
              ),
            ),
            const Gap.verticalNewSection(),
            Linkify(
              text: widget.thing.name?.capitalizeFirstLetter() ?? "",
              style: ThemeCustom.textTheme(context).headlineSmall,
              linkStyle: ThemeCustom.textTheme(context).headlineSmall!.copyWith(color: ThemeCustom.colorScheme(context).tertiary),
              onOpen: (link) async => launchUrl(Uri.parse(link.url)),
              options: const LinkifyOptions(removeWww: true),
            ),
            const Gap.verticalNewSection(),
            Linkify(
              text: widget.thing.description?.capitalizeFirstLetter() ?? "",
              style: ThemeCustom.textTheme(context).bodyLarge,
              linkStyle: ThemeCustom.textTheme(context).bodyLarge!.copyWith(color: ThemeCustom.colorScheme(context).tertiary),
              onOpen: (link) async => launchUrl(Uri.parse(link.url)),
              options: const LinkifyOptions(removeWww: true),
            ),
          ],
        ),
        const Gap.verticalNewSection(),
        if (widget.thing.deadline != null) Text("${localizedText(context).deadline}: ${DateFormat.yMMMMd().add_Hm().format(widget.thing.deadline!)}"),
        if (widget.thing.deadline != null) const Gap.vertical(),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          alignment: WrapAlignment.center,
          runAlignment: WrapAlignment.center,
          spacing: ThemeCustom.spaceSquared,
          runSpacing: ThemeCustom.spaceSquared,
          children: [
            OutlinedButton.icon(
              icon: const Icon(Icons.cancel_rounded),
              onPressed: () => rejectIntent(widget.thing, context),
              label: Text(localizedText(context).reject),
            ),
            FilledButton.icon(
              icon: const Icon(Icons.check_circle_rounded),
              onPressed: () {
                ThingFS.completed(thing: widget.thing);
              },
              label: Text(localizedText(context).done),
            ),
          ],
        )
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
                  icon: const Icon(Icons.cancel_rounded),
                  onPressed: () => context.router.pop(true),
                  label: Text(localizedText(context).reject),
                ),
                Tooltip(
                  message: localizedText(context).getNewThingToDoTooltip,
                  child: FilledButton.icon(
                    icon: const Icon(Icons.change_circle_rounded),
                    onPressed: () => context.router.pop(false),
                    label: Text(localizedText(context).update),
                  ),
                )
              ],
            );
          });
    }
    if (continueRejection) {
      context.router.navigate(RejectionRoute(thing: thing, thingId: thing.id!, groupId: thing.groupId));
    } else {
      PrioritizationAlgorithm.updateActiveThing(context);
    }
  }

  bool isActiveThingOld(ThingFS thing) {
    Duration timeSinceStart = DateTime.now().difference(LoggedUserProvider.instance.user.activeThingSetDate ?? DateTime.now());
    return timeSinceStart > (thing.durationMax * 1.5);
  }
}


