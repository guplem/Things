import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:flutter/material.dart';
import 'package:time_manager/models/ModelProvider.dart';
import 'package:time_manager/utils.dart';

class RejectionPage extends StatefulWidget {
  Task task;

  RejectionPage({Key? key, required this.task}) : super(key: key);

  @override
  State<RejectionPage> createState() => _RejectionPageState();
}

class _RejectionPageState extends State<RejectionPage> {
  final _otherTextFieldController = TextEditingController();
  String selectedRejectionReason = "Other";

  void dispose() {
    _otherTextFieldController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text("What is the reason to reject this task?"),
          DropdownButton<String>(
            value: selectedRejectionReason,
            icon: const Icon(Icons.arrow_downward),
            elevation: 16,
            underline: Container(
              height: 2,
              color: Theme.of(context).colorScheme.primary,
            ),
            onChanged: (newValue) {
              setState(() {
                selectedRejectionReason = newValue!;
              });
            },
            items: <String>['Location', 'Time', 'Missing People', 'Depends on another task', 'Not a priority', 'Not interested anymore', 'Other']
                .map<DropdownMenuItem<String>>((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(value),
              );
            }).toList(),
          ),
          if (selectedRejectionReason == "Other")
            TextFormField(controller: _otherTextFieldController, decoration: const InputDecoration(filled: true, labelText: 'Reason')),
          const SizedBox(height: 50),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text("Cancel"),
              ),
              const SizedBox(width: 50),
              ElevatedButton(
                onPressed: () {
                  String additionalText = "";
                  if (selectedRejectionReason == "Other") {
                    // TODO: Proper text field
                    additionalText = _otherTextFieldController.text;
                  }
                  Amplify.DataStore.save(FeedbackMessage(
                    category: FeedbackCategory.TASK_REJECTION_REASON,
                    mainInformation: selectedRejectionReason,
                    secondaryInformation: additionalText,
                    logs: "{Task Name: ${widget.task.name}} \n{Task Description: ${widget.task.description}}"
                  ));

                  // Update User Data
                  Amplify.DataStore.query(UserData.classType, where: UserData.USER.eq(Utils.userId)).then((userData) {
                    Amplify.DataStore.save(userData.first.copyWith(selectedTaskId: ""));
                  });

                  Navigator.of(context).pop();
                },
                child: const Text("Reject task"),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
