import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/data/firestore_document.dart";
import "package:things/feature/need/data/need_fs.dart";
import "package:things/feature/need/data/need_repository.dart";
import "package:things/feature/need/need_creation.dart";
import "package:things/flutter_essentials/widgets/page_layout.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/feature/need/need_preview.dart";

@RoutePage()
class NeedsScreen extends StatelessWidget {
  const NeedsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PageLayout(
      pageTitle: localizedText(context).need(2),
      appBarActions: [
        IconButton(
            icon: const Icon(Icons.help),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) {
                  return AlertDialog(
                    title: Text(localizedText(context).need(2)),
                    content: Text(localizedText(context).needsLongDescription),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(localizedText(context).close),
                      )
                    ],
                  );
                },
              );
            })
      ],
      tabs: [
        PageLayoutItem(
            title: localizedText(context).need(2),
            icon: Icons.fact_check_rounded,
            floatingActionButton: FloatingActionButton.extended(
              label: Text(localizedText(context).createNewFem(localizedText(context).need(1).toLowerCase())),
              onPressed: () => NeedCreation.openInDialog(context),
              icon: const Icon(Icons.add),
            ),
            bodyBuilder: (context, scroll) {
              return ValueListenableBuilder(
                valueListenable: NeedRepository().getAllLoaded,
                builder: (BuildContext context, Set<ValueNotifier<NeedFS?>> needsFS, Widget? child) {
                  final needsList = needsFS.toList();
                  return ListView.builder(
                    itemCount: needsList.length,
                    itemBuilder: (context, index) {
                      final needNotifier = needsList[index];
                      return NeedPreview(
                        key: Key(needNotifier.value.idSafe),
                        needId: needNotifier.value.idSafe,
                        onDelete: (String needId) => NeedRepository().deleteHard(documentIds: {needId}),
                      );
                    },
                  );
                },
              );
            })
      ],
    );
  }
}
