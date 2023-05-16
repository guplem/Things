import "dart:async";
import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/user/model/user_fs.dart";
import "package:things/router/app_router.gr.dart";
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
    List<Set<ThingFS>> thingsByPriority = getThingsQuantityByPriority();

    return CustomCard(
      elevation: 0,
      color: ThemeCustom.colorScheme(context).primaryContainer,
      textColor: ThemeCustom.colorScheme(context).onPrimaryContainer,
      child: Column(children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            thingQuantity(
              context,
              onTap: () => context.router.push(ThingsRoute(things: thingsByPriority[2])),
              quantity: thingsByPriority[2].length,
              title: localizedText(context).urgentThings(thingsByPriority[2].length),
            ),
            thingQuantity(
              context,
              onTap: () => context.router.push(ThingsRoute(things: thingsByPriority[1])),
              quantity: thingsByPriority[1].length,
              title: localizedText(context).mandatoryThings(thingsByPriority[1].length),
            ),
            thingQuantity(
              context,
              onTap: () => context.router.push(ThingsRoute(things: thingsByPriority[0])),
              quantity: thingsByPriority[0].length,
              title: localizedText(context).optionalThings(thingsByPriority[0].length),
            ),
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

  List<Set<ThingFS>> getThingsQuantityByPriority() {
    Set<ThingFS> thingsToDo = LoggedUserProvider.instance.thingsToDo;

    Set<ThingFS> urgent = {}, mandatory = {}, optional = {};
    for (var thing in thingsToDo) {
      if (thing.priority == 0) {
        optional.add(thing);
      } else if (thing.priority == 1) {
        urgent.add(thing);
      } else {
        mandatory.add(thing);
      }
    }

    return [optional, mandatory, urgent];
  }

  Widget thingQuantity(BuildContext context, {required int quantity, required String title, Function? onTap}) {
    return Expanded(
      child: CustomCard(
        elevation: 0,
        color: ThemeCustom.colorScheme(context).background,
        textColor: ThemeCustom.colorScheme(context).onBackground,
        onTap: onTap == null ? null : () => onTap(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(quantity.toString(), style: ThemeCustom.textTheme(context).headlineMedium),
            Text(title, style: ThemeCustom.textTheme(context).bodyLarge),
          ],
        ),
      ),
    );
  }
}
