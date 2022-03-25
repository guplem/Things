import 'package:flutter/material.dart';

class ElevatedButtonCustom extends StatelessWidget {
  VoidCallback? onPressed;
  var child;

  double distanceFromTextToEdge;

  ElevatedButtonCustom({Key? key, required this.onPressed, this.child, this.distanceFromTextToEdge = 30}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      child: FittedBox(fit: BoxFit.fitWidth, child: child),
      style: ButtonStyle(
        //backgroundColor: MaterialStateProperty.all<Color>(Theme.of(context).colorScheme.primary),
        shape: MaterialStateProperty.all<RoundedRectangleBorder>(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(10000000000000000000) // To ensure its circular,
              //side: BorderSide(color: Colors.red),
              ),
        ),
        padding: MaterialStateProperty.all<EdgeInsets>(EdgeInsets.symmetric(horizontal: distanceFromTextToEdge)), // Aesthetic empty space
      ),
    );
  }
}
