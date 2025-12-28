import "package:flutter/material.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/prioritization_algorithm.dart";
import "package:things/theme/app_icons.dart";
import "package:things/theme/theme_custom.dart";
import "package:things/flutter_essentials/library.dart";

class NoActiveThing extends StatefulWidget {
  const NoActiveThing({super.key});

  static const Duration quickThingDuration = Duration(minutes: 5);

  @override
  State<NoActiveThing> createState() => _NoActiveThingState();
}

class _NoActiveThingState extends State<NoActiveThing> {
  late int quickThings;

  @override
  void initState() {
    super.initState();
    quickThings = getQuickThingsToDo();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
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
          if (quickThings > 0) const Gap.vertical(),
          if (quickThings > 0)
            Tooltip(
              message: localizedText(context).quickThingExplanation,
              child: TextButton.icon(
                label: Text(localizedText(context).quickThing),
                icon: const Icon(AppIcons.start),
                onPressed: () async {
                  await PrioritizationAlgorithm.updateActiveThing(context, remainingTime: NoActiveThing.quickThingDuration);
                  if (mounted) {
                    setState(() => quickThings = getQuickThingsToDo());
                  }
                },
              ),
            ),
        ],
      ),
    );
  }

  int getQuickThingsToDo() {
    return PrioritizationAlgorithm.getThingsToDo(
      includeOnlyThoseThatCanBeDoneAtGivenDate: true,
      endAvailableTime: DateTime.now().add(NoActiveThing.quickThingDuration),
    ).length;
  }
}
