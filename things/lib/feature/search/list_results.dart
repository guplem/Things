import "package:flutter/material.dart";
import "package:things/feature/thing/model/thing_fs.dart";

class ListResults extends StatelessWidget {
  const ListResults({Key? key, required this.things}) : super(key: key);
  final List<ThingFS> things;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: things.length,
      itemBuilder: (BuildContext context, int index) {
        return Text(things.elementAt(index).nameFormatted);
      },
    );
  }
}
