import "dart:convert";
import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/foundation.dart";
import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:json_table/json_table.dart";
import "package:things/custom_widgets/library.dart";
import "package:things/feature/group/group_creation.dart";
import "package:things/feature/group/groups_list.dart";
import "package:things/feature/hub/smart_panel.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/thing/thing_creation.dart";
import "package:things/feature/thing/thing_preview.dart";
import "package:things/feature/user/model/user_fs.dart";
import "package:things/feature/user/session_duration.dart";
import "package:things/feature/user/user_icon.dart";
import "package:things/flutter_essentials/utils/internet_connectivity_provider.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/prioritization_algorithm.dart";
import "package:things/router/app_router.gr.dart";
import "package:auto_route/auto_route.dart";
import "package:things/theme/theme_custom.dart";

@RoutePage()
class HubScreen extends StatefulWidget {
  const HubScreen({Key? key}) : super(key: key);

  @override
  State<HubScreen> createState() => _HubScreenState();
}

class _HubScreenState extends State<HubScreen> {
  final CollectionReference usersCollection = FirebaseFirestore.instance.collection("users").withConverter<UserFS>(
        fromFirestore: (snapshot, _) => UserFS.fromJson(snapshot.data()!),
        toFirestore: (dataObj, _) => dataObj.toJson(),
      );

  int selectedTab = 0;

  List<ThingFS>? schedule;

