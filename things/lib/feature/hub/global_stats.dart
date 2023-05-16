import "dart:async";

import "package:flutter/material.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/user/model/user_fs.dart";
import "package:things/theme/theme_custom.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";

class GlobalStats extends StatefulWidget {
  const GlobalStats({Key? key}) : super(key: key);

  @override
  State<GlobalStats> createState() => _GlobalStatsState();
}

class _GlobalStatsState extends State<GlobalStats> {
  late Timer timer;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {}); // To update session timer (and maybe others)
    });
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    List<int> thingsByPriority = getThingsQuantityByPriority();

    return CustomCard(
      elevation: 0,
      color: ThemeCustom.colorScheme(context).primaryContainer,
      textColor: ThemeCustom.colorScheme(context).onPrimaryContainer,
      child: Column(children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            thingQuantity(context, quantity: thingsByPriority[2], title: localizedText(context).urgentThings(thingsByPriority[2])),
            thingQuantity(context, quantity: thingsByPriority[1], title: localizedText(context).mandatoryThings(thingsByPriority[1])),
            thingQuantity(context, quantity: thingsByPriority[0], title: localizedText(context).optionalThings(thingsByPriority[0])),
          ],
        ),
        const Divider(),
        const Gap.verticalNewSection(),
        Row(
          children: [
            Text("${localizedText(context).sessionRemainingTime}: "),
            Text(UserFS.getRemainingSessionTime(user: getProvider<LoggedUserProvider>(context, listen: true).user).toStringFormatted()),
          ],
        )
      ]),
    );
  }

  List<int> getThingsQuantityByPriority() {
    Set<ThingFS> thingsToDo = LoggedUserProvider.instance.thingsToDo;

    int urgent = 0, mandatory = 0, optional = 0;
    for (var thing in thingsToDo) {
      if (thing.priority == 0) {
        optional++;
      } else if (thing.priority == 1) {
        urgent++;
      } else {
        mandatory++;
      }
    }

    return [optional, mandatory, urgent];
  }

  Widget thingQuantity(BuildContext context, {required int quantity, required String title}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(quantity.toString(), style: ThemeCustom.textTheme(context).headlineMedium),
        Text(title, style: ThemeCustom.textTheme(context).bodyLarge),
      ],
    );
  }
}
