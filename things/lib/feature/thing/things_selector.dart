import "package:flutter/material.dart";
import "package:things/custom_widgets/data_widget.dart";
import "package:things/feature/thing/data/thing_repository.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/feature/thing/data/thing_reference.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/feature/auth/logged_user_provider.dart";

class ThingsSelector extends DataWidget {
  final Set<String> excludeFromResults;
  final String groupOfSearch;

  const ThingsSelector({
    Key? key,
    required Set<ThingRef> initialValue,
    required Function(Set<ThingFS> newValue) onUpdate,
    required this.excludeFromResults,
    required this.groupOfSearch,
  }) : super(
          key: key,
          onUpdate: onUpdate,
          initialValue: initialValue,
        );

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
        loadFunction: () => ThingRepository().fetchMany(
              documentIds: widget.initialValue.map((e) => e.thingId).toList(),
              previousDocumentIds: widget.initialValue.first.groupId,
            ).future(),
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
                                      widget.onUpdate(selected);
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
                List<ThingFS> things = ThingRepository().thingsSearch(searchText: newSearchText, /*groupId: widget.groupOfSearch, */ things: LoggedUserProvider.instance.thingsNotDeleted);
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
