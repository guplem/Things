import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/thing/thing_preview.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";

@RoutePage()
class ThingsScreen extends StatelessWidget {
  final Set<ThingFS>? things;

  const ThingsScreen({Key? key, this.things}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ScaffoldCustom(
      pageTitle: localizedText(context).thing(2),
      appBar: AppBar(title: Text(localizedText(context).thing(2))),
      body: Column(
        children: (things??{}).map((e) => ThingPreview(thing: e)).toList(),
      ),
    );
  }
}
