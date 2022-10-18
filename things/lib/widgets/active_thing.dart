import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:things/RFPS.dart';
import 'package:things/pages/rejection_page.dart';
import 'package:things/poy/utils/flutter_shortcuts.dart';
import 'package:things/providers/logged_user_provider.dart';
import 'package:things/models/thing_fs.dart';
import 'package:things/models/user_fs.dart';
import 'package:things/poy/theme/custom_theme.dart';

class ActiveThing extends StatelessWidget {
  ActiveThing({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: kThemeChangeDuration,
      child: Card(
        elevation: 0,
        // https://api.flutter.dev/flutter/material/Card-class.html#:~:text=elevated%2C%20filled%20and%20outlined%20types%2C%20as%20described%20in%3A%20https%3A//m3.material.io/components/cards/overview
        color: Theme.of(context).colorScheme.tertiaryContainer,
        child: Padding(
            padding: CustomTheme.paddingInnerCard,
            child: Provider.of<LoggedUserProvider>(context).user.activeThing == null
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(child: Text(style: TextStyle(color: Theme.of(context).colorScheme.tertiary), "No active thing")),
                      const SizedBox(height: 8),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: MediaQuery.of(context).size.width * 0.1),
                        child: ElevatedButton(
                          onPressed: () async {
                            UserFS.trySetRemoveOrSwitchSelectedThingOnLoggedUser(context: context, newThing: (await RFPS.getSortedThings()).first);
                          },
                          child: const Text("Get a random thing"),
                        ),
                      ),
                    ],
                  )
                : StreamBuilder<DocumentSnapshot<ThingFS>>(
                    stream: ThingFS.activeThingOfUserStream(user: Provider.of<LoggedUserProvider>(context).user),
                    builder: (context, thingSnapshot) {
                      if (thingSnapshot.hasError) {
                        return Center(child: Text(style: TextStyle(color: Theme.of(context).colorScheme.tertiary), 'Something went wrong with active thing stream: ${thingSnapshot.error}'));
                      }

                      if (thingSnapshot.connectionState == ConnectionState.waiting) {
                        return Center(child: Text(style: TextStyle(color: Theme.of(context).colorScheme.tertiary), "Loading active thing..."));
                      }

                      ThingFS? thingsFS = thingSnapshot.data?.data();

                      if (thingsFS == null) {
                        // TODO: handle this case. It happens when the user has an active thing but it is from another group (or it has been deleted)
                        return Center(child: Text(style: TextStyle(color: Theme.of(context).colorScheme.tertiary), "Active thing is null"));
                      }

                      return Column(
                        children: [
                          Center(
                            child: Text(style: TextStyle(color: Theme.of(context).colorScheme.tertiary), "Active thing: ${thingsFS.name ?? ""}"),
                          ),
                          const SizedBox(height: CustomTheme.spaceVertical),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              const ElevatedButton(onPressed: null, child: Text("Start")), // TODO: implement
                              TextButton(onPressed: () => FlutterShortcuts.pushPage(context, RejectionPage(thing: thingsFS)) , child: const Text("Reject"))
                            ],
                          )
                        ],
                      );
                    })),
      ),
    );
  }

}
