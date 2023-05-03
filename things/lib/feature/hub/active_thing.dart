import "package:auto_route/auto_route.dart";
import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/material.dart";
import "package:provider/provider.dart";
import "package:things/RFPS.dart";
import "package:things/feature/user/logged_user_provider.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/user/model/user_fs.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/theme.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";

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
            return CustomCard(
              elevation: 0,
              color: ThemeCustom.colorScheme(context).primaryContainer,
              onTap: thingsFS != null ? () => context.router.push(ThingDetailsRoute(thing: thingsFS, thingId: thingsFS.id!, groupId: thingsFS.groupId)) : null,
              child: Builder(builder: (context) {
                if (thingSnapshot.hasError) {
                  return Center(
                      child: Text(style: TextStyle(color: ThemeCustom.colorScheme(context).onPrimaryContainer), localizedText(context).somethingWentWrongWith("active thing stream: ${thingSnapshot.error}")));
                }

                if (thingSnapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                      child: Text(
                          style: TextStyle(color: ThemeCustom.colorScheme(context).onPrimaryContainer), localizedText(context).loading("${localizedText(context).active} ${localizedText(context).thing(1)}")));
                }

                if (thingsFS == null) {
                  // The user does not have an active thing right now
                  return noActiveThing(context);
                }

                // The user does have an active thing now
                return Column(
                  children: [
                    Center(
                      child: Text(style: TextStyle(color: ThemeCustom.colorScheme(context).onPrimaryContainer), "${localizedText(context).active} ${localizedText(context).thing(1)}: ${thingsFS.name ?? ""}"),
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
            );
          }),
    );
  }

  Column noActiveThing(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: Text(style: TextStyle(color: ThemeCustom.colorScheme(context).onPrimaryContainer), "${localizedText(context).no} ${localizedText(context).active} ${localizedText(context).thing(1)}")),
        const SizedBox(height: 8),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: MediaQuery.of(context).size.width * 0.1),
          child: FilledButton(
            onPressed: () async {
              ThingFS selectedThing = (await RFPS.getSortedThings()).first;
              if (context.mounted) UserFS.updateActiveThing(context: context, newThing: selectedThing, removeActiveThingIfEqualsGivenThing: false);
            },
            child: Text(localizedText(context).getARandom(localizedText(context).thing(1))),
          ),
        ),
      ],
    );
  }
}
