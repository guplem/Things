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

  static void showAlertDialog(BuildContext context, String message, {/*BorderRadius? borderRadius, */ String title = "", required Map<String, VoidCallback?> actions}) {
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

  // DID NOT WORK FOR WEB or had CMOS issues
    // import 'package:universal_io/io.dart';
    // import 'package:http/http.dart' as http;
  // Returns true if the device has a connexion to the internet that actually works
  // static Future<bool> hasInternetAccess() async {
  //   // https://www.woolha.com/tutorials/flutter-check-internet-connection-examples
  //   try {
  //     final response = await InternetAddress.lookup('www.woolha2.com');
  //     return response.isNotEmpty;
  //   } on SocketException catch (e) {
  //     return false;
  //   }
  //
  //   // https://stackoverflow.com/a/49648870/7927429
  //   // try {
  //   //   final result = await InternetAddress.lookup('example.com');
  //   //   if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
  //   //     return true;
  //   //   } else {
  //   //     return false;
  //   //   }
  //   // } on SocketException catch (_) {
  //   //   return false;
  //   // }
  //
  //   // https://stackoverflow.com/a/73399030/7927429
  //   // try {
  //   //   print("START connexion check");
  //   //   var url = Uri.https('google.com');
  //   //   var response = await http.get(url);
  //   //   print("Result obtained");
  //   //
  //   //   print('Response status: ${response.statusCode}');
  //   //   print('Response body: ${response.body}');
  //   //   if(response.statusCode==200){
  //   //     print("response obtained = true");
  //   //
  //   //     return true;
  //   //   }
  //   //   else{
  //   //     print("response obtained = false");
  //   //
  //   //     return false;
  //   //   }
  //   // }
  //   // on SocketException catch (_) {
  //   //   print("err: ${_.message}");
  //   //   return false;
  //   // }
  // }

    static awaitIf(bool condition, Function() function) async {
    if (condition) {
      return await function();
    }
    else {
      return function();
    }
  }

}
