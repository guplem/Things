import "package:auto_route/auto_route.dart";
import "package:flutter/foundation.dart";
import "package:flutter/material.dart";
import "package:things/feature/thing/data/thing_repository.dart";
import "package:things/feature/thing/thing_trash_preview.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/theme/theme_custom.dart";

@RoutePage()
class TrashScreen extends StatefulWidget {
  final String? selectedGroupId;

  const TrashScreen({super.key, this.selectedGroupId});

  @override
  State<TrashScreen> createState() => _TrashScreenState();
}

class _TrashScreenState extends State<TrashScreen> {
  late final ValueListenable<List<ValueNotifier<ThingFS>>> _deletedThings;

  @override
  void initState() {
    super.initState();
    _deletedThings = ThingRepository().getDeletedThings();
  }

  @override
  Widget build(BuildContext context) {
    return ScaffoldCustom.scrollable(
      pageTitle: localizedText(context).trash,
      appBar: AppBar(title: Text(localizedText(context).trash)),
      bodyBuilder: (BuildContext context, ScrollController scrollController) {
        return ValueListenableBuilder<List<ValueNotifier<ThingFS>>>(
          valueListenable: _deletedThings,
          builder: (context, thingsList, _) {
            return CustomScrollView(
              controller: scrollController,
              slivers: [
                // Header
                SliverToBoxAdapter(
                  child: SmartPaddingCenterColumn(
                    child: Padding(
                      padding: const EdgeInsets.only(top: ThemeCustom.spaceVertical / 2),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Gap.vertical(),
                          Text(
                            " ${thingsList.length} ${localizedText(context).thing(thingsList.length)}",
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const Gap.vertical(),
                        ],
                      ),
                    ),
                  ),
                ),

                // Empty State or List of Deleted Things
                thingsList.isEmpty
                    ? SliverToBoxAdapter(
                        child: SmartPaddingCenterColumn(
                          child: Text(localizedText(context).noThingsInTrash),
                        ),
                      )
                    : SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            return SmartPaddingCenterColumn(
                              child: ThingTrashPreview(
                                key: ValueKey(thingsList[index].value.id),
                                thingId: thingsList[index].value.id!,
                              ),
                            );
                          },
                          childCount: thingsList.length,
                        ),
                      ),
              ],
            );
          },
        );
      },
    );
  }
}
