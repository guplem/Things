import "package:auto_route/auto_route.dart";
import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/material.dart";
import "package:things/RFPS.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/user/model/user_fs.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/theme.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";

class ThingActivePreview extends StatelessWidget {
  const ThingActivePreview({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<ThingFS>?>(
        stream: ThingFS.activeThingOfUserStream(user: getProvider<LoggedUserProvider>(context, listen: true).user),
        builder: (context, thingSnapshot) {
          ThingFS? thing = thingSnapshot.data?.data();
          return CustomCard(
            elevation: 0,
            color: ThemeCustom.colorScheme(context).primaryContainer,
            textColor: ThemeCustom.colorScheme(context).onPrimaryContainer,
            onTap: thing != null ? () => context.router.push(ThingRoute(thing: thing, thingId: thing.id!, groupId: thing.groupId)) : null,
            child: Builder(builder: (context) {
              if (thingSnapshot.hasError) {
                return Center(
                    child: Text(
                        style: TextStyle(color: ThemeCustom.colorScheme(context).onPrimaryContainer), localizedText(context).somethingWentWrongWith("active thing stream: ${thingSnapshot.error}")));
              }

              if (thingSnapshot.connectionState == ConnectionState.waiting) {
                return Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: ThemeCustom.spaceVertical*2),
                      child: Text(
                          style: TextStyle(color: ThemeCustom.colorScheme(context).onPrimaryContainer),
                          localizedText(context).loading("${localizedText(context).active} ${localizedText(context).thing(1)}")),
                    ));
              }

              if (thing == null) {
                // The user does not have an active thing right now
                return noActiveThing(context);
              }

              if (thing.id == null) {
                return const Text("How did this happen? A thing without ID is the active one");
              }

              // The user does have an active thing now
              return Column(
                children: [
                  Center(
                    child:
                        Text(style: TextStyle(color: ThemeCustom.colorScheme(context).onPrimaryContainer), "${localizedText(context).active} ${localizedText(context).thing(1)}: ${thing.name ?? ""}"),
                  ),
                  Text("DEL DATE: ${thing.deletionDate?.toIso8601String() ?? "null"}"),
                  const Gap.vertical(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      FilledButton(onPressed: null, child: Text(localizedText(context).start)), // TODO: implement
                      TextButton(onPressed: () => context.router.push(RejectionRoute(thing: thing, thingId: thing.id!, groupId: thing.groupId)), child: Text(localizedText(context).reject))
                    ],
                  )
                ],
              );
            }),
          );
        });
  }

  Column noActiveThing(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
            child:
                Text(style: TextStyle(color: ThemeCustom.colorScheme(context).onPrimaryContainer), "${localizedText(context).no} ${localizedText(context).active} ${localizedText(context).thing(1)}")),
        const SizedBox(height: 8),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: MediaQuery.of(context).size.width * 0.1),
          child: FilledButton(
            onPressed: () async {
              ThingFS selectedThing = (await RFPS.getSortedThings()).first;
              UserFS.updateActiveThing(newThing: selectedThing, removeActiveThingIfEqualsGivenThing: false);
            },
            child: Text(localizedText(context).getARandom(localizedText(context).thing(1))),
          ),
        ),
      ],
    );
  }
}
