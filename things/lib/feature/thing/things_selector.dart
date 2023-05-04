import "package:flutter/material.dart";
import "package:provider/provider.dart";
import "package:things/custom_widgets/library.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/thing/model/thing_reference.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/theme/theme.dart";
import "package:things/feature/user/logged_user_provider.dart";
import "package:things/flutter_essentials/library.dart";

class ThingsSelector extends StatefulWidget {
  const ThingsSelector({Key? key, required this.onSave, this.excludedFromSearch = const [], required this.alreadySelectedThings}) : super(key: key);

  final List<ThingReference> alreadySelectedThings;
  final void Function(List<ThingFS> finalSelectedThings) onSave;
  final List<String> excludedFromSearch;

  @override
  State<ThingsSelector> createState() => _ThingsSelectorState();
}

class _ThingsSelectorState extends State<ThingsSelector> {
  final TextEditingController searchThingsController = TextEditingController();
  Set<ThingFS> resultOfSearch = {};

  List<ThingFS>? initialSelectedThings;
  List<ThingFS>? finalSelectedThings;

  @override
  void initState() {
    FlutterShortcuts.ensureResourceLoaded<List<ThingFS>>(
        resourceOriginal: null,
        loadFunction: () => ThingFS.thingsFuture(thingReferences: widget.alreadySelectedThings),
        onceLoaded: (List<ThingFS>? things) {
          setState(() {
            initialSelectedThings = things ?? [];
            finalSelectedThings = things ?? [];
          });
        });

    super.initState();
  }

  @override
  void dispose() {
    searchThingsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ElevatedCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const TitleOfCard(title: "Select things"), // Localize
          const Gap.verticalNewSection(),
          ShimmerEffect.lines(enabled: initialSelectedThings == null || finalSelectedThings == null, lines: 3),
          if (initialSelectedThings != null && finalSelectedThings != null)
            ...initialSelectedThings!.map((thing) => ThingInList(
                  thing: thing,
                  isMissing: finalSelectedThings!.contains(thing),
                  onButtonPressed: () => setState(() => finalSelectedThings!.contains(thing) ? finalSelectedThings!.remove(thing) : finalSelectedThings!.add(thing)),
                )),
          if (initialSelectedThings != null && finalSelectedThings != null)
            ...finalSelectedThings!.where((element) => !initialSelectedThings!.contains(element) && !resultOfSearch.contains(element)).map((thing) => ThingInList(
                  thing: thing,
                  isMissing: finalSelectedThings!.contains(thing),
                  onButtonPressed: () => setState(() => finalSelectedThings!.contains(thing) ? finalSelectedThings!.remove(thing) : finalSelectedThings!.add(thing)),
                )),
          if (initialSelectedThings != null && finalSelectedThings != null)
            ...resultOfSearch.where((element) => !finalSelectedThings!.contains(element)).map((thing) => ThingInList(
                  thing: thing,
                  isMissing: finalSelectedThings!.contains(thing),
                  onButtonPressed: () => setState(() => finalSelectedThings!.contains(thing) ? finalSelectedThings!.remove(thing) : finalSelectedThings!.add(thing)),
                )),
          TextField(
            controller: searchThingsController,
            decoration: InputDecoration(
              // border: OutlineInputBorder(),
              hintText: localizedText(context).selectA(localizedText(context).thing(1)),
            ),
            onChanged: (newSearchText) async {
              // Debug.log("Search text changed. New text: '$newSearchText'");
              if (newSearchText.isNotEmpty) {
                // TODO: be bale to switch groups in the "search thing" popup. So... avoid using "Provider.of<LoggedUserProvider>(context, listen: false).user.selectedGroup"
                List<ThingFS> searchResults = await ThingFS.thingsSearchFuture(searchText: newSearchText, groupId: Provider.of<LoggedUserProvider>(context, listen: false).user.selectedGroup!);
                searchResults.removeWhere((element) => (finalSelectedThings ?? []).contains(element));
                setState(() => resultOfSearch = searchResults.where((element) => !widget.excludedFromSearch.contains(element.id)).toSet());
              } else {
                setState(() => resultOfSearch = {});
              }
            },
            onEditingComplete: () {
              FocusManager.instance.primaryFocus?.unfocus();
            },
          ),
          const Gap.verticalNewSection(),
          FilledButton(
            onPressed: finalSelectedThings == null ? null : () => widget.onSave(finalSelectedThings!),
            child: Text(localizedText(context).save),
          ),
        ],
      ),
    );
  }
}

class ThingInList extends StatelessWidget {
  final ThingFS thing;
  final bool isMissing;
  final Function onButtonPressed;

  const ThingInList({required this.thing, Key? key, required this.isMissing, required this.onButtonPressed}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: ThemeCustom.spaceHorizontal, right: ThemeCustom.spaceHorizontal * 0.2, top: ThemeCustom.spaceVertical, bottom: 0),
      child: Row(
        children: [
          Text(thing.name ?? thing.description ?? "${localizedText(context).invalid} ${localizedText(context).thing(1)}: ${thing.id}"),
          const Spacer(),
          IconButton(
              onPressed: thing.id! == Provider.of<LoggedUserProvider>(context, listen: false).user.id ? null : () => onButtonPressed(),
              icon: isMissing ? const Icon(Icons.check_box_rounded) : const Icon(Icons.check_box_outline_blank_rounded)),
        ],
      ),
    );
  }
}
