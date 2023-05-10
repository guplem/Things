import "package:flutter/material.dart";
import "package:things/custom_widgets/library.dart";
import "package:things/data_widget.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/thing/model/thing_reference.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/theme/theme.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/flutter_essentials/library.dart";

class ThingsSelector extends DataWidget {
  final Set<String> excludeFromSearch;

  const ThingsSelector({
    Key? key,
    required Set<ThingReference> initialValue,
    required this.excludeFromSearch,
    required Function(Set<ThingFS> newValue) onUpdate,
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
        ].map((thing) => ThingInListPreview(
              thing: thing,
              selected: (selected ?? {}).contains(thing),
              onButtonPressed: selected == null
                  ? null
                  : () => setState(() {
                        selected!.contains(thing) ? selected!.remove(thing) : selected!.add(thing);
                        widget.onUpdate(selected);
                      }),
            )),
        if (selected == null)
          ...List.generate(widget.initialValue.length, (index) {
            return const ShimmerEffect(enabled: true, fill: true, child: Text("dummy"));
          }),
        TextField(
          controller: searchTextController,
          decoration: InputDecoration(
            // border: OutlineInputBorder(),
            hintText: localizedText(context).selectA(localizedText(context).thing(1)),
          ),
          enabled: selected != null,
          onChanged: (newSearchText) async {
            // Debug.log("Search text changed. New text: '$newSearchText'");
            if (selected != null && newSearchText.isNotEmpty) {
              List<ThingFS> things = await ThingFS.thingsSearchFuture(searchText: newSearchText, groupId: LoggedUserProvider.instance.user.selectedGroup!);
              things.removeWhere((element) => selected!.contains(element));
              setState(() {
                resultOfSearch = things.where((element) => !widget.excludeFromSearch.contains(element.id)).toSet();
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
    // return ElevatedCard(
    //   child: Column(
    //     mainAxisSize: MainAxisSize.min,
    //     crossAxisAlignment: CrossAxisAlignment.center,
    //     mainAxisAlignment: MainAxisAlignment.center,
    //     children: [
    //       TitleOfCard(title: localizedText(context).selectA(localizedText(context).thing(1))),
    //       const Gap.verticalNewSection(),
    //       ShimmerEffect.lines(enabled: initialSelectedThings == null || finalSelectedThings == null, lines: 3),
    //       if (initialSelectedThings != null && finalSelectedThings != null)
    //         ...initialSelectedThings!.map((thing) => ThingInList(
    //               thing: thing,
    //               isMissing: finalSelectedThings!.contains(thing),
    //               onButtonPressed: () => setState(() => finalSelectedThings!.contains(thing) ? finalSelectedThings!.remove(thing) : finalSelectedThings!.add(thing)),
    //             )),
    //       if (initialSelectedThings != null && finalSelectedThings != null)
    //         ...finalSelectedThings!.where((element) => !initialSelectedThings!.contains(element) && !resultOfSearch.contains(element)).map((thing) => ThingInList(
    //               thing: thing,
    //               isMissing: finalSelectedThings!.contains(thing),
    //               onButtonPressed: () => setState(() => finalSelectedThings!.contains(thing) ? finalSelectedThings!.remove(thing) : finalSelectedThings!.add(thing)),
    //             )),
    //       if (initialSelectedThings != null && finalSelectedThings != null)
    //         ...resultOfSearch.where((element) => !finalSelectedThings!.contains(element)).map((thing) => ThingInList(
    //               thing: thing,
    //               isMissing: finalSelectedThings!.contains(thing),
    //               onButtonPressed: () => setState(() => finalSelectedThings!.contains(thing) ? finalSelectedThings!.remove(thing) : finalSelectedThings!.add(thing)),
    //             )),
    //       TextField(
    //         controller: searchThingsController,
    //         decoration: const InputDecoration(
    //           hintText: "Search things", // Localize
    //         ),
    //         onChanged: (newSearchText) async {
    //           // Debug.log("Search text changed. New text: '$newSearchText'");
    //           if (newSearchText.isNotEmpty) {
    //             // TODO: be bale to switch groups in the "search thing" popup. So... avoid using "LoggedUserProvider.instance.user.selectedGroup"
    //             List<ThingFS> searchResults = await ThingFS.thingsSearchFuture(searchText: newSearchText, groupId: LoggedUserProvider.instance.user.selectedGroup!);
    //             searchResults.removeWhere((element) => (finalSelectedThings ?? []).contains(element));
    //             setState(() => resultOfSearch = searchResults.where((element) => !widget.excludedFromSearch.contains(element.id)).toSet());
    //           } else {
    //             setState(() => resultOfSearch = {});
    //           }
    //         },
    //         onEditingComplete: () {
    //           FocusManager.instance.primaryFocus?.unfocus();
    //         },
    //       ),
    //       const Gap.verticalNewSection(),
    //       FilledButton(
    //         onPressed: finalSelectedThings == null ? null : () => widget.onSave(finalSelectedThings!),
    //         child: Text(localizedText(context).save),
    //       ),
    //     ],
    //   ),
    // );
  }
}

// TODO: Move to separate file
class ThingInListPreview extends StatelessWidget {
  final ThingFS thing;
  final bool selected;
  final Function? onButtonPressed;
  final bool canBeAltered;

  const ThingInListPreview({required this.thing, Key? key, required this.selected, required this.onButtonPressed, this.canBeAltered = true}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: ThemeCustom.spaceHorizontal, right: ThemeCustom.spaceHorizontal * 0.2, top: ThemeCustom.spaceVertical, bottom: 0),
      child: Row(
        children: [
          //TODO: Instead of row with padding this could be a ListTile (with leading, trail, padding, ...)
          Text((thing.name ?? thing.description) ?? "${localizedText(context).no} ${localizedText(context).thing(1).toLowerCase()} ${localizedText(context).name.toLowerCase()}"),
          const Spacer(),
          IconButton(
            onPressed: !canBeAltered || onButtonPressed == null ? null : () => onButtonPressed!(),
            icon: selected ? const Icon(Icons.check_box_rounded) : const Icon(Icons.check_box_outline_blank_rounded),
          ),
        ],
      ),
    );
  }
}
