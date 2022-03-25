import 'package:flutter/material.dart';

class OutlinedButtonCustom extends StatelessWidget {
  VoidCallback? onPressed;
  var child;

  double distanceFromTextToEdge;

  OutlinedButtonCustom({Key? key, required this.onPressed, this.child, this.distanceFromTextToEdge = 30}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      child: FittedBox(fit: BoxFit.fitWidth, child: child),
      // style: ButtonStyle(
      //   shape: MaterialStateProperty.all<RoundedRectangleBorder>(RoundedRectangleBorder(borderRadius: BorderRadius.circular(10000000000000000000))),
      //   padding: MaterialStateProperty.all<EdgeInsets>(EdgeInsets.symmetric(horizontal: distanceFromTextToEdge)), // Aesthetic empty space
      // ),
      style: OutlinedButton.styleFrom(
        //primary: Colors.white,
        //backgroundColor: Colors.teal,
        side: BorderSide(color: Theme.of(context).colorScheme.primary),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(10000000000000000000))),
        padding: EdgeInsets.symmetric(horizontal: distanceFromTextToEdge), // Aesthetic empty space
      ),
    );
  }
}
