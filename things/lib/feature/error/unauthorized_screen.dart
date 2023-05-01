import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/flutter_essentials/widgets/scaffold.dart";
import "package:things/l10n/wrapper.dart";

@RoutePage()
class UnauthorizedScreen extends StatelessWidget {
  const UnauthorizedScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ScaffoldCustom(
      pageTitle: localizedText(context).unauthorized,
      appBar: AppBar(),
      body: Center(
        child: Text(
          localizedText(context).unauthorized,
        ),
      ),
    );
  }
}
