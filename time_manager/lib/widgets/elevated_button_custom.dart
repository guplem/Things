import 'package:flutter/material.dart';

class ElevatedButtonCustom extends StatelessWidget {
  VoidCallback? onPressed;
  var child;

  ElevatedButtonCustom({Key? key, required this.onPressed, this.child}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      child: child,
      style: ButtonStyle(
        //backgroundColor: MaterialStateProperty.all<Color>(Theme.of(context).colorScheme.primary),
        shape: MaterialStateProperty.all<RoundedRectangleBorder>(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18.0),
            //side: BorderSide(color: Colors.red),
          ),
        ),
        padding: MaterialStateProperty.all<EdgeInsets>(const EdgeInsets.symmetric(horizontal: 30)),
      ),
    );
  }
}
