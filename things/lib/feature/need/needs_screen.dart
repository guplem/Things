import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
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
        child: StreamBuilder<Set<NeedFS>>(
          stream: NeedRepository().fetchAll().stream(),
          builder: (BuildContext context, AsyncSnapshot<Set<NeedFS>> needsSnapshot) {
            if (needsSnapshot.hasError) {
              return Text('${localizedText(context).somethingWentWrongWith("needs stream: ")} ${needsSnapshot.error}');
            }

            if (needsSnapshot.connectionState == ConnectionState.waiting && !needsSnapshot.hasData) {
              // return Text(localizedText(context).loading(localizedText(context).need(2)));
              return ShimmerEffect(
                enabled: true,
                child: Column(
                  children: List.generate(3, (index) => const CustomCard(child: SizedBox(height: 120, width: double.infinity))),
                ),
              );
            }
            Set<NeedFS> needsFS = {};
            if (needsSnapshot.data?.isNotEmpty ?? false) {
              needsFS = needsSnapshot.data!;
            }

            return Column(
              children: [
                const Gap.vertical(),
                Text(
                  localizedText(context).needsLongDescription,
                  style: ThemeCustom.textTheme(context).bodySmall,
                ),
                const Gap.vertical(),
                ...needsFS.map((NeedFS need) {
                  return NeedPreview(
                    key: Key(need.id!),
                    need: need,
                    needId: need.id!,
                    onDelete: (String needId) => NeedRepository().deleteHard(documentIds: {need.id!}),
                  );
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
