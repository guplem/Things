import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/data/firestore_document.dart";
import "package:things/feature/need/data/need_fs.dart";
import "package:things/feature/need/data/need_repository.dart";
import "package:things/feature/need/need_creation.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/router/app_router.dart";
import "package:things/theme/theme_custom.dart";
import "package:things/feature/need/need_preview.dart";

@RoutePage()
class NeedsScreen extends StatefulWidget {
  const NeedsScreen({super.key});

  @override
  State<NeedsScreen> createState() => _NeedsScreenState();
}

class _NeedsScreenState extends State<NeedsScreen> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return ScaffoldCustom(
      pageTitle: localizedText(context).need(2),
      appBar: AppBar(
        title: Text(localizedText(context).need(2)),
        leading: BackButton(onPressed: () {
          AppRouter().maybePop();
        }),
      ),
      body: SmartPaddingCenterColumn(
        child: ValueListenableBuilder(
          valueListenable: NeedRepository().getAllLoaded,
          builder: (BuildContext context, Set<ValueNotifier<NeedFS?>> needsFS, Widget? child) {
            return Column(
              children: [
                const Gap.vertical(),
                Text(
                  localizedText(context).needsLongDescription,
                  style: ThemeCustom.textTheme(context).bodySmall,
                ),
                const Gap.vertical(),
                ...needsFS.map((ValueNotifier<NeedFS?> needNotifier) {
                  return ValueListenableBuilder(
                      valueListenable: needNotifier,
                      builder: (context, value, child) {
                        return NeedPreview(
                          key: Key(value.idSafe),
                          needId: value.idSafe,
                          onDelete: (String needId) => NeedRepository().deleteHard(documentIds: {value.idSafe}),
                        );
                      });
                }),
                const Gap.vertical(),
                Align(
                  child: FilledButton.tonal(
                    onPressed: () => NeedCreation.openInDialog(context),
                    child: Text(localizedText(context).createNewFem(localizedText(context).need(1).toLowerCase())),
                  ),
                ),
                const Gap.vertical(),
              ].toList(),
            );
          },
        ),
      ),
    );
  }
}