  @override
  Widget build(BuildContext context) {
    if (schedule == null && LoggedUserProvider.instance.thingsToDo.isNotEmpty) {
      schedule ??= getSchedule();
    }
    return ScaffoldCustom.scrollable(
      pageTitle: (localizedText(context).appSlogan),
      appBar: AppBar(
        title: Text(localizedText(context).appSlogan),
        actions: [
          getProvider<InternetConnectivityProvider>(context, listen: true).isConnected
              ? Tooltip(
                  message: localizedText(context).cloudConnected,
                  child: const Icon(
                    Icons.cloud_done_rounded,
                  ))
              : Tooltip(
                  message: localizedText(context).cloudDisconnected,
                  child: const Icon(
                    Icons.cloud_off_rounded,
                  )),
          const Gap.horizontal(),
          // IconButton(onPressed: () => context.router.navigate(const SettingsRoute()), icon: const Icon(Icons.settings_rounded))
          Padding(
            padding: const EdgeInsets.all(ThemeCustom.spaceVertical),
            child: Tooltip(
              message: localizedText(context).settings,
              child: UserIcon(
                onPressed: () => context.router.navigate(const SettingsRoute()),
                user: getProvider<LoggedUserProvider>(context, listen: true).user,
                showTooltip: false,
              ),
            ),
          )
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => ThingCreation.openInDialog(context, groupOfThing: null),
        label: Text(localizedText(context).newFem(localizedText(context).thing(1))),
        icon: const Icon(Icons.add_rounded),
      ),
      bodyBuilder: (BuildContext context, ScrollController scrollController) {
        return SingleChildScrollView(
          controller: scrollController,
          child: SmartPaddingCenterColumn(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                debugWidget(context),
                SmartPanel(onTabUpdate: (value) => setState(() => selectedTab = value)),
                const Gap.vertical(),
                if (selectedTab == 1) ...[
                  Row(children: [
                    TitleSection(localizedText(context).group(2)),
                    IconButton(
                      onPressed: () => GroupCreation.openInDialog(context),
                      tooltip: localizedText(context).newMasc(localizedText(context).group(1)),
                      icon: const Icon(Icons.add_rounded),
                    ),
                  ]),
                  const GroupsList(),
                ],
                if (selectedTab == 0) ...[
                  Row(children: [
                    TitleSection(localizedText(context).schedule),
                    IconButton(
                      onPressed: UserFS.getRemainingSessionTime(user: LoggedUserProvider.instance.user).inSeconds <= 0
                          ? () => showSessionDurationPicker(context)
                          : () {
                              var plannedSchedule = getSchedule();
                              setState(() => schedule = plannedSchedule);
                              if (plannedSchedule.isEmpty) {
                                final snackBar = SnackBar(
                                  behavior: SnackBarBehavior.floating,
                                  width: 400.0,
                                  content: Text(localizedText(context).noThingToActivateFound),
                                  action: SnackBarAction(label: localizedText(context).close, onPressed: () {}),
                                );

                                ScaffoldMessenger.of(context).hideCurrentSnackBar();
                                ScaffoldMessenger.of(context).showSnackBar(snackBar);
                              }
                            },
                      tooltip: localizedText(context).refresh,
                      icon: const Icon(Icons.refresh_rounded),
                    ),
                  ]),
                  Column(
                    children: (schedule ?? [])
                        .map((e) => ThingPreview(
                              thing: e,
                            ))
                        .toList(),
                  ),
                ]
              ],
            ),
          ),
        );
      },
    );
  }

  Widget debugWidget(BuildContext context) {
    if (!kDebugMode) return const SizedBox.shrink();
    return Row(
      children: [
        ElevatedButton(
            onPressed: () => showDialog(
                context: context,
                builder: (context) {
                  return AlertDialog(
                    title: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("All Things (${LoggedUserProvider.instance.things.length})"),
                        IconButton(
                            onPressed: () => Clipboard.setData(ClipboardData(text: LoggedUserProvider.instance.things.map((e) => json.encode(e.toJson())).toList().toString())),
                            icon: const Icon(Icons.copy_rounded),
                            tooltip: localizedText(context).copy),
                      ],
                    ),
                    content: SingleChildScrollView(
                      child: JsonTable(
                        LoggedUserProvider.instance.things.map((e) => e.toJson()).toList(),
                        showColumnToggle: true,
                        rowHighlightColor: Theme.of(context).colorScheme.secondary.withOpacity(0.2),
                        allowRowHighlight: true,
                        filterTitle: "Filter",
                        columns: [
                          JsonTableColumn("id", label: "id", valueBuilder: (val) => val.toString().replaceAll("\n", " "), defaultValue: "null"),
                          JsonTableColumn("groupId", label: "groupId", valueBuilder: (val) => val.toString().replaceAll("\n", " "), defaultValue: "null"),
                          JsonTableColumn("name", label: "name", valueBuilder: (val) => val.toString().replaceAll("\n", " "), defaultValue: "null"),
                          JsonTableColumn("completionDate", label: "completionDate", valueBuilder: (val) => val.toString().replaceAll("\n", " "), defaultValue: "null"),
                          JsonTableColumn("deletionDate", label: "deletionDate", valueBuilder: (val) => val.toString().replaceAll("\n", " "), defaultValue: "null"),
                          JsonTableColumn("priority", label: "priority", valueBuilder: (val) => val.toString().replaceAll("\n", " "), defaultValue: "null"),
                          JsonTableColumn("lastRejection", label: "lastRejection", valueBuilder: (val) => val.toString().replaceAll("\n", " "), defaultValue: "null"),
                          JsonTableColumn("durationMin", label: "durationMin", valueBuilder: (val) => val.toString().replaceAll("\n", " "), defaultValue: "null"),
                          JsonTableColumn("durationMax", label: "durationMax", valueBuilder: (val) => val.toString().replaceAll("\n", " "), defaultValue: "null"),
                          JsonTableColumn("description", label: "description", valueBuilder: (val) => val.toString().replaceAll("\n", " "), defaultValue: "null"),
                          JsonTableColumn("creationId", label: "creationId", valueBuilder: (val) => val.toString().replaceAll("\n", " "), defaultValue: "null"),
                        ],
                      ),
                    ),
                    actions: [
                      TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text("Close")),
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
                        IconButton(
                            onPressed: () => Clipboard.setData(ClipboardData(text: LoggedUserProvider.instance.groups.map((e) => json.encode(e.toJson())).toList().toString())),
                            icon: const Icon(Icons.copy_rounded),
                            tooltip: localizedText(context).copy),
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
                      TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text("Close")),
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
                        IconButton(
                            onPressed: () => Clipboard.setData(ClipboardData(text: LoggedUserProvider.instance.dependencies.map((e) => json.encode(e.toJson())).toList().toString())),
                            icon: const Icon(Icons.copy_rounded),
                            tooltip: localizedText(context).copy)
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
                      TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text("Close")),
                    ],
                  );
                }),
            child: const Text("Dependencies")),
        ElevatedButton(
            onPressed: () {
              showDialog(
                  context: context,
                  builder: (context) {
                    List<ThingFS> things = LoggedUserProvider.instance.thingsPrioritized;
                    return AlertDialog(
                      title: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("Prioritized list of Things (${things.length}/${LoggedUserProvider.instance.things.length})"),
                          IconButton(
                              onPressed: () => Clipboard.setData(ClipboardData(text: things.map((e) => json.encode(e.toJson())).toList().toString())),
                              icon: const Icon(Icons.copy_rounded),
                              tooltip: localizedText(context).copy),
                        ],
                      ),
                      content: SingleChildScrollView(
                        child: JsonTable(
                          things.map((e) => e.toJson()).toList(),
                          showColumnToggle: true,
                          rowHighlightColor: Theme.of(context).colorScheme.secondary.withOpacity(0.2),
                          allowRowHighlight: true,
                          filterTitle: "Filter",
                          columns: [
                            JsonTableColumn("id", label: "id", valueBuilder: (val) => val.toString().replaceAll("\n", " "), defaultValue: "null"),
                            JsonTableColumn("groupId", label: "groupId", valueBuilder: (val) => val.toString().replaceAll("\n", " "), defaultValue: "null"),
                            JsonTableColumn("name", label: "name", valueBuilder: (val) => val.toString().replaceAll("\n", " "), defaultValue: "null"),
                            JsonTableColumn("priority", label: "priority", valueBuilder: (val) => val.toString().replaceAll("\n", " "), defaultValue: "null"),
                            JsonTableColumn("lastRejection", label: "lastRejection", valueBuilder: (val) => val.toString().replaceAll("\n", " "), defaultValue: "null"),
                            JsonTableColumn("durationMin", label: "durationMin", valueBuilder: (val) => val.toString().replaceAll("\n", " "), defaultValue: "null"),
                            JsonTableColumn("durationMax", label: "durationMax", valueBuilder: (val) => val.toString().replaceAll("\n", " "), defaultValue: "null"),
                            JsonTableColumn("completionDate", label: "completionDate", valueBuilder: (val) => val.toString().replaceAll("\n", " "), defaultValue: "null"),
                            JsonTableColumn("deletionDate", label: "deletionDate", valueBuilder: (val) => val.toString().replaceAll("\n", " "), defaultValue: "null"),
                            JsonTableColumn("description", label: "description", valueBuilder: (val) => val.toString().replaceAll("\n", " "), defaultValue: "null"),
                            JsonTableColumn("creationId", label: "creationId", valueBuilder: (val) => val.toString().replaceAll("\n", " "), defaultValue: "null"),
                          ],
                        ),
                      ),
                      actions: [
                        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text("Close")),
                      ],
                    );
                  });
            },
            child: const Text("Prioritized")),
      ],
    );
  }

  List<ThingFS> getSchedule() {
    return PrioritizationAlgorithm.getScheduled(
      things: LoggedUserProvider.instance.thingsToDo,
      user: LoggedUserProvider.instance.user,
      dependencies: LoggedUserProvider.instance.dependencies,
    );
  }
}
