import "package:flutter/material.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/auth/logged_user_service.dart";
import "package:things/module/importance/importance_helper.dart";
import "package:things/module/user/data/user_fs.dart";
import "package:things/module/user/data/user_repository.dart";
import "package:things/theme/app_icons.dart";
import "package:things/theme/theme_custom.dart";

/// A widget that displays a button to configure the minimum importance required for Things to be recommended.
/// Similar to SessionDuration, it shows the current value and opens a dialog to change it.
class MinimumImportancePreference extends StatelessWidget {
  const MinimumImportancePreference({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: ThemeCustom.spaceVertical),
          child: Text(localizedText(context).minimumImportanceRequired, style: ThemeCustom.textTheme(context).titleLarge),
        ),
        FilledButton.tonalIcon(
          icon: const Icon(AppIcons.importanceCritical),
          onPressed: () => _showMinimumImportancePicker(context),
          label: ValueListenableBuilder<UserFS?>(
            valueListenable: LoggedUserService().userNotifier,
            builder: (BuildContext context, UserFS? user, Widget? child) {
              final double minimumImportance = user?.minimumImportanceRequired ?? 0.0;
              if (minimumImportance < 0.01) {
                return Text(localizedText(context).anyImportance);
              }
              return Text(getImportanceLabel(context, minimumImportance, feminine: false));
            },
          ),
        ),
      ],
    );
  }

  void _showMinimumImportancePicker(BuildContext context) {
    final UserFS? user = LoggedUserService().userNotifier.value;
    double currentImportance = user?.minimumImportanceRequired ?? 0.0;

    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return _MinimumImportancePickerDialog(initialImportance: currentImportance);
      },
    );
  }
}

/// Dialog that allows the user to select a minimum importance level using a slider (similar to ImportanceEditor).
class _MinimumImportancePickerDialog extends StatefulWidget {
  const _MinimumImportancePickerDialog({required this.initialImportance});

  final double initialImportance;

  @override
  State<_MinimumImportancePickerDialog> createState() => _MinimumImportancePickerDialogState();
}

class _MinimumImportancePickerDialogState extends State<_MinimumImportancePickerDialog> {
  late double _selectedImportance;

  @override
  void initState() {
    super.initState();
    _selectedImportance = widget.initialImportance;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(localizedText(context).minimumImportanceRequired),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(localizedText(context).minimumImportanceRequiredDescription, style: ThemeCustom.textTheme(context).bodyMedium),
          const SizedBox(height: ThemeCustom.spaceVertical * 2),
          // Slider similar to ImportanceEditor
          Slider(
            value: _selectedImportance,
            onChanged: (double value) {
              setState(() {
                _selectedImportance = value;
              });
            },
            label: _getImportanceLabel(_selectedImportance),
            min: 0.0,
            max: 1.0,
            divisions: 3,
          ),
          const SizedBox(height: ThemeCustom.spaceVertical),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(getImportanceIcon(_selectedImportance)),
              const SizedBox(width: ThemeCustom.spaceHorizontal),
              Flexible(child: Text(_getImportanceExplanation(_selectedImportance))),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(localizedText(context).cancel)),
        FilledButton(
          onPressed: () {
            UserRepository().updateMinimumImportanceRequired(newMinimumImportance: _selectedImportance);
            Navigator.of(context).pop();
          },
          child: Text(localizedText(context).save),
        ),
      ],
    );
  }

  String _getImportanceLabel(double importance) {
    if (importance < 0.01) {
      return localizedText(context).anyImportance;
    }
    return getImportanceLabel(context, importance, feminine: false);
  }

  String _getImportanceExplanation(double importance) {
    if (importance < 0.01) {
      return localizedText(context).minimumImportanceRequiredDescription;
    }
    return getImportanceExplanation(context, importance);
  }
}
