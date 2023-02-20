import 'package:flutter/material.dart';
import 'package:things/widgets/gap.dart';
import 'package:things/theme/custom_theme.dart';

class FlutterShortcuts {

  static pushPage(BuildContext context, Widget pageToOpen, {bool fadeAnimation = false}) async {
    if (!fadeAnimation) {
      await Navigator.of(context).push(MaterialPageRoute(builder: (_) {
        return pageToOpen;
      }));
    } else {
      Navigator.push(
        context,
        PageRouteBuilder(
          pageBuilder: (_, animation, __) => FadeTransition(
            opacity: animation,
            child: pageToOpen,
          ),
        ),
      );
    }
  }

  /// This will push the page, but won't change the route, neither change the browser
  static pushAndRemoveAllPrevious(BuildContext context, Widget pageToOpen) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => pageToOpen),
          (Route<dynamic> route) => false,
    );
  }

  static void pop(BuildContext context, {int times = 1}) {
    for (var i = 0; i < times; i++) {
      Navigator.pop(
        context,
            (Route<dynamic> route) => false,
      );
    }
  }

  static Future showInBottomSheet({required BuildContext context, required Widget child, bool isScrollControlled = true}) async {
    if (!context.mounted) return;

    return await showModalBottomSheet(
      context: context,
      isScrollControlled: isScrollControlled,
      backgroundColor: CustomTheme.colorScheme(context).background,
      isDismissible: false,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(topLeft: CustomTheme.borderRadiusStandard.topLeft, topRight: CustomTheme.borderRadiusStandard.topRight),
      ),
      useSafeArea: true,
      builder: (BuildContext context) {
        return SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.only(
              // top: CustomTheme.borderRadiusStandardValue, // To avoid the content from "hiding" the border
              bottom: MediaQuery.of(context).viewInsets.bottom, // For the keyboard
            ),
            child: SafeArea(
              top: true,
              child: Column(
                children: [
                  Row(children: [IconButton(onPressed: () => pop(context), icon: const Icon(Icons.close_rounded))]),
                  child,
                  const Gap.vertical(),
                ],
              ),
            ),
          ),
        );
      },
      // builder: (context) => SingleChildScrollView(
      //     child: child),
    );
  }

  // https://stackoverflow.com/a/45948243/7927429
  static showSnackBar(BuildContext context, {required String text, Map<String, VoidCallback?>? action, Duration duration = const Duration(milliseconds: 4000), bool isError = false}) {
    if (!context.mounted) return;
    final scaffold = ScaffoldMessenger.of(context);
    return scaffold.showSnackBar(
      SnackBar(
        duration: duration,
        backgroundColor: isError ? CustomTheme.colorScheme(context).errorContainer : CustomTheme.colorScheme(context).inverseSurface,
        content: Text(text, style: TextStyle(color: isError ? Theme.of(context).colorScheme.onErrorContainer : Theme.of(context).colorScheme.onInverseSurface)),
        action: (action != null && action.isNotEmpty)
            ? SnackBarAction(
                textColor: CustomTheme.colorScheme(context).inversePrimary,
                label: action.keys.first,
                onPressed: () {
                  action.values.first!();
                  scaffold.hideCurrentSnackBar;
                })
            : null,
      ),
    );
  }

  static void showSimpleAlertDialog(BuildContext context, String message, {/*BorderRadius? borderRadius, */ String title = "", required Map<String, VoidCallback?> actions}) {
    // TODO: Make this work directly with FullScreenGlassMorphismDialog (or imitating it to the maximum)
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: title == "" ? const SizedBox.shrink() : Text(title),
          content: Text(message),
          actions: [
            ...actions.entries.map((e) {
              return TextButton(
                child: Text(e.key),
                onPressed: () {
                  Navigator.of(context).pop();
                  if (e.value != null) {
                    e.value!();
                  }
                },
              );
            })
          ],
          // shape: RoundedRectangleBorder(borderRadius: borderRadius ?? CustomTheme.borderRadius /*BorderRadius.circular(20)*/ ),
        );
      },
    );
  }

  static awaitIf(bool condition, Function() function) async {
    if (condition) {
      return await function();
    }
    else {
      return function();
    }
  }
}
