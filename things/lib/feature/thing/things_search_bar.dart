import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/thing/thing_preview.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/theme_custom.dart";

class ThingsSearchBar extends StatefulWidget {
  const ThingsSearchBar({super.key});

  @override
  State<ThingsSearchBar> createState() => _ThingsSearchBarState();
}

class _ThingsSearchBarState extends State<ThingsSearchBar> {
  // Color? selectedColorSeed;
  List<ThingFS> searchHistory = <ThingFS>[];

  Iterable<Widget> getHistoryList(SearchController controller) {
    return searchHistory.map(
      (ThingFS thing) => ThingPreview(thing: thing, onTap: () => handleTap(thing, controller)),
    );
  }

  Iterable<Widget> getSuggestions(SearchController controller) {
    final String input = controller.value.text;

    List<ThingFS> suggestions = ThingFS.thingsSearch(searchText: input, includeDeleted: false, limit: 10);

    return suggestions.map(
      (ThingFS thing) => ThingPreview(thing: thing, onTap: () => handleTap(thing, controller)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SearchAnchor.bar(
      barHintText: "Search Things",
      suggestionsBuilder: (BuildContext context, SearchController controller) {
        if (controller.text.isEmpty) {
          if (searchHistory.isNotEmpty) {
            return getHistoryList(controller);
          }
          return <Widget>[Center(child: Text("No search history.", style: TextStyle(color: ThemeCustom.colorScheme(context).outline)))];
        }
        return getSuggestions(controller);
      },
    );
  }

  void handleTap(ThingFS thing, SearchController controller) {
    controller.selection = TextSelection.collapsed(offset: controller.text.length);
    controller.closeView(thing.nameFormatted);

    context.router.navigate(ThingRoute(thing: thing, thingId: thing.id!, groupId: thing.groupId));

    setState(() {
      if (searchHistory.length >= 5) {
        searchHistory.removeLast();
      }
      searchHistory.insert(0, thing);
    });
  }
}
