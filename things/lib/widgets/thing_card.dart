import 'package:flutter/material.dart';
import 'package:things/models/thing_fs.dart';
import 'package:things/models/user_fs.dart';
import 'package:things/pages/thing_details_page.dart';
import 'package:things/poy/utils/flutter_shortcuts.dart';
import 'package:things/theme/custom_theme.dart';
import 'package:things/poy/extensions/string_extensions.dart';

class ThingCard extends StatefulWidget {
  const ThingCard({
    Key? key,
    required this.user,
    required this.thing,
  }) : super(key: key);

  final UserFS user;
  final ThingFS thing;

  @override
  State<ThingCard> createState() => _ThingCardState();
}

class _ThingCardState extends State<ThingCard> {

  late bool hasDescription;

  @override
  void initState() {
    hasDescription = !(widget.thing.description.isNullOrEmpty());
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0, // https://api.flutter.dev/flutter/material/Card-class.html#:~:text=elevated%2C%20filled%20and%20outlined%20types%2C%20as%20described%20in%3A%20https%3A//m3.material.io/components/cards/overview
      color: Theme.of(context).colorScheme.surfaceVariant,
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.all(CustomTheme.cardPaddingBetweenCards / 2), // Because it will have the margin of the next card next to it
      child: ListTile(
        contentPadding: CustomTheme.cardInnerPadding,
        //isThreeLine: true, // Won't work without "subtitle"
        title: Text(widget.thing.name ?? ""),
        subtitle: hasDescription ? Text(widget.thing.description!) : null,
        onTap: () => FlutterShortcuts.pushPage(context, ThingDetailsPage(selectedGroup: widget.user.selectedGroup, thingOriginal: widget.thing)),
        leading: Tooltip(
          message: widget.thing.completionDate == null ? "Mark as completed" : 'Completed on "${widget.thing.completionDate!.toLocal().toString().split(".")[0]}"',
          child: IconButton(
              icon: widget.thing.completionDate == null ? const Icon(Icons.check_box_outline_blank) : const Icon(Icons.check_box_outlined),
              onPressed: () {
                bool isBeingCompleted = widget.thing.completionDate == null;
                if (isBeingCompleted && widget.user.activeThing == widget.thing.id) {
                  UserFS.updateLoggedUser(widget.user.copyWith(activeThing: null));
                }
                ThingFS.save(thing: widget.thing.copyWith(completionDate: isBeingCompleted ? DateTime.now().toUtc() : null), groupId: widget.user.selectedGroup);
              }),
        ),
        trailing: widget.thing.completionDate == null
            ? IconButton(
            icon: widget.user.activeThing == widget.thing.id ? const Icon(Icons.pause) : const Icon(Icons.play_arrow),
            onPressed: () => UserFS.trySetOrSwitchSelectedThingOnLoggedUser(originalUser: widget.user, thing: widget.thing))
            : const SizedBox.shrink(),
      ),
    );
  }
}
