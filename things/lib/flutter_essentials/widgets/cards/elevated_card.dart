import 'package:flutter/material.dart';
import 'package:things/flutter_essentials/library.dart';

// WaitingForUpdate: Once this issue is completed, delete this class. https://github.com/flutter/flutter/issues/119401
class ElevatedCard extends StatelessWidget {
  const ElevatedCard({Key? key, required this.child, this.onTap, this.padding}) : super(key: key);

  final Widget? child;
  final void Function()? onTap;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    return CardCustom(
      onTap: onTap,
      padding: padding,
      child: child,
    );
  }
}
