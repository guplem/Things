import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:flutter/material.dart';
import 'package:time_manager/models/ModelProvider.dart';
import 'package:time_manager/pages/rejection_page.dart';
import 'package:time_manager/poy/debug.dart';
import 'package:time_manager/poy/flutter_shortcuts.dart';
import 'package:time_manager/poy/string_extensions.dart';
import 'package:time_manager/utils.dart';
import 'package:time_manager/widgets/card_custom.dart';

class FeaturedTask extends StatelessWidget {
  Task task;

  FeaturedTask({Key? key, required this.task}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CardCustom(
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

                // Row(
                //   children: [
                //     if (!(userData!.selectedTaskOngoing != null && userData!.selectedTaskOngoing!))
                //       IconButton(
                //         icon: const Icon(Icons.cancel_outlined),
                //         onPressed: () => FlutterShortcuts.pushPage(
                //             context,
                //             RejectionPage(
                //               task: snapshotTask.data!.first,
                //             )),
                //         iconSize: 50,
                //       ),
                //     if ((userData!.selectedTaskOngoing != null && userData!.selectedTaskOngoing!))
                //       IconButton(
                //         icon: const Icon(Icons.done),
                //         onPressed: () async {
                //           setState(() {
                //             Amplify.DataStore.save(snapshotTask.data!.first.copyWith(completed: true));
                //             Amplify.DataStore.save(userData!.copyWith(selectedTaskId: "", selectedTaskOngoing: false));
                //           });
                //         },
                //         iconSize: 50,
                //       ),
                //     const SizedBox(width: 25),
                //     if ((userData!.selectedTaskOngoing != null && userData!.selectedTaskOngoing!))
                //       IconButton(
                //         icon: const Icon(Icons.pause),
                //         onPressed: () => setState(() {
                //           Amplify.DataStore.save(userData!.copyWith(selectedTaskOngoing: false));
                //         }),
                //         iconSize: 50,
                //       ),
                //     if (!(userData!.selectedTaskOngoing != null && userData!.selectedTaskOngoing!))
                //       IconButton(
                //         icon: const Icon(Icons.whatshot_sharp),
                //         onPressed: () => setState(() {
                //           Amplify.DataStore.save(userData!.copyWith(selectedTaskOngoing: true));
                //         }),
                //         iconSize: 50,
                //       ),
                //   ],
                // )
              ],
            );
          }),
        ),
      ),
    );
  }
}

// class _FeaturedTaskState extends State<FeaturedTask> {
//   bool _isLoading = true;
//   UserData? userData;
//
//   late StreamSubscription<QuerySnapshot<UserData>> _userDataSubscription;
//
//   @override
//   void initState() {
//     _userDataSubscription = Amplify.DataStore.observeQuery(
//       UserData.classType,
//       where: UserData.USER.eq(Utils.userId),
//     ).listen((QuerySnapshot<UserData> snapshot) {
//       setState(() {
//         if (snapshot.items.isNotEmpty) {
//           userData = snapshot.items.first;
//           if (userData?.selectedTaskOngoing ?? false) {
//             if (task.id == userData?.selectedTaskId) {
//               FlutterShortcuts.pushPage(context, OngoingTaskPage(task: task));
//             }
//           }
//         }
//         if (snapshot.items.length > 1) Debug.logError("More than one (${snapshot.items.length}) userData entry found for the user '${Utils.userId}'");
//         if (_isLoading) _isLoading = false;
//       });
//     });
//
//     super.initState();
//   }
//
// }
