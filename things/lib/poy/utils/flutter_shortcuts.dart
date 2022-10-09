import 'package:flutter/material.dart';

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

  static void showAlertDialog(BuildContext context, String message, {/*BorderRadius? borderRadius, */String title = "", required Map<String, VoidCallback?> actions}) {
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



  // static showInBottomSheet({required BuildContext context, required Widget child}) {
  //   showModalBottomSheet(
  //     context: context,
  //     shape: RoundedRectangleBorder(
  //       borderRadius: BorderRadius.only(topLeft: CustomTheme.borderRadius.topLeft, topRight: CustomTheme.borderRadius.topRight),
  //     ),
  //     backgroundColor: Colors.white,
  //     builder: (BuildContext context) {
  //       return child;
  //     },
  //   );
  // }
}