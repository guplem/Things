import "package:flutter/material.dart";
import "package:things/feature/search/search_provider.dart";
import "package:things/flutter_essentials/utils/provider.dart";
import "package:things/feature/thing/model/thing_fs.dart";

class ListResults extends StatelessWidget {
  const ListResults({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Set<ThingFS>>(
      valueListenable: getProvider<SearchProvider>(context, listen: true).displayedThings,
      child: const Text("End of list results"),
      builder: (BuildContext context, Set<ThingFS> value, Widget? child) {
        return Column(
          children: [
            ...value.map((e) => Text(e.nameFormatted)).toList(),
            if (child != null) child,
          ],
        );
      },
    );
  }
}
