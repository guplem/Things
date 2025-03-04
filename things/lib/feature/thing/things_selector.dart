import "dart:async";

import "package:flutter/material.dart";
import "package:things/custom_widgets/data_widget.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/feature/thing/data/thing_reference.dart";
import "package:things/feature/thing/data/thing_repository.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";

class ThingsSelector extends DataWidget<Set<ThingRef>, Set<ThingRef>> {
  final Set<String> thingIdToExcludeFromResults;

  const ThingsSelector({
    super.key,
    required super.initialValue,
    required super.onUpdate,
    required this.thingIdToExcludeFromResults,
  });

  @override
  State<ThingsSelector> createState() => _ThingsSelectorState();
}

class _ThingsSelectorState extends State<ThingsSelector> {
  final TextEditingController searchTextController = TextEditingController();
  late Set<ThingRef> selected;
  Set<ThingRef> resultOfSearch = {};
  String searchQuery = "";
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    selected = widget.initialValue;
    // Initial filtering without search
    _updateFilteredOptions();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    searchTextController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      // Only update state if the query changed
      if (searchQuery != query) {
        setState(() {
          searchQuery = query;
          _updateFilteredOptions();
        });
      }
    });
  }

  void _updateFilteredOptions() {
    List<ThingRef> things = ThingRepository().thingsSearch(searchText: searchQuery, things: ThingRepository().thingsNotDeleted);
    things.removeWhere((element) => selected.contains(element));
    resultOfSearch = things.where((element) => !widget.thingIdToExcludeFromResults.contains(element.thingId)).toSet();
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
                child: ValueListenableBuilder<Set<ValueNotifier<ThingFS>>>(
                  valueListenable: ThingRepository().dataNotifiers,
                  builder: (BuildContext context, options, child) {
                    return Column(
                      children: [
                        ...selected,
                        ...resultOfSearch.where((element) => !(selected).contains(element)),
                      ].map(
                        (ThingRef thingRef) {
                          ValueNotifier<ThingFS> thingNotifier = options.firstWhere((element) => element.value.id == thingRef.thingId);
                          return ValueListenableBuilder(
                              valueListenable: thingNotifier,
                              builder: (BuildContext context, ThingFS? thing, child) {
                                if (thing == null) {
                                  return const SizedBox.shrink();
                                }
                                return CheckboxListTile(
                                  value: selected.contains(thingRef),
                                  selected: selected.contains(thingRef),
                                  title: Text(thing.nameFormatted),
                                  onChanged: (state) => setState(
                                    () {
                                      (state ?? false) ? selected.add(thingRef) : selected.remove(thingRef);
                                      widget.onUpdate(selected);
                                    },
                                  ),
                                );
                              });
                        },
                      ).toList(),
                    );
                  },
                ),
              ),
            ),
          TextField(
            controller: searchTextController,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.0),
              ),
              prefixIcon: const Icon(Icons.search),
              hintText: localizedText(context).selectAFem(localizedText(context).thing(1)),
            ),
            onChanged: _onSearchChanged,
            onEditingComplete: () => FocusManager.instance.primaryFocus?.unfocus(),
          ),
        ],
      ),
    );
  }
}
