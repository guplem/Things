import "package:flutter/material.dart";
import "package:things/custom_widgets/data_widget.dart";
import "package:things/feature/thing/data/thing_repository.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/feature/thing/data/thing_reference.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/feature/auth/logged_user_provider.dart";

class ThingsSelector extends DataWidget<Set<ThingRef>, Set<ThingRef>> {
  final Set<String> excludeFromResults;

  const ThingsSelector({
    super.key,
    required super.initialValue,
    required super.onUpdate,
    required this.excludeFromResults,
  });

  @override
  State<ThingsSelector> createState() => _ThingsSelectorState();
}

class _ThingsSelectorState extends State<ThingsSelector> {
  final TextEditingController searchTextController = TextEditingController();
  Set<ThingFS>? selected;
  Set<ThingFS> resultOfSearch = {};

  @override
  void initState() {
    super.initState();

    FlutterShortcuts.ensureResourceLoaded<Set<ThingFS>>(
        resourceOriginal: null,
        loadFunction: () async {
          Set<String> documents = widget.initialValue.map((e) => e.thingId).toSet();
          String? groupId = widget.initialValue.firstOrNull?.groupId;
          List<String> parents = groupId == null ? [] : [groupId];

          return await (ThingRepository().fetchMany(documentIds: documents, parentDocumentIds: parents).future());
        },
        onceLoaded: (Set<ThingFS>? things) {
          setState(() {
            selected = things ?? /* Placeholder */ {};
          });
        });
  }

  @override
  void dispose() {
    searchTextController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // return Text("HOLA");
    return AnimatedSize(
      duration: kThemeAnimationDuration,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Gap.verticalNewSection(),
          if (resultOfSearch.isNotEmpty)
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                    children: [
                  ...selected ?? {},
                  ...resultOfSearch.where((element) => !(selected ?? {}).contains(element)),
                ]
                        .map((thing) => CheckboxListTile(
                            value: selected?.contains(thing) ?? false,
                            selected: selected?.contains(thing) ?? false,
                            title: Text(thing.nameFormatted),
                            onChanged: selected == null
                                ? null
                                : (state) => setState(() {
                                      (state ?? false) ? selected!.add(thing) : selected!.remove(thing);
                                      widget.onUpdate(selected?.map((e) => e.asRef()).toSet() ?? {});
                                    })))
                        .toList()),
              ),
            ),
          ShimmerEffect.lines(enabled: selected == null, lines: widget.initialValue.length),
          TextField(
            controller: searchTextController,
            decoration: InputDecoration(
              // border: OutlineInputBorder(),
              hintText: localizedText(context).selectAFem(localizedText(context).thing(1)),
            ),
            enabled: selected != null,
            onChanged: (newSearchText) async {
              if (selected != null && newSearchText.isNotEmpty) {
                List<ThingFS> things = ThingRepository().thingsSearch(searchText: newSearchText, things: LoggedUserProvider.instance.thingsNotDeleted);
                things.removeWhere((element) => selected!.contains(element));
                setState(() {
                  resultOfSearch = things.where((element) => !widget.excludeFromResults.contains(element.id)).toSet();
                });
              } else {
                setState(() {
                  resultOfSearch = {};
                });
              }
            },
            onEditingComplete: () {
              FocusManager.instance.primaryFocus?.unfocus();
            },
          ),
        ],
      ),
    );
  }
}
