import 'dart:async';

import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:time_manager/poy/extensions/duration_extensions.dart';
import 'package:time_manager/poy/full_screen_glass_morphism_dialog.dart';
import 'package:time_manager/poy/utils/flutter_shortcuts.dart';
import 'package:time_manager/theme/custom_theme.dart';
import 'package:time_manager/utils.dart';
import 'package:time_manager/widgets/user_input/duration_picker_custom.dart';

import 'package:time_manager/models/ModelProvider.dart';

class SessionInfo extends StatefulWidget {
  UserData userData;

  SessionInfo({Key? key, required this.userData}) : super(key: key);

  @override
  State<SessionInfo> createState() => _SessionInfoState();
}

class _SessionInfoState extends State<SessionInfo> {
  late final _refreshTimer;

  @override
  void initState() {
    _refreshTimer = Timer.periodic(const Duration(seconds: 1), (Timer t) => setState(() {}));
    super.initState();
  }

  @override
  void dispose() {
    _refreshTimer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var remainingTime = Utils.getRemainingSessionTime(widget.userData);

    return remainingTime.inMilliseconds <= 0
        ? const SizedBox.shrink()
        : Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              GestureDetector(
                child: Padding(
                  padding: const EdgeInsets.only(top: CustomTheme.standardSeparation, right: CustomTheme.standardSeparation),
                  child: Text(
                      widget.userData.maxSessionDuration == null || remainingTime.inMilliseconds < 0 ? "Select session duration" : remainingTime.toStringFormatted()),
                ),
                onTap: () {
                  Navigator.of(context).push(
                    FullScreenGlassMorphismDialog(
                      child: DurationPickerCustom(
                        title: "Session duration",
                        initialDuration: Utils.getRemainingSessionTime(widget.userData),
                        onCancel: () => FlutterShortcuts.pop(context),
                        onSave: (newDur) {
                          Amplify.DataStore.save(widget.userData.copyWith(
                              sessionStart: TemporalDateTime(DateTime.now()),
                              maxSessionDuration: TemporalTime(DateTime.fromMillisecondsSinceEpoch(newDur.inMilliseconds))));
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
