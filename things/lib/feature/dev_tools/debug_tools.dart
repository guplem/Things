import "dart:convert";

import "package:auto_route/auto_route.dart";
import "package:flutter/foundation.dart";
import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:json_table/json_table.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/search/section/model/search_section.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/feature/user/data/user_repository.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/prioritization_algorithm.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/theme_custom.dart";

class DebugTools extends StatelessWidget {
  const DebugTools({super.key});

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode && LoggedUserProvider.instance.user.id != "NHrLfqeYNEa4Yv33edH1splszo32") return const SizedBox.shrink();
    return Padding(
      padding: ThemeCustom.paddingVertical,
      child: Wrap(
        spacing: ThemeCustom.spaceHorizontal,
        runSpacing: ThemeCustom.spaceHorizontal,
        children: [
          OutlinedButton.icon(
              icon: const Icon(Icons.search_rounded),
              onPressed: () {
                Set<SearchSection> sections = SearchSection.defaultSections(context);
                context.router.navigate(SearchRoute(sections: sections));
              },
              label: const Text("Search Page")),
          ElevatedButton(
              onPressed: () => showDialog(
                  context: context,
                  builder: (context) {
                    return AlertDialog(
                      title: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("All Things (${LoggedUserProvider.instance.things.length})"),
                          IconButton(onPressed: () => Clipboard.setData(ClipboardData(text: LoggedUserProvider.instance.things.map((e) => json.encode(e.toJson())).toList().toString())), icon: const Icon(Icons.copy_rounded), tooltip: localizedText(context).copy),
                        ],
                      ),
                      content: SingleChildScrollView(
                        child: JsonTable(
                          LoggedUserProvider.instance.things.map((e) => e.toJson()).toList(),
                          showColumnToggle: true,
                          rowHighlightColor: Theme.of(context).colorScheme.secondary.withOpacity(0.2),
                          allowRowHighlight: true,
                          filterTitle: "Filter",
                          columns: _thingColumns(),
                        ),
                      ),
                      actions: [
                        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(localizedText(context).close)),
                      ],
                    );
                  }),
              child: const Text("Things")),
          ElevatedButton(
              onPressed: () => showDialog(
                  context: context,
                  builder: (context) {
                    return AlertDialog(
                      title: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("All groups (${LoggedUserProvider.instance.groups.length})"),
                          IconButton(onPressed: () => Clipboard.setData(ClipboardData(text: LoggedUserProvider.instance.groups.map((e) => json.encode(e.toJson())).toList().toString())), icon: const Icon(Icons.copy_rounded), tooltip: localizedText(context).copy),
                        ],
                      ),
                      content: SingleChildScrollView(
                        child: JsonTable(
                          LoggedUserProvider.instance.groups.map((e) => e.toJson()).toList(),
                          showColumnToggle: true,
                          rowHighlightColor: Theme.of(context).colorScheme.secondary.withOpacity(0.2),
                          allowRowHighlight: true,
                          filterTitle: "Filter",
                        ),
                      ),
                      actions: [
                        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(localizedText(context).close)),
                      ],
                    );
                  }),
              child: const Text("Groups")),
          ElevatedButton(
              onPressed: () => showDialog(
                  context: context,
                  builder: (context) {
                    return AlertDialog(
                      title: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("All dependencies (${LoggedUserProvider.instance.dependencies.length})"),
                          IconButton(onPressed: () => Clipboard.setData(ClipboardData(text: LoggedUserProvider.instance.dependencies.map((e) => json.encode(e.toJson())).toList().toString())), icon: const Icon(Icons.copy_rounded), tooltip: localizedText(context).copy)
                        ],
                      ),
                      content: SingleChildScrollView(
                        child: JsonTable(
                          LoggedUserProvider.instance.dependencies.map((e) => e.toJson()).toList(),
                          showColumnToggle: true,
                          rowHighlightColor: Theme.of(context).colorScheme.secondary.withOpacity(0.2),
                          allowRowHighlight: true,
                          filterTitle: "Filter",
                        ),
                      ),
                      actions: [
                        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(localizedText(context).close)),
                      ],
                    );
                  }),
              child: const Text("Dependencies")),
          ElevatedButton(
              onPressed: () {
                showDialog(
                    context: context,
                    builder: (context) {
                      Set<ThingFS> things = LoggedUserProvider.instance.thingsNotCompleted;
                      return AlertDialog(
                        title: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("Things that can be done (${things.length}/${LoggedUserProvider.instance.things.length})"),
                            IconButton(onPressed: () => Clipboard.setData(ClipboardData(text: things.map((e) => json.encode(e.toJson())).toList().toString())), icon: const Icon(Icons.copy_rounded), tooltip: localizedText(context).copy),
                          ],
                        ),
                        content: SingleChildScrollView(
                          child: JsonTable(
                            things.map((e) => e.toJson()).toList(),
                            showColumnToggle: true,
                            rowHighlightColor: Theme.of(context).colorScheme.secondary.withOpacity(0.2),
                            allowRowHighlight: true,
                            filterTitle: "Filter",
                            columns: _thingColumns(),
                          ),
                        ),
                        actions: [
                          TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(localizedText(context).close)),
                        ],
                      );
                    });
              },
              child: const Text("Things to do")),
          ElevatedButton(
              onPressed: () {
                showDialog(
                    context: context,
                    builder: (context) {
                      ThingFS? best = PrioritizationAlgorithm.getBest(availableTime: const Duration(days: 300));
                      Set<ThingFS> things = best != null ? {best} : {};
                      return AlertDialog(
                        title: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("Best Thing that can be done now (${things.length}/${LoggedUserProvider.instance.things.length})"),
                            IconButton(onPressed: () => Clipboard.setData(ClipboardData(text: things.map((e) => json.encode(e.toJson())).toList().toString())), icon: const Icon(Icons.copy_rounded), tooltip: localizedText(context).copy),
                          ],
                        ),
                        content: SingleChildScrollView(
                          child: JsonTable(
                            things.map((e) => e.toJson()).toList(),
                            showColumnToggle: true,
                            rowHighlightColor: Theme.of(context).colorScheme.secondary.withOpacity(0.2),
                            allowRowHighlight: true,
                            filterTitle: "Filter",
                            columns: _thingColumns(),
                          ),
                        ),
                        actions: [
                          TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(localizedText(context).close)),
                        ],
                      );
                    });
              },
              child: const Text("Best Thing")),
          ElevatedButton(
              onPressed: () {
                showDialog(
                    context: context,
                    builder: (context) {
                      List<ThingFS> things = PrioritizationAlgorithm.getSorted();
                      return AlertDialog(
                        title: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("Best Thing that can be done now (${things.length}/${LoggedUserProvider.instance.things.length})"),
                            IconButton(onPressed: () => Clipboard.setData(ClipboardData(text: things.map((e) => json.encode(e.toJson())).toList().toString())), icon: const Icon(Icons.copy_rounded), tooltip: localizedText(context).copy),
                          ],
                        ),
                        content: SingleChildScrollView(
                          child: JsonTable(
                            things.map((e) => e.toJson()).toList(),
                            showColumnToggle: true,
                            rowHighlightColor: Theme.of(context).colorScheme.secondary.withOpacity(0.2),
                            allowRowHighlight: true,
                            filterTitle: "Filter",
                            columns: _thingColumns(),
                          ),
                        ),
                        actions: [
                          TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(localizedText(context).close)),
                        ],
                      );
                    });
              },
              child: const Text("Sorted Things")),
          TextButton(
            onPressed: () {
              UserRepository().updateActiveThing(newThing: null, removeActiveThingIfEqualsGivenThing: true);
            },
            child: const Text("Remove active"),
          ),
        ],
      ),
    );
  }
}

