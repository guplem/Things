import "package:flutter/material.dart";
import "package:things/data_widget.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/thing/model/thing_reference.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/theme/theme.dart";
import "package:things/flutter_essentials/library.dart";

class ThingsSelector extends DataWidget {
  final Set<String> excludeFromResults;
  final String groupOfSearch;

  const ThingsSelector({
    Key? key,
    required Set<ThingReference> initialValue,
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

    FlutterShortcuts.ensureResourceLoaded<List<ThingFS>>(
        resourceOriginal: null,
        loadFunction: () => ThingFS.thingsFuture(thingReferences: widget.initialValue.toList()),
        onceLoaded: (List<ThingFS>? things) {
          setState(() {
            selected = things?.toSet() ?? /* Placeholder */ {};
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
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Gap.verticalNewSection(),
        ...[
          ...selected ?? {},
          ...resultOfSearch.where((element) => !(selected ?? {}).contains(element)),
        ].map((thing) => CheckboxListTile(
              value: selected?.contains(thing) ?? false,
              selected: selected?.contains(thing) ?? false,
              title: Text(thing.name ?? thing.description ?? localizedText(context).noSomethingExist(localizedText(context).name)),
              onChanged: selected == null
                  ? null
                  : (state) => setState(() {
                        (state ?? false) ? selected!.add(thing) : selected!.remove(thing);
                        widget.onUpdate(selected);
                      }),
            )),
        ShimmerEffect.lines(enabled: selected == null, lines: widget.initialValue.length),
        TextField(
          controller: searchTextController,
          decoration: InputDecoration(
            // border: OutlineInputBorder(),
            hintText: localizedText(context).selectA(localizedText(context).thing(1)),
          ),
          enabled: selected != null,
          onChanged: (newSearchText) async {
            if (selected != null && newSearchText.isNotEmpty) {
              List<ThingFS> things = await ThingFS.thingsSearchFuture(searchText: newSearchText, groupId: widget.groupOfSearch);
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
    );
  }
}
