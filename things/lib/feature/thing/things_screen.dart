import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/thing/thing_preview.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";

@RoutePage()
class ThingsScreen extends StatelessWidget {
  final Duration? durationMin, durationMax;
  final double? priorityMin, priorityMax;

  const ThingsScreen({Key? key, this.durationMin, this.durationMax, this.priorityMin, this.priorityMax}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Iterable<ThingFS> thingsToDisplay = getProvider<LoggedUserProvider>(context, listen: true).things.where((thing) {
      if (durationMin != null && thing.durationMinSpeculated != null && thing.durationMinSpeculated! < durationMin!) return false;
      if (durationMax != null && thing.durationMax != null && thing.durationMax! > durationMax!) return false;
      if (priorityMin != null && thing.priority < priorityMin!) return false;
      if (priorityMax != null && thing.priority > priorityMax!) return false;
      return true;
    });

    return ScaffoldCustom(
      pageTitle: localizedText(context).thing(2),
      appBar: AppBar(title: Text("${localizedText(context).thing(2)} (${thingsToDisplay.length})")),
      body: Column(
        children: thingsToDisplay.map((e) => ThingPreview(thing: e)).toList(),
      ),
    );
  }
}
