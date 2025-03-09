import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/router/app_router.dart";

@RoutePage()
class UnauthorizedScreen extends StatelessWidget {
  const UnauthorizedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ScaffoldCustom(
      pageTitle: localizedText(context).unauthorized,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(localizedText(context).unauthorizedExplanation),
            const Gap.vertical(),
            FilledButton.tonalIcon(
              onPressed: () => AppRouter().replacePath("/"),
              icon: const Icon(Icons.arrow_back_rounded),
              label: Text(localizedText(context).goBackHome),
            ),
          ],
        ),
      ),
    );
  }
}
