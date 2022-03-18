import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:flutter/material.dart';
import 'package:time_manager/models/ModelProvider.dart';
import 'package:time_manager/pages/rejection_page.dart';
import 'package:time_manager/poy/flutter_shortcuts.dart';
import 'package:time_manager/poy/string_extensions.dart';
import 'package:time_manager/utils.dart';
import 'package:time_manager/widgets/card_custom.dart';

class FeaturedTask extends StatelessWidget {
  Task task;

  FeaturedTask({Key? key, required this.task}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: "aaa",
      child: CardCustom(
        child: SizedBox(
          height: 300, //MediaQuery.of(context).size.height,
          child: Padding(
            padding: const EdgeInsets.all(15.0),
            child: Builder(builder: (context) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      padding: EdgeInsets.zero, // To remove the default padding
                      constraints: const BoxConstraints(), // To remove the default padding
                      icon: const Icon(Icons.close),
                      onPressed: () => FlutterShortcuts.pushPage(
                          context,
                          RejectionPage(
                            task: task,
                          )),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    task.name.capitalize(),
                    style: Theme.of(context).textTheme.headline4,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    task.description != null ? task.description! : "",
                    style: Theme.of(context).textTheme.subtitle1,
                  ),
                  const Spacer(),
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton(
                      onPressed: () async {
                        List<UserData> userData = await Amplify.DataStore.query(UserData.classType, where: UserData.USER.eq(Utils.userId));
                        Amplify.DataStore.save(userData.first.copyWith(selectedTaskOngoing: true));
                      },
                      child: const Text("Start"),
                    ),
                  )
                ],
              );
            }),
          ),
        ),
      ),
    );
  }
}
