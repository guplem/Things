import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/feature/thing/data/thing_repository.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/feature/thing/thing_preview.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/theme_custom.dart";
import "package:uuid/uuid.dart";

class ThingsSearchBarWithSuggestions extends StatefulWidget {
  const ThingsSearchBarWithSuggestions({super.key});

  @override
  State<ThingsSearchBarWithSuggestions> createState() => _ThingsSearchBarWithSuggestionsState();
}

class _ThingsSearchBarWithSuggestionsState extends State<ThingsSearchBarWithSuggestions> {
  // Color? selectedColorSeed;
  List<ThingFS> searchHistory = <ThingFS>[];

  Iterable<Widget> getHistoryList(SearchController controller) {
    return searchHistory.map(
      (ThingFS thing) => ThingPreview(key: ValueKey(thing.id ?? const Uuid().v4()), thing: thing, onTap: () => handleTap(thing, controller)),
    );
  }

  Iterable<Widget> getSuggestions(SearchController controller) {
    final String input = controller.value.text;

    List<ThingFS> suggestions = ThingRepository().thingsSearch(searchText: input, limit: 10);

    return suggestions.map(
      (ThingFS thing) => ThingPreview(key: ValueKey(thing.id ?? const Uuid().v4()), thing: thing, onTap: () => handleTap(thing, controller)),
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
