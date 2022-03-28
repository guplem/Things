import 'package:duration_picker/duration_picker.dart';
import 'package:flutter/material.dart';
import 'package:time_manager/poy/full_screen_glass_morphism_dialog.dart';
import 'package:time_manager/poy/utils/flutter_shortcuts.dart';
import 'package:time_manager/theme/custom_theme.dart';
import 'package:time_manager/widgets/elevated_button_custom.dart';

import '../models/ModelProvider.dart';

class SessionInfo extends StatefulWidget {
  UserData userData;

  SessionInfo({Key? key, required this.userData}) : super(key: key);

  @override
  State<SessionInfo> createState() => _SessionInfoState();
}

class _SessionInfoState extends State<SessionInfo> {
  Duration _duration = const Duration(hours: 0, minutes: 0);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        GestureDetector(
          child: Padding(
            padding: const EdgeInsets.only(top: CustomTheme.standardSeparation, right: CustomTheme.standardSeparation),
            child: Text(widget.userData.maxSessionDuration.toString()),
          ),
          // onTap: () => FlutterShortcuts.showAlertDialog(context, "HOLA!", actions: {"Close": null/*, "Ok": () => _deleteTask(context)*/} ),
          onTap: () {
            print("HOLA!!!");
            Navigator.of(context).push(
              FullScreenGlassMorphismDialog(
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: Padding(
                        padding: const EdgeInsets.only(top: CustomTheme.standardSeparation, right: CustomTheme.standardSeparation),
                        child: IconButton(
                          padding: EdgeInsets.zero, // To remove the default padding
                          constraints: const BoxConstraints(), // To remove the default padding
                          icon: const Icon(Icons.close),
                          onPressed: () => FlutterShortcuts.pop(context),
                        ),
                      ),
                    ),
                    const Spacer(),
                    DurationPicker(
                      duration: _duration,
                      baseUnit: BaseUnit.minute,
                      onChange: (val) {
                        setState(() => _duration = val);
                      },
                      snapToMins: 5.0,
                    ),
                    ElevatedButtonCustom(child: Text("Save"), onPressed: () => FlutterShortcuts.pop(context),),
                    const Spacer(),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
