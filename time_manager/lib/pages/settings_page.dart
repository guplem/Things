import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:flutter/material.dart';
import 'package:time_manager/models/ModelProvider.dart';
import 'package:time_manager/theme/custom_theme.dart';
import 'package:time_manager/widgets/big_title.dart';
import 'package:time_manager/widgets/section_title.dart';
import 'package:time_manager/widgets/tasks/configuration/task_duration_configuration.dart';
import 'package:time_manager/widgets/tasks/configuration/task_priority_configuration.dart';
import 'package:time_manager/widgets/text_form_field_custom.dart';
import 'package:time_manager/poy/utils/debug.dart';
import 'package:time_manager/poy/utils/flutter_shortcuts.dart';
import 'package:time_manager/utils.dart';

class SettingsPage extends StatefulWidget {

  SettingsPage({Key? key}) : super(key: key);

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _usernameController = TextEditingController();
  late double priority;
  late Duration? durationMin, durationMax;

  @override
  void initState() {
    //_usernameController.text = userData.username ?? "";
    _usernameController.addListener(() => setState(() {}));
    super.initState();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const SectionTitle("Settings"),
      ),
      floatingActionButton: Visibility(
        child: FloatingActionButton.extended(
          onPressed: () => _saveSettings(),
          tooltip: 'Save the settings',
          label: Row(
            children: const [Icon(Icons.save), Text('  Save ')], // Spaces for proper positioning of icon-text inside the button
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: CustomTheme.standardSeparation * 2),
          TextFormFieldCustom(controller: _usernameController, label: 'Username'),
        ],
      ),
    );
  }

  Future<void> _saveSettings() async {
    String username = _usernameController.text;

    try {
      //await Amplify.DataStore.save(userData.copyWith(username: username));
      FlutterShortcuts.pop(context);
    } catch (e) {
      Debug.logError('An error occurred while saving Task: $e');
    }
  }
}
