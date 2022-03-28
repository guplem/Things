import 'package:flutter/material.dart';
import 'package:time_manager/poy/utils/flutter_shortcuts.dart';
import 'package:time_manager/theme/custom_theme.dart';

import '../models/ModelProvider.dart';

class SessionInfo extends StatelessWidget {

  UserData userData;

  SessionInfo({Key? key, required this.userData}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        GestureDetector(
          child: Padding(
            padding: const EdgeInsets.only(top: CustomTheme.standardSeparation, right: CustomTheme.standardSeparation),
            child: Text(userData.maxSessionDuration.toString()),
          ),
          onTap: () => FlutterShortcuts.showAlertDialog(context, "HOLA!", actions: {"Close": null/*, "Ok": () => _deleteTask(context)*/} ),
        ),
      ],
    );
  }
}
