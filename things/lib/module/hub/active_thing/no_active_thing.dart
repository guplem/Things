import "package:flutter/material.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/auth/logged_user_service.dart";
import "package:things/module/prioritization_algorithm.dart";
import "package:things/module/thing/data/thing_fs.dart";
import "package:things/module/thing/data/thing_repository.dart";
import "package:things/theme/app_icons.dart";
import "package:things/theme/theme_custom.dart";

class NoActiveThing extends StatefulWidget {
  const NoActiveThing({super.key, required this.ongoingSession});

  final bool ongoingSession;

  static const Duration quickThingDuration = Duration(minutes: 5);

  @override
  State<NoActiveThing> createState() => _NoActiveThingState();
}

class _NoActiveThingState extends State<NoActiveThing> {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: ThemeCustom.spaceVertical * 2),
            child: Text(
              widget.ongoingSession ? localizedText(context).motivationalMessageKeepGoing : localizedText(context).motivationalMessageStart,
              style: ThemeCustom.textTheme(
                context,
              ).titleMedium?.copyWith(fontWeight: FontWeight.bold, color: ThemeCustom.colorScheme(context).primary),
            ),
          ),

          Tooltip(
            message: localizedText(context).getNewActiveThingExplanation,
            child: FilledButton(
              onPressed: () => PrioritizationAlgorithm.updateActiveThing(context),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: ThemeCustom.spaceHorizontal * 3),
                child: Text(localizedText(context).getNewActiveThing),
              ),
            ),
          ),

          ValueListenableBuilder(
            valueListenable: ThingRepository().getAllLoaded,
            builder: (context, Set<ValueNotifier<ThingFS?>> groups, child) {
              final quickThings = PrioritizationAlgorithm.getThingsToDo(
                includeOnlyThoseThatCanBeDoneAtGivenDate: true,
                endAvailableTime: DateTime.now().add(NoActiveThing.quickThingDuration),
                // The same input as the pick that the button runs, so the button shows only when it can find a Thing.
                unmetNeeds: LoggedUserService().userNotifier.value?.unmetNeeds,
              ).length;
              return Column(
                children: [
                  if (quickThings > 0) const Gap.vertical(),
                  if (quickThings > 0)
                    Tooltip(
                      message: localizedText(context).quickThingExplanation,
                      child: TextButton.icon(
                        label: Text(localizedText(context).quickThing),
                        icon: const Icon(AppIcons.start),
                        onPressed: () => PrioritizationAlgorithm.updateActiveThing(context, remainingTime: NoActiveThing.quickThingDuration),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
