import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/router/app_router.dart";

@RoutePage()
class LogoutScreen extends StatelessWidget {
  const LogoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ScaffoldCustom(
      pageTitle: localizedText(context).logoutSuccessful,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(localizedText(context).logoutSuccessful),
            const Gap.vertical(),
            FilledButton.tonalIcon(
              onPressed: () {
                // LoggedUserProvider().setAndNotifyIfUpdated(null);
                AppRouter().replaceNamed("/");
              },
              icon: const Icon(Icons.arrow_back_rounded),
              label: Text(localizedText(context).goBackHome),
            ),
          ],
        ),
      ),
    );
  }
}
