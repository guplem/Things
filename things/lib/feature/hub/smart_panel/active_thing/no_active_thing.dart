import "package:flutter/material.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/duration/duration_editor.dart";
import "package:things/feature/user/model/user_fs.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/prioritization_algorithm.dart";
import "package:things/theme/theme_custom.dart";
import "package:things/flutter_essentials/library.dart";

class NoActiveThing extends StatefulWidget {
  const NoActiveThing({Key? key}) : super(key: key);

  @override
  State<NoActiveThing> createState() => _NoActiveThingState();
}

class _NoActiveThingState extends State<NoActiveThing> {

  late UserFS quickUser;
  late int quickThings;

  UserFS get quickUserNow => quickUser.copyWith(sessionStart: DateTime.now());

  @override
  void initState() {
    super.initState();
    quickUser = LoggedUserProvider.instance.user.copyWith(sessionStart: DateTime.now(), sessionDuration: Duration(minutes: DurationEditor.minDurations[1]));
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
                icon: const Icon(Icons.bolt_rounded),
                onPressed: () {
                  PrioritizationAlgorithm.updateActiveThing(context, user: quickUserNow);
                  setState(() => quickThings = getQuickThingsToDo());
                },
              ),
            )
        ],
      ),
    );
  }

  int getQuickThingsToDo() {
    return PrioritizationAlgorithm.getThingsToDo(user: quickUserNow, includeOnlyThoseThatCanBeDoneAtGivenDate: true).length;
  }
}
