import 'package:auto_route/auto_route.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:things/RFPS.dart';
import 'package:things/feature/user/logged_user_provider.dart';
import 'package:things/feature/thing/model/thing_fs.dart';
import 'package:things/feature/user/model/user_fs.dart';
import 'package:things/router/app_router.gr.dart';
import 'package:things/theme/theme.dart';
import 'package:things/flutter_essentials/library.dart';
import 'package:things/l10n/wrapper.dart';

class ActiveThing extends StatelessWidget {
  const ActiveThing({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: kThemeChangeDuration,
      child: StreamBuilder<DocumentSnapshot<ThingFS>>(
          stream: ThingFS.activeThingOfUserStream(user: Provider.of<LoggedUserProvider>(context).user),
          builder: (context, thingSnapshot) {
            ThingFS? thingsFS = thingSnapshot.data?.data();
            return InkWell(
              onTap: thingsFS != null
                  ? () => context.router.push(ThingDetailsRoute(thing: thingsFS, thingId: thingsFS.id, groupId: thingsFS.groupId))
                  : null,
              child: Card(
                elevation: 0,
                // https://api.flutter.dev/flutter/material/Card-class.html#:~:text=elevated%2C%20filled%20and%20outlined%20types%2C%20as%20described%20in%3A%20https%3A//m3.material.io/components/cards/overview
                color: ThemeCustom.colorScheme(context).tertiaryContainer,
                child: Padding(
                  padding: ThemeCustom.paddingInnerCard,
                  child: Builder(builder: (context) {
                    if (thingSnapshot.hasError) {
                      return Center(
                          child:
                              Text(style: TextStyle(color: ThemeCustom.colorScheme(context).tertiary), localizedText(context).somethingWentWrongWith("active thing stream: ${thingSnapshot.error}")));
                    }

                    if (thingSnapshot.connectionState == ConnectionState.waiting) {
                      return Center(
                          child: Text(
                              style: TextStyle(color: ThemeCustom.colorScheme(context).tertiary),
                              localizedText(context).loading("${localizedText(context).active} ${localizedText(context).thing(1)}")));
                    }

                    if (thingsFS == null) {
                      return nullActiveThingWidget(context);
                    }

                    return Column(
                      children: [
                        Center(
                          child:
                              Text(style: TextStyle(color: ThemeCustom.colorScheme(context).tertiary), "${localizedText(context).active} ${localizedText(context).thing(1)}: ${thingsFS.name ?? ""}"),
                        ),
                        const Gap.vertical(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            FilledButton(onPressed: null, child: Text(localizedText(context).start)), // TODO: implement
                            TextButton(onPressed: () => context.router.push(RejectionRoute(thing: thingsFS, thingId: thingsFS.id, groupId: thingsFS.groupId)), child: Text(localizedText(context).reject))
                          ],
                        )
                      ],
                    );
                  }),
                ),
              ),
            );
          }),
    );
  }

  nullActiveThingWidget(context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: Text(style: TextStyle(color: ThemeCustom.colorScheme(context).tertiary), "${localizedText(context).no} ${localizedText(context).active} ${localizedText(context).thing(1)}")),
        const SizedBox(height: 8),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: MediaQuery.of(context).size.width * 0.1),
          child: FilledButton(
            onPressed: () async {
              UserFS.trySetRemoveOrSwitchSelectedThingOnLoggedUser(context: context, newThing: (await RFPS.getSortedThings()).first);
            },
            child: Text(localizedText(context).getARandom(localizedText(context).thing(1))),
          ),
        ),
      ],
    );
  }
}
