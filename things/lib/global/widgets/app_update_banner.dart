import "package:flutter/foundation.dart";
import "package:flutter/material.dart";
import "package:things/global/app_update_service.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/theme/theme_custom.dart";
import "package:web/web.dart" as web;

/// A banner that displays when a new version of the app is available.
///
/// This widget listens to [AppUpdateService] and displays a notification
/// prompting the user to refresh the page to get the latest version.
///
/// Usage:
/// ```dart
/// // Place at the top of your page/scaffold:
/// Column(
///   children: [
///     const AppUpdateBanner(),
///     Expanded(child: YourContent()),
///   ],
/// )
/// ```
class AppUpdateBanner extends StatelessWidget {
  const AppUpdateBanner({super.key});

  @override
  Widget build(BuildContext context) {
    // Only show on web
    if (!kIsWeb) return const SizedBox.shrink();

    return ValueListenableBuilder<bool>(
      valueListenable: AppUpdateService.instance.updateAvailableNotifier,
      builder: (BuildContext context, bool updateAvailable, Widget? child) {
        if (!updateAvailable) return const SizedBox.shrink();

        return Material(
          color: ThemeCustom.colorScheme(context).primaryContainer,
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: <Widget>[
                  Icon(
                    Icons.system_update,
                    color: ThemeCustom.colorScheme(context).onPrimaryContainer,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      localizedText(context).newVersionAvailable,
                      style: ThemeCustom.textTheme(context).bodyMedium?.copyWith(
                            color: ThemeCustom.colorScheme(context).onPrimaryContainer,
                          ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  FilledButton.tonal(
                    onPressed: () => _refreshPage(),
                    child: Text(localizedText(context).refresh),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Refreshes the page to load the new version.
  void _refreshPage() {
    if (kIsWeb) {
      web.window.location.reload();
    }
  }
}
