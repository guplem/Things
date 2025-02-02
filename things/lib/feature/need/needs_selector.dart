import "package:flutter/material.dart";
import "package:things/custom_widgets/data_widget.dart";
import "package:things/feature/need/data/need_repository.dart";
import "package:things/feature/need/data/need_fs.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/feature/auth/logged_user_service.dart";

class NeedsSelector extends DataWidget<Set<String>, Set<String>> {
  final Set<String> excludeFromResults;

  const NeedsSelector({
    super.key,
    required super.initialValue,
    required super.onUpdate,
    required this.excludeFromResults,
  });

  @override
  State<NeedsSelector> createState() => _NeedsSelectorState();
}

class _NeedsSelectorState extends State<NeedsSelector> {
  final TextEditingController searchTextController = TextEditingController();
  Set<NeedFS>? selected;
  Set<NeedFS> resultOfSearch = {};

  @override
  void initState() {
    super.initState();

    FlutterShortcuts.ensureResourceLoaded<Set<NeedFS>>(
        resourceOriginal: null,
        loadFunction: () async {
          Set<String> documents = widget.initialValue;

          return await (NeedRepository().fetchMany(documentIds: documents).future());
        },
        onceLoaded: (Set<NeedFS>? needs) {
          setState(() {
            selected = needs ?? /* Placeholder */ {};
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
                        .map((need) => CheckboxListTile(
                            value: selected?.contains(need) ?? false,
                            selected: selected?.contains(need) ?? false,
                            title: Text(need.name),
                            onChanged: selected == null
                                ? null
                                : (state) => setState(() {
                                      (state ?? false) ? selected!.add(need) : selected!.remove(need);
                                      widget.onUpdate(selected?.map((e) => e.id!).toSet() ?? {});
                                    })))
                        .toList()),
              ),
            ),
          ShimmerEffect.lines(enabled: selected == null, lines: widget.initialValue.length),
          TextField(
            controller: searchTextController,
            decoration: InputDecoration(
              // border: OutlineInputBorder(),
              hintText: localizedText(context).selectAFem(localizedText(context).need(1)),
            ),
            enabled: selected != null,
            onChanged: (newSearchText) async {
              if (selected != null && newSearchText.isNotEmpty) {
                List<NeedFS> needs = NeedRepository().needsSearch(searchText: newSearchText, needs: LoggedUserService().needsNotifier.value);
                needs.removeWhere((element) => selected!.contains(element));
                setState(() {
                  resultOfSearch = needs.where((element) => !widget.excludeFromResults.contains(element.id)).toSet();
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
