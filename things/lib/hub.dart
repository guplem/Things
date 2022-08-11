import 'package:flutter/material.dart';
import 'package:flutterfire_ui/auth.dart';

class Hub extends StatelessWidget {
  const Hub({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ProfileScreen(
      avatarSize: 175,
    );
  }
}
