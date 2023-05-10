import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";

class SaveBeforeExitWarning extends StatelessWidget {
  final Widget scaffold;
  final bool showWarning, allowSave;
  final String currentRouteName;
  final Function onSave;

  const SaveBeforeExitWarning({
    Key? key,
    required this.showWarning,
    required this.allowSave,
    required this.onSave,
    required this.currentRouteName,
    required this.scaffold,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () {
        if (showWarning) {
          return showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: Text(localizedText(context).saveChanges),
              content: Text(localizedText(context).saveChangesExitWarning),
              actions: [
                TextButton(
                  onPressed: () => context.router.popUntilPoppedRouteWithName(currentRouteName),
                  child: Text(localizedText(context).exitWithoutSaving),
                ),
                FilledButton(
                  onPressed: !allowSave
                      ? null
                      : () {
                          onSave();
                          context.router.popUntilPoppedRouteWithName(currentRouteName);
                        },
                  child: Text(localizedText(context).save),
                ),
              ],
            ),
          ).then((value) => value ?? false);
        } else {
          return Future.value(true);
        }
      },
      child: scaffold,
    );
  }
}
