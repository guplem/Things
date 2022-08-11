import 'package:flutter/material.dart';
import 'package:flutterfire_ui/auth.dart';

class Hub extends StatelessWidget {
  const Hub({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ProfileScreen(
      providerConfigs: [
        EmailProviderConfiguration(),
        GoogleProviderConfiguration(
          clientId: '1090794595480-1mqnj0i0pebt8o4ecm73rknt47v5g2kd.apps.googleusercontent.com',
        ),
      ],
      avatarSize: 24,
    );
  }
}
