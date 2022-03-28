import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:duration_picker/duration_picker.dart';
import 'package:flutter/material.dart';
import 'package:time_manager/poy/full_screen_glass_morphism_dialog.dart';
import 'package:time_manager/poy/utils/flutter_shortcuts.dart';
import 'package:time_manager/theme/custom_theme.dart';
import 'package:time_manager/widgets/duration_picker_custom.dart';
import 'package:time_manager/widgets/elevated_button_custom.dart';

import '../models/ModelProvider.dart';

class SessionInfo extends StatefulWidget {
  UserData userData;

  SessionInfo({Key? key, required this.userData}) : super(key: key);

  @override
  State<SessionInfo> createState() => _SessionInfoState();
}

class _SessionInfoState extends State<SessionInfo> {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        GestureDetector(
          child: Padding(
            padding: const EdgeInsets.only(top: CustomTheme.standardSeparation, right: CustomTheme.standardSeparation),
            child: Text(widget.userData.maxSessionDuration == null? "Select session duration" : widget.userData.maxSessionDuration.toString()),
          ),
          onTap: () {
            Navigator.of(context).push(
              FullScreenGlassMorphismDialog(
                child: DurationPickerCustom(
                  initialDuration: Duration.zero,
                  onCancel: () => FlutterShortcuts.pop(context),
                  onSave: (newDur) {
                    Amplify.DataStore.save(widget.userData.copyWith(maxSessionDuration: TemporalTime(DateTime.fromMillisecondsSinceEpoch(newDur.inMilliseconds))));
                    FlutterShortcuts.pop(context);
                  },
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
