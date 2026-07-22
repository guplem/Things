import "package:flutter/material.dart";
import "package:things/global/widgets/data_widget.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/duration/duration_editor.dart";
import "package:things/module/duration/min_max_duration.dart";
import "package:things/module/thing/data/thing_fs.dart";
import "package:things/module/thing/data/thing_repository.dart";
import "package:things/module/user/data/user_repository.dart";
import "package:things/router/app_router.dart";

/// Clears the given Thing as the active Thing and optionally records how much time was left.
/// Never marks the Thing as rejected: it either updates the estimated duration or leaves it unchanged.
Future<void> handleCouldNotFinish(BuildContext context, ThingFS thing) async {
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
