import "package:flutter/material.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/router/app_router.dart";

class SaveBeforeExitWarning extends StatelessWidget {
  final Widget scaffold;
  final bool showWarning, allowSave;
  final String currentRouteName;
  final Function onSave;

  const SaveBeforeExitWarning({
    super.key,
    required this.showWarning,
    required this.allowSave,
    required this.onSave,
    required this.currentRouteName,
    required this.scaffold,
  });

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !showWarning,
      onPopInvokedWithResult: (bool didPop, dynamic popResult /*The result at AppRouter().maybePop(RESULT)*/) async {
        if (didPop) {
          return;
        }

        final bool? shouldPop = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(localizedText(context).saveChanges),
            content: Text(localizedText(context).saveChangesExitWarning),
            actions: [
              TextButton(
                onPressed: () => AppRouter().maybePop(true),
                child: Text(localizedText(context).exitWithoutSaving),
              ),
              FilledButton(
                onPressed: !allowSave
                    ? null
                    : () {
                        onSave();
                        AppRouter().maybePop(true);
                      },
                child: Text(localizedText(context).save),
              ),
            ],
          ),
        );

        if (shouldPop ?? false) {
          AppRouter().popUntilPoppedRouteWithName(currentRouteName);
        }
      },
      child: scaffold,
    );
  }
}
