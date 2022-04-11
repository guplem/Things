import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:flutter/material.dart';
import 'package:time_manager/models/ModelProvider.dart';
import 'package:time_manager/poy/extensions/string_extensions.dart';
import 'package:time_manager/theme/custom_theme.dart';
import 'package:time_manager/widgets/cards/card_custom.dart';
import 'package:time_manager/widgets/buttons/elevated_button_custom.dart';
import 'package:time_manager/widgets/buttons/outlined_button_custom.dart';
import 'package:time_manager/widgets/texts/small_title.dart';

class NotificationsPage extends StatelessWidget {
  Iterable<TaskParticipation> notAcceptedParticipations;

  NotificationsPage(this.notAcceptedParticipations, {Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(title: const Text("Participation Requests")),
        body: Padding(
          padding: CustomTheme.standardHorizontalPadding,
          child: ListView.builder(
              itemCount: notAcceptedParticipations.length,
              itemBuilder: (context, index) {
                return Notification(notAcceptedParticipations.elementAt(index));
              }),
        ));
  }
}

class Notification extends StatefulWidget {
  TaskParticipation participation;

  Notification(this.participation, {Key? key}) : super(key: key);

  @override
  State<Notification> createState() => _NotificationState();
}

class _NotificationState extends State<Notification> {
  bool rejected = false;

  @override
  Widget build(BuildContext context) {
    return CardCustom(
      child: FutureBuilder<List<Task>>(
          future: Amplify.DataStore.query(Task.classType, where: Task.ID.eq(widget.participation.task)),
          builder: (context, snapshot) {
            if (snapshot.data == null) {
              return const Text("Loading...");
            } else {
              return Column(
                children: [
                  Align(alignment: Alignment.centerLeft, child: SmallTitle(snapshot.data!.first.name.capitalize())),
                  const SizedBox(height: CustomTheme.standardSeparation * 0.6),
                  Builder(builder: (context) {
                    if (!widget.participation.accepted && !rejected) {
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          OutlinedButtonCustom(
                              onPressed: () {
                                setState(() {
                                  rejected = true;
                                });
                                Amplify.DataStore.delete(widget.participation);
                              },
                              child: const Text("Reject")),
                          ElevatedButtonCustom(
                              onPressed: () {
                                setState(() {
                                  widget.participation = widget.participation.copyWith(accepted: true);
                                });
                                Amplify.DataStore.save(widget.participation);
                              },
                              child: const Text("Accept")),
                        ],
                      );
                    }
                    if (rejected) {
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          const Text("Participation rejected"),
                          OutlinedButtonCustom(
                              onPressed: () {
                                setState(() {
                                  rejected = false;
                                });
                                Amplify.DataStore.save(widget.participation);
                              },
                              child: const Text("Undo")),
                        ],
                      );
                    }
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        const Text("Participation accepted"),
                        OutlinedButtonCustom(
                            onPressed: () {
                              setState(() {
                                widget.participation = widget.participation.copyWith(accepted: false);
                              });
                              Amplify.DataStore.save(widget.participation);
                            },
                            child: const Text("Undo")),
                      ],
                    );
                  })
                ],
              );
            }
          }),
    );
  }
}