List<JsonTableColumn> _thingColumns() {
  return [
    JsonTableColumn("id", label: "id", valueBuilder: (val) => val.toString().replaceAll("\n", " "), defaultValue: "null"),
    JsonTableColumn("groupId", label: "groupId", valueBuilder: (val) => val.toString().replaceAll("\n", " "), defaultValue: "null"),
    JsonTableColumn("name", label: "name", valueBuilder: (val) => val.toString().replaceAll("\n", " "), defaultValue: "null"),
    JsonTableColumn("importance", label: "importance", valueBuilder: (val) => val.toString().replaceAll("\n", " "), defaultValue: "null"),
    JsonTableColumn("lastRejection", label: "lastRejection", valueBuilder: (val) => val.toString().replaceAll("\n", " "), defaultValue: "null"),
    JsonTableColumn("finishDate", label: "finishDate", valueBuilder: (val) => val.toString().replaceAll("\n", " "), defaultValue: "null"),
    JsonTableColumn("durationMin", label: "durationMin", valueBuilder: (val) => val.toString().replaceAll("\n", " "), defaultValue: "null"),
    JsonTableColumn("durationMax", label: "durationMax", valueBuilder: (val) => val.toString().replaceAll("\n", " "), defaultValue: "null"),
    JsonTableColumn("completionDate", label: "completionDate", valueBuilder: (val) => val.toString().replaceAll("\n", " "), defaultValue: "null"),
    JsonTableColumn("deletionDate", label: "deletionDate", valueBuilder: (val) => val.toString().replaceAll("\n", " "), defaultValue: "null"),
  ];
}
